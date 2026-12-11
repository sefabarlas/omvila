using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Customers.Contracts;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Müşteri birleştirme ve KVKK silmesinde hediye çekinin payı (dilim-09 § Kapsam): birleştirmede satın alan hedef karta taşınır; silmede
/// satın alan bağlantısı boşalır. Çek hamilinedir (kod tek anahtar), bu yüzden çek ve kullanımları kalır ve silmeyi engellemez.
/// Kullanım tahsilatları (Payment) <see cref="CustomerPaymentsParticipant"/> ile taşınır.
/// </summary>
internal sealed class CustomerGiftVouchersParticipant(SalesDbContext db) : ICustomerMergeParticipant, ICustomerErasureParticipant
{
    public async Task MergeAsync(CustomerMerge merge, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(merge);
        await db.GiftVouchers
            .Where(v => v.BrandId == merge.BrandId && v.PurchaserBrandCustomerId == merge.SourceBrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(v => v.PurchaserBrandCustomerId, merge.TargetBrandCustomerId), ct);
    }

    public Task<CustomerErasureFootprint> GetFootprintAsync(Guid brandId, Guid brandCustomerId, Instant now, CancellationToken ct) =>
        Task.FromResult(CustomerErasureFootprint.None);

    public async Task EraseAsync(CustomerErasure erasure, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(erasure);
        await db.GiftVouchers
            .Where(v => v.BrandId == erasure.BrandId && v.PurchaserBrandCustomerId == erasure.BrandCustomerId)
            .ExecuteUpdateAsync(s => s.SetProperty(v => v.PurchaserBrandCustomerId, (Guid?)null), ct);
    }
}
