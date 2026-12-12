using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Cash;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>
/// Ürün satışı ayrıntısı (sözleşme ProductSaleDetail; UrunIade penceresi). Müşteri Customers, satan personel Tenancy sözleşmesinden; satışa
/// tahsis edilen tahsilatlar Kasa satırıyla aynı eşleyiciden (<see cref="PaymentRows"/>). Kaydeden kullanıcının adı boş döner.
/// </summary>
internal sealed class ProductSaleReader(SalesDbContext db, ICustomerDirectory customers, ITenantQueries tenants, PaymentRows rows)
{
    public async Task<ProductSaleDetailView> MapAsync(Guid brandId, ProductSale sale, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(sale);
        var currency = sale.Currency;
        var customer = sale.BrandCustomerId is { } cid && (await customers.GetDisplayInfoAsync(brandId, [cid], ct)).TryGetValue(cid, out var info)
            ? new CustomerRefView(info.BrandCustomerId, info.FullName, info.PhoneMasked)
            : null;
        var seller = sale.SellerStaffId is { } sid && (await tenants.GetStaffCardsAsync(brandId, [sid], ct)).TryGetValue(sid, out var card)
            ? card.FullName
            : null;
        var paymentIds = await db.PaymentAllocations.AsNoTracking()
            .Where(a => a.BrandId == brandId && a.TargetType == AllocationTargetType.ProductSale && a.TargetId == sale.Id)
            .Select(a => a.PaymentId).ToListAsync(ct);
        var payments = await db.Payments.AsNoTracking().Include(p => p.Allocations).Where(p => paymentIds.Contains(p.Id))
            .OrderBy(p => p.PaidUtc).ThenBy(p => p.Id).ToListAsync(ct);
        return new ProductSaleDetailView(
            sale.Id,
            sale.BranchId,
            customer,
            sale.AppointmentId,
            sale.SellerStaffId,
            seller,
            sale.SoldUtc,
            null,
            sale.Total,
            sale.ReturnedMinor > 0 ? new Money(sale.ReturnedMinor, currency) : null,
            sale.Status.ToString(),
            [.. sale.Lines.OrderBy(l => l.Id).Select(l => new ProductSaleLineView(
                l.Id, l.ProductId, l.NameSnapshot, new Money(l.UnitPriceMinor, currency), l.Quantity, l.ReturnedQuantity, new Money(l.LineTotalMinor, currency)))],
            await rows.MapAsync(brandId, payments, _ => false, ct),
            [.. sale.Returns.OrderBy(r => r.ReturnedUtc).ThenBy(r => r.Id).Select(r => new ProductReturnView(
                r.Id, new Money(r.AmountMinor, currency), r.Restock, r.Reason, null, r.ReturnedUtc,
                [.. r.Lines.Select(l => new ProductReturnLineView(l.ProductSaleLineId, l.Quantity))]))],
            ETagVersion.Format(sale.Version));
    }
}
