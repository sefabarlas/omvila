using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Ürün satış primi (C3): satan personel verilmişse satır başına; yüzde ürünün, yoksa personelin satış yüzdesi; 0 ise yazılmaz.</summary>
internal static class ProductSaleCommissions
{
    // Kural: dilim-11 kabul kriteri 3, 5; T-175 (5)
    public static void Accrue(
        SalesDbContext db, IIdGenerator ids, ProductSale sale, IReadOnlyDictionary<Guid, Product> products, decimal? staffPercent, LocalDate localDate,
        Instant now)
    {
        if (sale.SellerStaffId is not { } staffId)
        {
            return;
        }

        foreach (var line in sale.Lines)
        {
            var percent = CommissionEntry.SalePercent(products[line.ProductId].SaleCommissionPercentOverride, staffPercent);
            if (percent > 0)
            {
                db.CommissionEntries.Add(CommissionEntry.AccrueProductSale(
                    ids, sale.BrandId, sale.BranchId, staffId, line.Id, new Money(line.LineTotalMinor, sale.Currency), percent, localDate, now));
            }
        }
    }
}
