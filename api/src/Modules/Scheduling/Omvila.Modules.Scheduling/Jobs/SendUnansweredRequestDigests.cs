using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Jobs;

/// <summary>
/// Yanıtlanmayan talepler özeti (brif C10, T-147; sureler-ve-ayarlar.md UnansweredRequestDigestLocalTime): son iki günde onay süresi
/// dolduğu için sistemin iptal ettiği (A5, ApprovalExpired) randevusu olan markalarda, markanın saat diliminde 09:00–10:00 arasında
/// dünün taleplerini <see cref="UnansweredRequestsDigestReady"/> olarak yazar. Kapora gelmedi iptali (DepositNotReceived) dahil
/// değildir. O saatte iş çalışmazsa o günün özeti gecikmeli gitmez; iki kez çalışırsa işleyici bir kez gönderir.
/// </summary>
internal sealed class SendUnansweredRequestDigests(
    SchedulingDbContext db, IDbSession session, ITenantQueries tenants, IServiceDirectory services, IOutbox outbox,
    IBrandSuspensionGate suspension, IClock clock) : IPeriodicJob
{
    public string Key => "SendUnansweredRequestDigests";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var since = now - Duration.FromDays(2);
        var brandIds = await db.Appointments.AsNoTracking()
            .Where(a => a.Status == AppointmentStatus.Cancelled && a.CancellationReason == CancellationReason.ApprovalExpired
                && a.CancelledBy == CancelledBy.System && a.CancelledUtc >= since)
            .Select(a => a.BrandId)
            .Distinct()
            .ToListAsync(ct);

        foreach (var brandId in brandIds)
        {
            await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
            // Kural: durum-makinesi.md § 10 Sistem işleri (askıda sahip ve personel bildirimi gitmez)
            if (await suspension.IsSuspendedAsync(brandId, ct))
            {
                continue;
            }

            await QueueAsync(brandId, now, ct);
        }

        await session.SetTenantAsync(TenantScope.Platform, ct);
    }

    private async Task QueueAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        if (await tenants.GetNotificationSettingsAsync(brandId, ct) is not { } settings
            || DateTimeZoneProviders.Tzdb.GetZoneOrNull(settings.TimeZoneId) is not { } zone)
        {
            return;
        }

        var local = now.InZone(zone);
        if (local.Hour != PlatformDefaults.UnansweredRequestDigestHour)
        {
            return;
        }

        var day = local.Date.PlusDays(-1);
        var from = zone.AtStartOfDay(day).ToInstant();
        var to = zone.AtStartOfDay(local.Date).ToInstant();
        var expired = await db.Appointments.AsNoTracking()
            .Include(a => a.Items)
            .Where(a => a.BrandId == brandId && a.Status == AppointmentStatus.Cancelled && a.CancellationReason == CancellationReason.ApprovalExpired
                && a.CancelledBy == CancelledBy.System && a.CancelledUtc >= from && a.CancelledUtc < to)
            .OrderBy(a => a.StartUtc)
            .ToListAsync(ct);
        if (expired.Count == 0)
        {
            return;
        }

        var names = await services.GetSummariesAsync(brandId, [.. expired.SelectMany(a => a.Items).Select(i => i.ServiceId).Distinct()], ct);
        var requests = expired
            .Select(a => new UnansweredRequest(
                a.BrandCustomerId,
                a.StartUtc,
                [.. a.Items.OrderBy(i => i.SeqNo).Select(i => names.TryGetValue(i.ServiceId, out var s) ? s.Name : string.Empty).Where(n => n.Length > 0)]))
            .ToList();
        await outbox.EnqueueAsync(new UnansweredRequestsDigestReady(brandId, day, zone.Id, requests), ct);
    }
}
