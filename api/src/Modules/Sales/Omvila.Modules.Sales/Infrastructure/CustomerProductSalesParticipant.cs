using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Customers.Contracts;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Müşteri birleştirme ve KVKK silmesinde ürün satışının payı (dilim-11 § Kapsam): birleştirmede satış hedef karta taşınır; silmede müşteri
/// bağlantısı boşalır ve satışın iade gerekçeleri silinir (serbest metin müşteriyi anlatabilir; T-169). Satış, iade ve stok hareketleri kalır,
/// silmeyi engellemez. Satışın tahsilatları (Payment) <see cref="CustomerPaymentsParticipant"/> ile taşınır.
/// </summary>
internal sealed class CustomerProductSalesParticipant(SalesDbContext db) : ICustomerMergeParticipant, ICustomerErasureParticipant
{
    public async Task MergeAsync(CustomerMerge merge, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(merge);
        await db.ProductSales
            .Where(s => s.BrandId == merge.BrandId && s.BrandCustomerId == merge.SourceBrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.BrandCustomerId, merge.TargetBrandCustomerId), ct);
    }

    public Task<CustomerErasureFootprint> GetFootprintAsync(Guid brandId, Guid brandCustomerId, Instant now, CancellationToken ct) =>
        Task.FromResult(CustomerErasureFootprint.None);

    public async Task EraseAsync(CustomerErasure erasure, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(erasure);
        var saleIds = db.ProductSales
            .Where(s => s.BrandId == erasure.BrandId && s.BrandCustomerId == erasure.BrandCustomerId).Select(s => s.Id);
        await db.ProductReturns.Where(r => r.BrandId == erasure.BrandId && saleIds.Contains(r.ProductSaleId))
            .ExecuteUpdateAsync(s => s.SetProperty(r => r.Reason, string.Empty), ct);
        await db.ProductSales
            .Where(s => s.BrandId == erasure.BrandId && s.BrandCustomerId == erasure.BrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(x => x.BrandCustomerId, (Guid?)null), ct);
    }
}
