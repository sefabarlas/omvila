using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>
/// Randevusuz ürün satışı ve ürün iadesi (sözleşme manageSellProducts, manageReturnProducts; dilim-11 kabul kriteri 3, 6, 9, 10). Satış tek
/// transaction'da ProductSale + satırlar, Sold hareketleri, ödeme satırı başına Payment (ProductSale tahsisi) ve satan personel verilirse satır
/// başına ürün satış primi yazar. İade stoka geri ekler (isteğe bağlı), tahsilatları birikimli iade işaretler ve prime ters kayıt açar.
/// OMVILA para almaz: tahsilat salonun nakit, POS veya havalesidir (kural 1). Bildirim üretilmez.
/// </summary>
internal sealed class ProductSaleWriter(
    SalesDbContext db, ICustomerDirectory customers, ITenantQueries tenants, IIdGenerator ids, IClock clock)
{
    public const int MaxPayments = 3;

    // Kural: dilim-11 kabul kriteri 3, 6, 10; sözleşme manageSellProducts
    public async Task<Result<ProductSale>> SellAsync(Guid brandId, ProductSaleRequest body, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        var (payments, errors) = Validate(body);
        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var branchId = body.BranchId!.Value;
        if (!scope.Includes(branchId) || !await tenants.BranchExistsAsync(brandId, branchId, ct))
        {
            return Error.NotFound();
        }

        if (body.CustomerId is { } customerId && (await customers.GetDisplayInfoAsync(brandId, [customerId], ct)).Count == 0)
        {
            return Error.NotFound();
        }

        decimal? staffPercent = null;
        if (body.SellerStaffId is { } sellerId
            && (staffPercent = await tenants.GetBranchSellerCommissionPercentAsync(brandId, sellerId, branchId, ct)) is null)
        {
            return Error.Validation("sellerStaffId", "out_of_range");
        }

        var productIds = body.Lines!.Select(l => l.ProductId!.Value).ToList();
        var products = await db.Products.Where(p => p.BrandId == brandId && productIds.Contains(p.Id)).ToDictionaryAsync(p => p.Id, ct);
        return products.Count != productIds.Count
            ? Error.NotFound()
            : await WriteAsync(brandId, branchId, body, payments, products, staffPercent, userId, ct);
    }

    private async Task<Result<ProductSale>> WriteAsync(
        Guid brandId, Guid branchId, ProductSaleRequest body, List<CompletionPaymentLine> payments, Dictionary<Guid, Product> products,
        decimal? staffPercent, Guid? userId, CancellationToken ct)
    {
        var productIds = products.Keys.ToList();
        var now = clock.GetCurrentInstant();
        var recorded = ProductSale.Record(
            ids, brandId, branchId, body.CustomerId, null, body.SellerStaffId,
            [.. body.Lines!.Select(l => (products[l.ProductId!.Value], l.Quantity!.Value))], userId, now);
        if (!recorded.IsSuccess)
        {
            return recorded.Error;
        }

        var sale = recorded.Value;
        if (payments.Sum(p => p.Amount.AmountMinor) != sale.TotalMinor)
        {
            return Error.Conflict(
                ErrorCodes.PaymentTotalMismatch, new Dictionary<string, object?>(StringComparer.Ordinal) { ["expectedAmountMinor"] = sale.TotalMinor });
        }

        await ProductStockLedger.LockAsync(db, branchId, productIds, ct);
        db.ProductSales.Add(sale);
        foreach (var line in sale.Lines)
        {
            db.ProductStockMovements.Add(ProductStockMovement.Sold(ids, brandId, sale, line, userId, now));
        }

        foreach (var payment in payments)
        {
            db.Payments.Add(Payment.RecordProductSale(
                ids, brandId, branchId, body.CustomerId, sale.Id, AppointmentPayments.ToDomain(payment.Method), payment.Amount, userId, now));
        }

        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, branchId, ct)).Date;
        AccrueCommissions(sale, products, staffPercent, today, now);
        await db.SaveChangesAsync(ct);
        return sale;
    }

    // Kural: dilim-11 kabul kriteri 9; sözleşme manageReturnProducts
    public async Task<Result<ProductSale>> ReturnAsync(
        Guid brandId, Guid productSaleId, ProductReturnRequest body, BranchScope scope, uint expectedVersion, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        await LockSaleAsync(productSaleId, ct);
        var sale = await db.ProductSales.Include(s => s.Lines).Include(s => s.Returns)
            .SingleOrDefaultAsync(s => s.Id == productSaleId && s.BrandId == brandId, ct);
        if (sale is null || !scope.Includes(sale.BranchId))
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(sale, sale.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        if ((body.Lines ?? []).Any(l => l.LineId is null || l.Quantity is null))
        {
            return Error.Validation("lines", "required");
        }

        var now = clock.GetCurrentInstant();
        var restock = body.Restock ?? true;
        var returned = sale.Return(ids, [.. (body.Lines ?? []).Select(l => (l.LineId!.Value, l.Quantity!.Value))], restock, body.Reason, userId, now);
        if (!returned.IsSuccess)
        {
            return returned.Error;
        }

        var productReturn = returned.Value;
        db.ProductReturns.Add(productReturn);
        var linesById = sale.Lines.ToDictionary(l => l.Id);
        if (restock)
        {
            await ProductStockLedger.LockAsync(db, sale.BranchId, productReturn.Lines.Select(l => linesById[l.ProductSaleLineId].ProductId), ct);
            foreach (var line in productReturn.Lines)
            {
                db.ProductStockMovements.Add(ProductStockMovement.Returned(ids, brandId, sale, linesById[line.ProductSaleLineId], line.Quantity, userId, now));
            }
        }

        productReturn.Refund(ids, await SalePaymentsAsync(brandId, sale.Id, ct));
        await ReverseCommissionsAsync(brandId, sale, productReturn, linesById, now, ct);
        await db.SaveChangesAsync(ct);
        return sale;
    }

    /// <summary>Satışa tahsis edilen tahsilatlar (ödeme sırasıyla) ve her birinin ürün satışı payı.</summary>
    private async Task<IReadOnlyList<(Payment Payment, long ProductShareMinor)>> SalePaymentsAsync(Guid brandId, Guid saleId, CancellationToken ct)
    {
        var rows = await (from a in db.PaymentAllocations
                          join p in db.Payments on a.PaymentId equals p.Id
                          where a.BrandId == brandId && a.TargetType == AllocationTargetType.ProductSale && a.TargetId == saleId
                          orderby p.PaidUtc, p.Id
                          select new { Payment = p, a.AmountMinor }).ToListAsync(ct);
        return [.. rows.Select(r => (r.Payment, r.AmountMinor))];
    }

    private void AccrueCommissions(ProductSale sale, Dictionary<Guid, Product> products, decimal? staffPercent, LocalDate today, Instant now)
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
                    ids, sale.BrandId, sale.BranchId, staffId, line.Id, new Money(line.LineTotalMinor, sale.Currency), percent, today, now));
            }
        }
    }

    /// <summary>İade edilen adetlerin satış primine ters kayıt (taban = adet × birim fiyat).</summary>
    private async Task ReverseCommissionsAsync(
        Guid brandId, ProductSale sale, ProductReturn productReturn, Dictionary<Guid, ProductSaleLine> lines, Instant now, CancellationToken ct)
    {
        var lineIds = productReturn.Lines.Select(l => (Guid?)l.ProductSaleLineId).ToList();
        var entries = await db.CommissionEntries
            .Where(c => c.BrandId == brandId && c.Type == CommissionType.Sale && c.ReversesEntryId == null && lineIds.Contains(c.ProductSaleLineId))
            .ToDictionaryAsync(c => c.ProductSaleLineId!.Value, ct);
        if (entries.Count == 0)
        {
            return;
        }

        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, sale.BranchId, ct)).Date;
        foreach (var line in productReturn.Lines.Where(l => entries.ContainsKey(l.ProductSaleLineId)))
        {
            var entry = entries[line.ProductSaleLineId];
            db.CommissionEntries.Add(entry.Reverse(ids, Math.Min(lines[line.ProductSaleLineId].UnitPriceMinor * line.Quantity, entry.BasisMinor), today, now));
        }
    }

    /// <summary>Aynı satışa eşzamanlı iadeler sıralı yürür (satır adetleri ayrı satırlarda tutulur).</summary>
    private async Task LockSaleAsync(Guid productSaleId, CancellationToken ct)
    {
        var key = $"product-sale:{productSaleId}";
        await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({key}, 0))", ct);
    }

    /// <summary>Biçim denetimi (400): şube, satırlar (1–20, adet, tekrar) ve ödeme satırları (1–3, yöntem, tutar).</summary>
    private static (List<CompletionPaymentLine> Payments, Dictionary<string, string[]> Errors) Validate(ProductSaleRequest body)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (body.BranchId is null)
        {
            errors["branchId"] = ["required"];
        }

        var lines = body.Lines ?? [];
        if (lines.Any(l => l.ProductId is null))
        {
            errors["lines.productId"] = ["required"];
        }
        else if (ProductSale.Validate([.. lines.Select(l => (l.ProductId!.Value, l.Quantity ?? 0))]) is { FieldErrors: { } invalid })
        {
            foreach (var (key, value) in invalid)
            {
                errors[key] = [.. value];
            }
        }

        return (ReadPayments(body.Payments, PlatformDefaults.DefaultCurrency, errors), errors);
    }

    private static List<CompletionPaymentLine> ReadPayments(
        IReadOnlyList<ProductPaymentRequest>? requests, Currency currency, Dictionary<string, string[]> errors)
    {
        var result = new List<CompletionPaymentLine>();
        if (requests is not { Count: > 0 and <= MaxPayments })
        {
            errors["payments"] = [requests is null or { Count: 0 } ? "required" : "too_many"];
            return result;
        }

        for (var i = 0; i < requests.Count; i++)
        {
            var amount = MoneyInput.Read(requests[i].Amount, $"payments[{i}].amount", currency, errors);
            if (!Enum.TryParse<CollectedPaymentMethod>(requests[i].Method, ignoreCase: false, out var method) || !Enum.IsDefined(method))
            {
                errors[$"payments[{i}].method"] = [requests[i].Method is null ? "required" : "invalid_format"];
            }
            else if (amount is { } money)
            {
                result.Add(new CompletionPaymentLine(method, money));
            }
        }

        return result;
    }
}
