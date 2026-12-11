using NodaTime;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.DemoData;
using Omvila.SharedKernel;

namespace Omvila.Host.Seeding;

/// <summary>
/// Dilim 9 demo verisi (C4, dilim-09 § Demo verisi): Kadıköy'de <see cref="DemoDataSet.GiftVouchers"/>. Satışlar satış gününün
/// 15:00'inde; ikinci çekin <see cref="DemoDataSet.GiftVoucherRedeemedMinor"/>'i Kadıköy'de tamamlanan ilk uygun randevunun ödemesinde
/// kullanılır (kalan tutar sıradaki yöntemle). Bildirim yazılmaz.
/// </summary>
internal sealed partial class DemoSeeder
{
    /// <summary>Çekleri satar; dönüş: bir randevuda kullanılacak çek.</summary>
    private async Task<Guid?> AddGiftVouchersAsync(AppointmentRun run, DateTimeZone zone, CancellationToken ct)
    {
        var kadikoy = run.Staff[0].BranchId;
        var today = clock.GetCurrentInstant().InZone(zone).Date;
        Guid? toRedeem = null;
        for (var i = 0; i < DemoDataSet.GiftVouchers.Count; i++)
        {
            var seed = DemoDataSet.GiftVouchers[i];
            var saleDate = today.PlusDays(-seed.DaysAgo);
            var id = await sales.SellGiftVoucherAsync(
                run.BrandId,
                kadikoy,
                seed.Customer is { } customer ? run.Cards[customer].BrandCustomerId : null,
                Money.Try(seed.AmountMinor),
                seed.ValidityDays,
                Enum.Parse<CollectedPaymentMethod>(seed.Method),
                saleDate,
                saleDate.At(DemoDataSet.PackageSoldAt).InZoneLeniently(zone).ToInstant(),
                today,
                ct);
            toRedeem = i == 1 ? id : toRedeem;
        }

        return toRedeem;
    }

    /// <summary>Kadıköy'de geçmişte biten ve ödenecek tutarı yetecek ilk randevuda çeki kullanır; dönüş: çekten düşülen tutar.</summary>
    private async Task<long> RedeemDemoGiftVoucherAsync(
        AppointmentRun run, SeededStaff member, EnsuredBrandCustomer card, DemoAppointmentResult result, CancellationToken ct)
    {
        if (run.GiftVoucherToRedeem is not { } voucher || member.BranchId != run.Staff[0].BranchId
            || result.CollectedMinor < DemoDataSet.GiftVoucherRedeemedMinor || result.EndUtc > clock.GetCurrentInstant())
        {
            return 0;
        }

        run.GiftVoucherToRedeem = null;
        await sales.RedeemGiftVoucherAsync(
            new GiftVoucherRedemptionBatch(
                run.BrandId, member.BranchId, card.BrandCustomerId, result.Id,
                [new GiftVoucherUse(voucher, new Money(DemoDataSet.GiftVoucherRedeemedMinor, result.Currency))], result.LocalDate, null),
            result.EndUtc,
            ct);
        return DemoDataSet.GiftVoucherRedeemedMinor;
    }
}
