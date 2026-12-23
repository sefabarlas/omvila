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
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }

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
}
