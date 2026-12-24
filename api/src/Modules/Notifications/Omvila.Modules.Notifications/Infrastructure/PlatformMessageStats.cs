using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Infrastructure;

/// <summary><see cref="IPlatformMessageStats"/>: platform okuma servisi (ADR-0006); başka bağlamda çağrı programlama hatasıdır.</summary>
internal sealed class PlatformMessageStats(NotificationsDbContext db, ITenantContext tenant) : IPlatformMessageStats
{
    // Kural: dilim-12 KK6 — Failed ve kontörü yetmediği için atlanan satırlar iletilemedi sayılır. Tercih, cihaz yokluğu ve iptal
    // deneme değildir. An, son denemenin zamanıdır (ScheduledUtc tekrar denemede ilerler).
    public async Task<PlatformUndeliveredMessages> GetUndeliveredAsync(Guid brandId, Instant since, CancellationToken ct)
    {
        RequirePlatformScope();

        var recent = db.Outbox.AsNoTracking().Where(m => m.BrandId == brandId && m.ScheduledUtc >= since);
        var sent = await recent.CountAsync(m => m.Status == NotificationStatus.Sent, ct);
        var rows = await recent
            .Where(m => m.Status == NotificationStatus.Failed
                || (m.Status == NotificationStatus.Skipped && m.FailureReason == UndeliveredReason.CreditsCode))
            .GroupBy(m => new
            {
                m.ChannelUsed,
                m.FailureReason,
                HasWhatsApp = m.ChannelPlan.Contains(NotificationMessage.WhatsAppChannel),
                HasSms = m.ChannelPlan.Contains(NotificationMessage.SmsChannel),
                HasEmail = m.ChannelPlan.Contains(NotificationMessage.EmailChannel),
            })
            .Select(g => new { g.Key, Count = g.Count(), Last = g.Max(m => m.ScheduledUtc) })
            .ToListAsync(ct);
        var groups = rows
            .GroupBy(r => (
                Reason: UndeliveredReason.Classify(r.Key.FailureReason),
                Channel: UndeliveredReason.Channel(r.Key.ChannelUsed, r.Key.FailureReason, r.Key.HasWhatsApp, r.Key.HasSms, r.Key.HasEmail)))
            .Select(g => new PlatformUndeliveredGroup(g.Key.Reason, g.Key.Channel, g.Sum(r => r.Count), g.Max(r => r.Last)))
            .OrderByDescending(g => g.Count).ThenByDescending(g => g.LastOccurredUtc)
            .ToList();
        return new PlatformUndeliveredMessages(sent + groups.Sum(g => g.Count), groups);
    }

    // Kural: dilim-12 § Dikkat işaretleri — kontör yetersizliği sayılmaz; o "Kontör bitti" işaretidir.
    public async Task<IReadOnlyDictionary<Guid, PlatformMessageFailures>> CountFailuresAsync(
        IReadOnlyCollection<Guid> brandIds, Instant since, CancellationToken ct)
    {
        RequirePlatformScope();
        var ids = brandIds.Select(id => (Guid?)id).ToList();
        return await db.Outbox.AsNoTracking()
            .Where(m => ids.Contains(m.BrandId) && m.ScheduledUtc >= since
                && (m.Status == NotificationStatus.Sent
                    || (m.Status == NotificationStatus.Failed && (m.FailureReason == null || m.FailureReason != UndeliveredReason.CreditsCode))))
            .GroupBy(m => m.BrandId!.Value)
            .Select(g => new { BrandId = g.Key, Attempted = g.Count(), Failed = g.Count(m => m.Status == NotificationStatus.Failed) })
            .ToDictionaryAsync(g => g.BrandId, g => new PlatformMessageFailures(g.Attempted, g.Failed), ct);
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }
}
