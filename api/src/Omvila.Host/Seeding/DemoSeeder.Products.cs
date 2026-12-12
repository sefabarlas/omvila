using NodaTime;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.DemoData;
using Omvila.Modules.Scheduling.DemoData;
using Omvila.SharedKernel;

namespace Omvila.Host.Seeding;

/// <summary>
/// Dilim 11 demo verisi (C3, dilim-11 § Demo verisi): <see cref="DemoDataSet.Products"/> (biri azalan, biri tükenen, biri arşivde), iki
/// şubede farklı stok girişi, Kadıköy'de bir sayım; bu ay üç satış: Selin Öztürk'ün tamamlanan randevusunda (Tamamla ve ödeme al),
/// randevusuz (bugün) ve kısmen iade edilen. Bildirim yazılmaz.
/// </summary>
internal sealed partial class DemoSeeder
{
    /// <summary>Ürünler, stok girişleri ve sayım (randevulardan önce: randevuda satılan ürün var olmalı).</summary>
    private async Task AddProductsAsync(AppointmentRun run, DateTimeZone zone, CancellationToken ct)
    {
        var kadikoy = run.Staff[0].BranchId;
        var nisantasi = run.Staff[^1].BranchId;
        var today = clock.GetCurrentInstant().InZone(zone).Date;
        var at = (int daysAgo, LocalTime time) => today.PlusDays(-daysAgo).At(time).InZoneLeniently(zone).ToInstant();
        var received = at(DemoDataSet.ProductReceivedDaysAgo, new LocalTime(10, 0));
        foreach (var seed in DemoDataSet.Products)
        {
            var id = await sales.AddProductAsync(
                run.BrandId,
                new DemoProduct(seed.Name, seed.Manufacturer, seed.Barcode, seed.PriceMinor, seed.SaleCommissionPercent, DemoDataSet.ProductLowStockThreshold),
                seed.Archived,
                received,
                ct);
            run.Products[seed.Name] = (id, seed.PriceMinor);
            foreach (var (branch, quantity) in new[] { (kadikoy, seed.Kadikoy), (nisantasi, seed.Nisantasi) })
            {
                if (quantity > 0)
                {
                    await sales.ReceiveStockAsync(run.BrandId, branch, id, quantity, DemoDataSet.ProductReceivedNote, received, ct);
                }
            }
        }

        // Sayım: Kadıköy'de stoğu olan aktif ürünler; Mor şampuan bir eksik sayılır (eşiğe iner, "Azaldı").
        var counted = DemoDataSet.Products
            .Where(p => !p.Archived && p.Kadikoy > 0)
            .ToDictionary(p => run.Products[p.Name].Id, p => p.Name.StartsWith("Mor şampuan", StringComparison.Ordinal) ? p.Kadikoy - 1 : p.Kadikoy);
        await sales.CountStockAsync(run.BrandId, kadikoy, counted, at(DemoDataSet.ProductCountDaysAgo, new LocalTime(19, 0)), ct);
    }

    /// <summary>
    /// Selin Öztürk'ün Kadıköy'de geçmişte biten ilk tamamlanan randevusunda Onarıcı şampuan ×1 (satan: hizmeti veren). Dönüş: ürün satırları
    /// ve tutarı; uygun değilse boş.
    /// </summary>
    private (IReadOnlyList<ProductLineDraft>? Lines, long AmountMinor) AppointmentProducts(
        AppointmentRun run, SeededStaff member, int customer, DemoAppointmentResult result)
    {
        if (run.AppointmentProductSold || customer != DemoDataSet.ProductAppointmentCustomer || member.BranchId != run.Staff[0].BranchId
            || result.EndUtc > clock.GetCurrentInstant() || !run.Products.TryGetValue(DemoDataSet.Products[0].Name, out var product))
        {
            return (null, 0);
        }

        run.AppointmentProductSold = true;
        return ([new ProductLineDraft(product.Id, 1)], product.PriceMinor);
    }

    /// <summary>Randevusuz satış (bugün) ve kısmen iade edilen satış.</summary>
    private async Task AddProductSalesAsync(AppointmentRun run, DateTimeZone zone, CancellationToken ct)
    {
        var kadikoy = run.Staff[0].BranchId;
        var now = clock.GetCurrentInstant();
        var today = now.InZone(zone).Date;
        var seller = (string name) => run.Staff.Single(s => string.Equals(s.Name, name, StringComparison.Ordinal)).Id;
        var product = (int index) => run.Products[DemoDataSet.Products[index].Name].Id;

        // Bugün satış saatinden önce çalışırsa satış "şimdi"den biraz öncedir (gelecekte satış olmaz).
        var walkInAt = today.At(DemoDataSet.ProductWalkInSoldAt).InZoneLeniently(zone).ToInstant();
        await sales.SellProductsAsync(
            new DemoProductSale(run.BrandId, kadikoy, null, seller("Mert Demir"), [new ProductLineDraft(product(6), 2)], CollectedPaymentMethod.Cash),
            walkInAt < now ? walkInAt : now - Duration.FromMinutes(10),
            ct);

        var soldOn = today.PlusDays(-DemoDataSet.ProductReturnedSaleDaysAgo);
        var (saleId, lineIds) = await sales.SellProductsAsync(
            new DemoProductSale(
                run.BrandId, kadikoy, run.Cards[DemoDataSet.ProductReturnedCustomer].BrandCustomerId, seller("Defne Kaya"),
                [new ProductLineDraft(product(1), 2), new ProductLineDraft(product(3), 1)], CollectedPaymentMethod.Card),
            soldOn.At(new LocalTime(16, 0)).InZoneLeniently(zone).ToInstant(),
            ct);
        await sales.ReturnProductAsync(
            run.BrandId, saleId, lineIds[0], 1, DemoDataSet.ProductReturnReason, soldOn.PlusDays(1).At(new LocalTime(11, 0)).InZoneLeniently(zone).ToInstant(), ct);
    }
}
