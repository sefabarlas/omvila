using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>
/// "Tamamla ve ödeme al"da ürün satırları (C3; dilim-11 kabul kriteri 5): fiyatlama ve doğrulama (<see cref="IProductSales"/>), sonra
/// <see cref="AppointmentPayments"/> içinde randevuya bağlı ProductSale, Sold hareketleri, ödemelerin önce ürüne tahsisi ve satış primi.
/// </summary>
internal sealed class AppointmentProductSales(SalesDbContext db, ITenantQueries tenants, IIdGenerator ids) : IProductSales
{
    // Kural: sözleşme manageCompleteAppointment (productLines, productSellerStaffId)
    public async Task<Result<long>> QuoteAsync(ProductQuoteRequest request, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(request);
        if (request.Lines.Count == 0)
        {
            return 0L;
        }

        if (ProductSale.Validate([.. request.Lines.Select(l => (l.ProductId, l.Quantity))]) is { FieldErrors: { } invalid })
        {
            return Error.Validation(invalid.ToDictionary(e => "product" + char.ToUpperInvariant(e.Key[0]) + e.Key[1..], e => e.Value.ToArray(), StringComparer.Ordinal));
        }

        if (request.SellerStaffId is { } seller
            && await tenants.GetBranchSellerCommissionPercentAsync(request.BrandId, seller, request.BranchId, ct) is null && request.SellerGiven)
        {
            return Error.Validation("productSellerStaffId", "out_of_range");
        }

        var products = await LoadAsync(request.BrandId, request.Lines, ct);
        if (products.Count != request.Lines.Count)
        {
            return Error.NotFound();
        }

        if (request.Lines.FirstOrDefault(l => !products[l.ProductId].IsActive) is { } archived)
        {
            return Error.Conflict(
                ErrorCodes.ProductUnavailable, new Dictionary<string, object?>(StringComparer.Ordinal) { ["productId"] = archived.ProductId });
        }

        return request.Lines.Sum(l => products[l.ProductId].PriceMinor * l.Quantity);
    }

    /// <summary>
    /// Satışı yazar ve ödemelerin tutarını önce ürün satışına, kalanı randevuya tahsis eder. Ürün kısmı ödeme satırlarıyla karşılanır (hediye
    /// çeki ürünü ödemez; çağıran denetler). Döndürdüğü tutar ürün toplamıdır (hizmet primi tabanından düşülür).
    /// </summary>
    internal async Task<long> RecordAsync(AppointmentCompletionRequest request, IReadOnlyList<Payment> payments, Instant now, CancellationToken ct)
    {
        if (request.ProductLines is not { Count: > 0 } lines)
        {
            return 0;
        }

        var products = await LoadAsync(request.BrandId, lines, ct);
        var sale = ProductSale.Record(
            ids, request.BrandId, request.BranchId, request.BrandCustomerId, request.AppointmentId, request.ProductSellerStaffId,
            [.. lines.Select(l => (products[l.ProductId], l.Quantity))], request.CollectedByUserId, now).Value;
        await ProductStockLedger.LockAsync(db, request.BranchId, products.Keys, ct);
        db.ProductSales.Add(sale);
        foreach (var line in sale.Lines)
        {
            db.ProductStockMovements.Add(ProductStockMovement.Sold(ids, request.BrandId, sale, line, request.CollectedByUserId, sale.SoldUtc));
        }

        var left = sale.TotalMinor;
        foreach (var payment in payments)
        {
            var take = Math.Min(left, payment.AmountMinor);
            if (take > 0)
            {
                payment.ShiftToProductSale(ids, sale.Id, take);
                left -= take;
            }
        }

        if (left > 0)
        {
            throw new DomainException("Ürün satışı ödeme satırlarıyla karşılanmalı.");
        }

        var staffPercent = request.ProductSellerStaffId is { } seller
            ? await tenants.GetBranchSellerCommissionPercentAsync(request.BrandId, seller, request.BranchId, ct)
            : null;
        ProductSaleCommissions.Accrue(db, ids, sale, products, staffPercent, request.CompletedOn, now);
        return sale.TotalMinor;
    }

    private Task<Dictionary<Guid, Product>> LoadAsync(Guid brandId, IReadOnlyList<ProductLineDraft> lines, CancellationToken ct)
    {
        var productIds = lines.Select(l => l.ProductId).ToList();
        return db.Products.Where(p => p.BrandId == brandId && productIds.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
    }
}
