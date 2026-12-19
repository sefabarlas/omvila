using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Platform.Jobs;

/// <summary>
/// Kurulumda takılan işletmeler (T-180; bildirimler.md ops.stalled_onboarding; sureler-ve-ayarlar.md StalledOnboardingDays,
/// StalledOnboardingDigestHour): Europe/Istanbul'da StalledOnboardingDigestHour ile bir sonraki saat arasındaysa, kaydı tam
/// StalledOnboardingDays gün önce olan, arşivlenmemiş ve hizmet veya çalışma saati eksik markaları
/// <see cref="StalledOnboardingDigestDue"/> olarak yazar. Liste boşsa yazmaz. Her marka yalnız kayıt gününe göre tek bir gün
/// listelenir; o saatte iş çalışmazsa o günün listesi atlanır. Aynı saatte iki tur çalışırsa işleyici gün başına bir kez gönderir.
/// Sistem işi platform bağlamında çalışır (ADR-0006).
/// </summary>
internal sealed class QueueStalledOnboardingDigest(
    IPlatformBrandDirectory brands, IPlatformCatalogStats catalog, IOutbox outbox, IClock clock, IOptions<PlatformOptions> options)
    : IPeriodicJob
{
    private const string ArchivedStatus = "Archived";

    public string Key => "QueueStalledOnboardingDigest";

    public async Task RunAsync(CancellationToken ct)
    {
        var settings = options.Value;
        var local = clock.GetCurrentInstant().InZone(BillingCalendar.Zone);
        if (local.Hour != settings.StalledOnboardingDigestHour)
        {
            return;
        }

        var signupDay = local.Date.PlusDays(-settings.StalledOnboardingDays);
        var candidates = (await brands.ListAsync(ct))
            .Where(b => !string.Equals(b.Status, ArchivedStatus, StringComparison.Ordinal)
                && b.CreatedUtc.InZone(BillingCalendar.Zone).Date == signupDay)
            .ToList();
        if (candidates.Count == 0)
        {
            return;
        }

        var withServices = await catalog.GetBrandsWithServicesAsync([.. candidates.Select(b => b.Id)], ct);
        var stalled = candidates
            .Select(b => new StalledBrand(b.Id, b.Name, b.CreatedUtc, !withServices.Contains(b.Id), !b.HasWorkingHours))
            .Where(b => b.MissingServices || b.MissingWorkingHours)
            .OrderBy(b => b.SignedUpUtc)
            .ToList();
        if (stalled.Count > 0)
        {
            await outbox.EnqueueAsync(new StalledOnboardingDigestDue(local.Date, stalled), ct);
        }
    }
}
