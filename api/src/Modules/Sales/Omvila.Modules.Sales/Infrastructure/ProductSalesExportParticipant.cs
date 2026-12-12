using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Customers.Contracts;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// "Tüm verileri dışa aktar"da ürün satışlarının payı (C3): <c>urun-satislari.csv</c> (satış satırı başına bir satır; iade edilen adet
/// dahil). Ürün kataloğu ve stok hareketleri salonun kendi işletme verisidir, müşteri verisi taşımaz; v1'de dışa aktarılmaz. Anlar UTC.
/// </summary>
internal sealed class ProductSalesExportParticipant(SalesDbContext db) : IBrandDataExportParticipant
{
    private static readonly string[] Headers =
    [
        "Satış kimliği", "Satır kimliği", "Müşteri kimliği", "Şube kimliği", "Randevu kimliği", "Ürün kimliği", "Ürün", "Birim fiyat (TL)",
        "Adet", "İade edilen adet", "Durum", "Satış (UTC)",
    ];

    public async Task<IReadOnlyList<BrandDataExportFile>> ExportAsync(Guid brandId, CancellationToken ct)
    {
        var rows = await (from l in db.ProductSaleLines.AsNoTracking()
                          join s in db.ProductSales.AsNoTracking() on l.ProductSaleId equals s.Id
                          where s.BrandId == brandId
                          orderby s.SoldUtc, s.Id, l.Id
                          select new { Sale = s, Line = l }).ToListAsync(ct);
        return
        [
            new BrandDataExportFile(
                "urun-satislari.csv",
                Headers,
                [.. rows.Select(r => (IReadOnlyList<string?>)
                [
                    r.Sale.Id.ToString(),
                    r.Line.Id.ToString(),
                    r.Sale.BrandCustomerId?.ToString(),
                    r.Sale.BranchId.ToString(),
                    r.Sale.AppointmentId?.ToString(),
                    r.Line.ProductId.ToString(),
                    r.Line.NameSnapshot,
                    BrandDataExportFile.Lira(r.Line.UnitPriceMinor),
                    r.Line.Quantity.ToString(System.Globalization.CultureInfo.InvariantCulture),
                    r.Line.ReturnedQuantity.ToString(System.Globalization.CultureInfo.InvariantCulture),
                    r.Sale.Status.ToString(),
                    BrandDataExportFile.Utc(r.Sale.SoldUtc),
                ])]),
        ];
    }
}
