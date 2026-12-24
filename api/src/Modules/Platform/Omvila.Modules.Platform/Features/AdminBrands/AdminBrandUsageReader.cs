using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>
/// Marka detayı "Kullanım" sekmesi (sözleşme adminGetBrandUsage; dilim-12 KK4–KK6): haftalık randevu Scheduling'den, özellikler
/// Sales ve Notifications'tan, iletilemeyen mesajlar Notifications'tan.
/// </summary>
internal sealed class AdminBrandUsageReader(
    IPlatformBrandDirectory brands,
    IPlatformAppointmentStats appointments,
    IPlatformSalesStats sales,
    IPlatformDeviceVersions devices,
    IPlatformMessageStats messages,
    IClock clock)
{
    // Kural: sözleşme adminGetBrandUsage — gösterim pencereleri (ayar değil, ekran tanımı).
    private const int WindowDays = 30;
    private const int WeekCount = 8;

    /// <summary>Marka yoksa null.</summary>
    public async Task<AdminBrandUsage?> GetAsync(Guid brandId, CancellationToken ct)
    {
        if (await brands.GetAsync(brandId, ct) is not { } brand)
        {
            return null;
        }

        var now = clock.GetCurrentInstant();
        var since = now - Duration.FromDays(WindowDays);
        return new AdminBrandUsage(
            await WeeksAsync(brandId, now, ct),
            await FeaturesAsync(brandId, brand.Brand.DepositEnabled, since, ct),
            await UndeliveredAsync(brandId, since, ct));
    }

    // Kural: dilim-12 KK4 — haftalar Pazartesi başlar (Europe/Istanbul), son satır içinde bulunulan haftanın tamamıdır.
    private async Task<IReadOnlyList<AdminBrandUsage.Week>> WeeksAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var zone = DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];
        var today = now.InZone(zone).Date;
        var current = today.PlusDays(IsoDayOfWeek.Monday - today.DayOfWeek);
        var weeks = new List<AdminBrandUsage.Week>(WeekCount);
        for (var back = WeekCount - 1; back >= 0; back--)
        {
            var start = current.PlusWeeks(-back);
            var counts = await appointments.CountAsync(
                start.AtStartOfDayInZone(zone).ToInstant(), start.PlusWeeks(1).AtStartOfDayInZone(zone).ToInstant(), [brandId], ct);
            var count = counts.GetValueOrDefault(brandId);
            weeks.Add(new AdminBrandUsage.Week(start, count?.Total ?? 0, count?.Online ?? 0));
        }

        return weeks;
    }

    private async Task<IReadOnlyList<AdminBrandUsage.FeatureUsage>> FeaturesAsync(
        Guid brandId, bool depositEnabled, Instant since, CancellationToken ct)
    {
        var usage = await sales.GetUsageAsync(brandId, since, ct);
        var deviceCount = (await devices.ListBrandDevicesAsync(brandId, since, ct)).Count;
        return
        [
            Feature("Deposit", usage.Deposits, depositEnabled),
            Feature("CashRegister", usage.CashPayments),
            Feature("Packages", usage.PackagesSold),
            Feature("LoyaltyCard", usage.LoyaltyStamps, usage.LoyaltyEnabled),
            Feature("GiftVouchers", usage.GiftVouchersSold),
            Feature("ProductSales", usage.ProductSales),
            Feature("BusinessApp", deviceCount),
        ];
    }

    private async Task<AdminBrandUsage.Undelivered> UndeliveredAsync(Guid brandId, Instant since, CancellationToken ct)
    {
        var found = await messages.GetUndeliveredAsync(brandId, since, ct);
        return new AdminBrandUsage.Undelivered(
            found.AttemptedCount,
            found.Groups.Sum(g => g.Count),
            [.. found.Groups.Select(g => new AdminBrandUsage.UndeliveredGroup(g.Reason, g.Channel, g.Count, g.LastOccurredUtc))]);
    }

    private static AdminBrandUsage.FeatureUsage Feature(string feature, int count, bool configured = true) =>
        new(feature, count > 0, configured, count);
}
