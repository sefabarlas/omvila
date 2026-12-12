using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Cash;

/// <summary>
/// Tahsilat kayıtlarını sözleşme PaymentView satırına çevirir (Kasa tablosu ve müşteri kartı Ödemeler sekmesi). Müşteri adı
/// Customers, randevu hizmetleri / başlangıcı / ilk personel Scheduling sözleşmesinden, paket satışında paket adı, toplam seans ve
/// satan personel (Tenancy personel kartı), hediye çeki satışı ve kullanımında çek kodu toplu okunur; döngüde sorgu yoktur.
/// Kasada ve kartta tam telefon dönmez, yalnız maskeli.
/// </summary>
internal sealed class PaymentRows(SalesDbContext db, ICustomerDirectory customers, IAppointmentQueries appointments, ITenantQueries tenants)
{
    /// <param name="brandId">Marka.</param>
    /// <param name="payments">Tahsis kayıtlarıyla yüklenmiş tahsilatlar (sıra korunur).</param>
    /// <param name="recordedAfterDayClose">Tahsilat kendi gününün kapanışından sonra mı yazıldı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<IReadOnlyList<CashPaymentView>> MapAsync(
        Guid brandId, IReadOnlyList<Payment> payments, Func<Payment, bool> recordedAfterDayClose, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(payments);
        ArgumentNullException.ThrowIfNull(recordedAfterDayClose);
        if (payments.Count == 0)
        {
            return [];
        }

        var appointmentIds = payments.Select(Target).Where(t => t?.TargetType == AllocationTargetType.Appointment)
            .Select(t => t!.TargetId).Distinct().ToList();
        var withDeposit = await (from a in db.PaymentAllocations.AsNoTracking()
                                 join p in db.Payments.AsNoTracking() on a.PaymentId equals p.Id
                                 where a.BrandId == brandId && a.TargetType == AllocationTargetType.Appointment && appointmentIds.Contains(a.TargetId)
                                       && p.IsDeposit
                                 select a.TargetId).Distinct().ToListAsync(ct);
        var contexts = await appointments.GetPaymentContextsAsync(brandId, appointmentIds, ct);
        var customerIds = payments.Where(p => p.BrandCustomerId is not null).Select(p => p.BrandCustomerId!.Value).Distinct().ToList();
        var names = await customers.GetDisplayInfoAsync(brandId, customerIds, ct);
        var packageIds = payments.Select(Target).Where(t => t?.TargetType == AllocationTargetType.CustomerPackage)
            .Select(t => t!.TargetId).Distinct().ToList();
        var packages = await db.CustomerPackages.AsNoTracking()
            .Where(c => c.BrandId == brandId && packageIds.Contains(c.Id))
            .Select(c => new SoldPackage(c.Id, c.PackageNameSnapshot, c.Items.Sum(i => i.TotalSessions), c.SoldByStaffId, null))
            .ToListAsync(ct);
        var sellers = await tenants.GetStaffCardsAsync(
            brandId, [.. packages.Where(c => c.SoldByStaffId is not null).Select(c => c.SoldByStaffId!.Value).Distinct()], ct);
        var sold = packages.ToDictionary(
            c => c.Id, c => c with { SellerName = c.SoldByStaffId is { } s && sellers.TryGetValue(s, out var card) ? card.FullName : null });
        var vouchers = await VouchersAsync(brandId, payments, ct);
        var products = await ProductSalesAsync(brandId, payments, ct);
        return [.. payments.Select(p =>
        {
            var row = Row(p, recordedAfterDayClose(p), withDeposit, contexts, names, sold, vouchers);
            if (ProductAllocation(p) is not { } share)
            {
                return row;
            }

            var sale = products.TryGetValue(share.TargetId, out var found) ? found : default;
            return row with
            {
                ProductSaleId = share.TargetId,
                ProductSummary = sale.Summary,
                ProductAmount = new Money(share.AmountMinor, row.Amount.Currency),
                StaffName = string.Equals(row.Purpose, nameof(AllocationTargetType.ProductSale), StringComparison.Ordinal) ? sale.SellerName : row.StaffName,
            };
        })];
    }

    /// <summary>Ürün satışları (C3): satır özeti ("Onarıcı şampuan ×2") ve satan personel; anahtar satış kimliği.</summary>
    private async Task<Dictionary<Guid, (string Summary, string? SellerName)>> ProductSalesAsync(
        Guid brandId, IReadOnlyList<Payment> payments, CancellationToken ct)
    {
        var saleIds = payments.Select(ProductAllocation).Where(a => a is not null).Select(a => a!.TargetId).Distinct().ToList();
        if (saleIds.Count == 0)
        {
            return [];
        }

        var sales = await db.ProductSales.AsNoTracking().Include(s => s.Lines).Where(s => s.BrandId == brandId && saleIds.Contains(s.Id)).ToListAsync(ct);
        var sellers = await tenants.GetStaffCardsAsync(
            brandId, [.. sales.Where(s => s.SellerStaffId is not null).Select(s => s.SellerStaffId!.Value).Distinct()], ct);
        return sales.ToDictionary(
            s => s.Id,
            s => (string.Join(", ", s.Lines.OrderBy(l => l.Id).Select(l => $"{l.NameSnapshot} ×{l.Quantity}")),
                s.SellerStaffId is { } id && sellers.TryGetValue(id, out var card) ? card.FullName : (string?)null));
    }

    /// <summary>
    /// Hediye çeki satırları (C4): satışta tahsis hedefi çektir, kullanımda (yöntem GiftVoucher) çek kullanım defterinden bulunur.
    /// Anahtar tahsilat kimliğidir; değer çek kimliği ve kodu.
    /// </summary>
    private async Task<Dictionary<Guid, (Guid Id, string Code)>> VouchersAsync(Guid brandId, IReadOnlyList<Payment> payments, CancellationToken ct)
    {
        var sales = payments.Select(p => (Payment: p, Target: Target(p))).Where(x => x.Target?.TargetType == AllocationTargetType.GiftVoucher)
            .ToDictionary(x => x.Payment.Id, x => x.Target!.TargetId);
        var redemptionPaymentIds = payments.Where(p => p.Method == PaymentMethod.GiftVoucher).Select(p => p.Id).ToList();
        if (sales.Count == 0 && redemptionPaymentIds.Count == 0)
        {
            return [];
        }

        var redeemed = await db.GiftVoucherRedemptions.AsNoTracking()
            .Where(r => r.BrandId == brandId && redemptionPaymentIds.Contains(r.PaymentId))
            .ToDictionaryAsync(r => r.PaymentId, r => r.GiftVoucherId, ct);
        var voucherIds = sales.Values.Concat(redeemed.Values).Distinct().ToList();
        var codes = await db.GiftVouchers.AsNoTracking().Where(v => v.BrandId == brandId && voucherIds.Contains(v.Id))
            .ToDictionaryAsync(v => v.Id, v => v.Code, ct);
        return sales.Concat(redeemed).Where(x => codes.ContainsKey(x.Value))
            .ToDictionary(x => x.Key, x => (x.Value, codes[x.Value]));
    }

    /// <summary>
    /// Tahsilatın asıl hedefi: randevu tahsisi varsa o (tamamlamada ürün de satılırsa ödeme randevuya ve ürün satışına birlikte tahsis edilir;
    /// C3), yoksa ilk tahsis; tahsissiz kayıt hedefsizdir.
    /// </summary>
    private static PaymentAllocation? Target(Payment p) =>
        p.Allocations.FirstOrDefault(a => a.TargetType == AllocationTargetType.Appointment) ?? p.Allocations.OrderBy(a => a.Id).FirstOrDefault();

    /// <summary>Ürün satışına tahsis edilen pay (C3).</summary>
    private static PaymentAllocation? ProductAllocation(Payment p) => p.Allocations.FirstOrDefault(a => a.TargetType == AllocationTargetType.ProductSale);

    private static CashPaymentView Row(
        Payment p,
        bool afterClose,
        List<Guid> withDeposit,
        IReadOnlyDictionary<Guid, AppointmentPaymentContext> contexts,
        IReadOnlyDictionary<Guid, CustomerDisplayInfo> names,
        Dictionary<Guid, SoldPackage> sold,
        Dictionary<Guid, (Guid Id, string Code)> vouchers)
    {
        var target = Target(p);
        var currency = Enum.TryParse<Currency>(p.CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;
        var isPackage = target is { TargetType: AllocationTargetType.CustomerPackage };
        var isVoucherSale = target is { TargetType: AllocationTargetType.GiftVoucher };
        var voucher = vouchers.TryGetValue(p.Id, out var v) ? v : ((Guid Id, string Code)?)null;
        var appointmentId = target is { TargetType: AllocationTargetType.Appointment } ? target.TargetId : (Guid?)null;
        var context = appointmentId is { } id && contexts.TryGetValue(id, out var found) ? found : null;
        var package = isPackage && sold.TryGetValue(target!.TargetId, out var pkg) ? pkg : null;
        var customer = p.BrandCustomerId is { } cid && names.TryGetValue(cid, out var info)
            ? new CashCustomerRef(info.BrandCustomerId, info.FullName, info.PhoneMasked)
            : null;
        return new CashPaymentView(
            p.Id,
            p.BranchId,
            p.Method.ToString(),
            new Money(p.AmountMinor, currency),
            p.IsDeposit,
            p.Status.ToString(),
            p.RefundedAmountMinor > 0 ? new Money(p.RefundedAmountMinor, currency) : null,
            p.PaidUtc,
            null,
            p.Reference,
            target is { TargetType: AllocationTargetType.CustomerPackage or AllocationTargetType.GiftVoucher or AllocationTargetType.ProductSale }
                ? target.TargetType.ToString()
                : nameof(AllocationTargetType.Appointment),
            customer,
            appointmentId,
            context?.StartUtc,
            context?.ServiceNames ?? [],
            // "kalan": kaporadan sonra salonda alınan tutar; 0 TL'lik paketten düşüm ve hediye kalan sayılmaz.
            appointmentId is { } a && !p.IsDeposit && !p.IsZeroRecord && withDeposit.Contains(a),
            isPackage ? package?.SellerName : context?.StaffName,
            isPackage ? target!.TargetId : null,
            package?.Name,
            package?.TotalSessions,
            afterClose,
            voucher?.Id,
            voucher is { } found2 ? GiftVoucherCode.Display(found2.Code) : null);
    }

    /// <summary>Paket satışı satırı: paket adı (satıştaki kopya), toplam seans, satan personel.</summary>
    private sealed record SoldPackage(Guid Id, string Name, int TotalSessions, Guid? SoldByStaffId, string? SellerName);
}
