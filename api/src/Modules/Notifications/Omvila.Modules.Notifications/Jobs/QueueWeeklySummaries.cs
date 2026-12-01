using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Jobs;

/// <summary>
/// Haftalık özet adayları (brif C9, T-146; sureler-ve-ayarlar.md WeeklySummaryLocalTime, WeeklySummaryEmailEnabled): etkin her
/// markada, markanın saat diliminde pazartesi 09:00–10:00 arasındaysa ve işletme e-postayı kapatmadıysa
/// <see cref="BrandWeeklySummaryDue"/> yazar. O saatte iş hiç çalışmazsa o haftanın özeti gecikmeli gönderilmez (gün sonu özeti
/// gibi). Aynı saatte iki kez çalışırsa işleyici bir kez gönderir.
/// </summary>
internal sealed class QueueWeeklySummaries(
    IPlatformBrandDirectory brands, IDbSession session, ITenantQueries tenants, IOutbox outbox, IClock clock) : IPeriodicJob
{
    public string Key => "QueueWeeklySummaries";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var active = (await brands.ListAsync(ct)).Where(b => string.Equals(b.Status, "Active", StringComparison.Ordinal)).Select(b => b.Id).ToList();
        foreach (var brandId in active)
        {
            await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
            if (await tenants.GetNotificationSettingsAsync(brandId, ct) is not { WeeklySummaryEmailEnabled: true } settings
                || DateTimeZoneProviders.Tzdb.GetZoneOrNull(settings.TimeZoneId) is not { } zone)
            {
                continue;
            }

            var local = now.InZone(zone);
            if (local.DayOfWeek == IsoDayOfWeek.Monday && local.Hour == PlatformDefaults.WeeklySummaryHour)
            {
                await outbox.EnqueueAsync(new BrandWeeklySummaryDue(brandId, local.Date.PlusDays(-7), zone.Id), ct);
            }
        }

        await session.SetTenantAsync(TenantScope.Platform, ct);
    }
}
