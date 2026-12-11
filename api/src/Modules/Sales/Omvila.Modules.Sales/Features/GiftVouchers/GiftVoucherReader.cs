using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>
/// Hediye çeki okuma modeli (sözleşme manageListGiftVouchers, manageGetGiftVoucher, manageLookupGiftVoucher). Şube adı Tenancy,
/// satın alan ve kullanan müşteri Customers, kullanılan randevunun hizmetleri Scheduling sözleşmesinden toplu okunur. Telefon maskeli.
/// Satışı ve iptali kaydeden kullanıcının adı marka bağlamında okunamadığından boş döner (Kasa'daki collectedByName gibi).
/// </summary>
internal sealed class GiftVoucherReader(
    SalesDbContext db, ICustomerDirectory customers, IAppointmentQueries appointments, ITenantQueries tenants, IClock clock)
{
    /// <summary>Şube kapsamındaki çekler (şube yöneticisi yalnız kendi şubelerinde satılanları görür).</summary>
    public IQueryable<GiftVoucher> Scoped(Guid brandId, BranchScope scope)
    {
        ArgumentNullException.ThrowIfNull(scope);
        var query = db.GiftVouchers.AsNoTracking().Where(v => v.BrandId == brandId);
        if (scope.All)
        {
            return query;
        }

        var branchIds = scope.BranchIds.ToList();
        return query.Where(v => branchIds.Contains(v.BranchId));
    }

    public async Task<IReadOnlyList<GiftVoucherSummaryView>> MapSummariesAsync(Guid brandId, IReadOnlyList<GiftVoucher> vouchers, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(vouchers);
        if (vouchers.Count == 0)
        {
            return [];
        }

        var branches = await BranchNamesAsync(brandId, ct);
        var names = await customers.GetDisplayInfoAsync(
            brandId, [.. vouchers.Where(v => v.PurchaserBrandCustomerId is not null).Select(v => v.PurchaserBrandCustomerId!.Value).Distinct()], ct);
        return [.. vouchers.Select(v => Summary(v, branches, names))];
    }

    public async Task<GiftVoucherDetailView> MapDetailAsync(Guid brandId, GiftVoucher voucher, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(voucher);
        var summary = (await MapSummariesAsync(brandId, [voucher], ct))[0];
        var method = await GiftVoucherSales.SalePaymentQuery(db, brandId, voucher.Id).AsNoTracking().Select(p => p.Method).SingleAsync(ct);
        var redemptions = voucher.Redemptions.OrderBy(r => r.RedeemedUtc).ThenBy(r => r.Id).ToList();
        var paymentIds = redemptions.Select(r => r.PaymentId).ToList();
        var payers = await db.Payments.AsNoTracking().Where(p => p.BrandId == brandId && paymentIds.Contains(p.Id))
            .ToDictionaryAsync(p => p.Id, p => p.BrandCustomerId, ct);
        var contexts = await appointments.GetPaymentContextsAsync(brandId, [.. redemptions.Select(r => r.AppointmentId).Distinct()], ct);
        var names = await customers.GetDisplayInfoAsync(
            brandId, [.. payers.Values.Where(c => c is not null).Select(c => c!.Value).Distinct()], ct);
        var currency = voucher.Currency;
        return new GiftVoucherDetailView(
            summary.Id,
            summary.Code,
            summary.DisplayCode,
            summary.BranchId,
            summary.BranchName,
            summary.Amount,
            summary.Balance,
            summary.SoldUtc,
            summary.ExpiresOn,
            summary.Purchaser,
            summary.Status,
            summary.Version,
            method.ToString(),
            null,
            voucher.CancelledUtc,
            null,
            voucher.CancelReason,
            [.. redemptions.Select(r => new GiftVoucherRedemptionView(
                r.Id,
                r.AppointmentId,
                r.BranchId,
                new Money(r.AmountMinor, currency),
                r.RedeemedUtc,
                payers.TryGetValue(r.PaymentId, out var payer) && payer is { } cid ? Customer(cid, names) : null,
                contexts.TryGetValue(r.AppointmentId, out var context) ? context.ServiceNames : []))]);
    }

    /// <summary>
    /// HediyeCekleri üst blokları: çağıranın şube kapsamında, süzgeçten bağımsız. "Bu ay" ve "yakında bitiyor" markanın yerel takvimiyle.
    /// </summary>
    // Kural: dilim-09 § Ekranlar (HediyeCekleri); sureler-ve-ayarlar.md § Hediye çeki (GiftVoucherExpiringSoonDays)
    public async Task<GiftVoucherListSummaryView> SummarizeAsync(Guid brandId, BranchScope scope, CancellationToken ct)
    {
        var zone = await BranchCalendar.ZoneAsync(tenants, brandId, null, ct);
        var today = clock.GetCurrentInstant().InZone(zone).Date;
        var monthStart = today.With(DateAdjusters.StartOfMonth).AtStartOfDayInZone(zone).ToInstant();
        var soon = today.PlusDays(PlatformDefaults.GiftVoucherExpiringSoonDays);
        var scoped = Scoped(brandId, scope);
        var active = await scoped.Where(v => v.Status == GiftVoucherStatus.Active)
            .Select(v => new { v.ExpiresOn, Balance = v.AmountMinor - v.Redemptions.Sum(r => r.AmountMinor) })
            .ToListAsync(ct);
        var soldThisMonth = await scoped.Where(v => v.SoldUtc >= monthStart && v.Status != GiftVoucherStatus.Cancelled)
            .GroupBy(_ => 1).Select(g => new { Count = g.Count(), Amount = g.Sum(v => v.AmountMinor) }).SingleOrDefaultAsync(ct);
        var redeemed = await scoped.SelectMany(v => v.Redemptions).Where(r => r.RedeemedUtc >= monthStart).SumAsync(r => (long?)r.AmountMinor, ct) ?? 0;
        var currency = PlatformDefaults.DefaultCurrency;
        return new GiftVoucherListSummaryView(
            active.Count,
            new Money(active.Sum(a => a.Balance), currency),
            soldThisMonth?.Count ?? 0,
            new Money(soldThisMonth?.Amount ?? 0, currency),
            active.Count(a => a.ExpiresOn >= today && a.ExpiresOn <= soon),
            new Money(redeemed, currency));
    }

    private async Task<Dictionary<Guid, string>> BranchNamesAsync(Guid brandId, CancellationToken ct) =>
        ((await tenants.GetSummaryAsync(brandId, null, ct))?.Branches ?? []).ToDictionary(b => b.Id, b => b.Name);

    private static GiftVoucherSummaryView Summary(
        GiftVoucher v, Dictionary<Guid, string> branches, IReadOnlyDictionary<Guid, CustomerDisplayInfo> names) =>
        new(
            v.Id,
            v.Code,
            GiftVoucherCode.Display(v.Code),
            v.BranchId,
            branches.TryGetValue(v.BranchId, out var name) ? name : string.Empty,
            new Money(v.AmountMinor, v.Currency),
            new Money(v.BalanceMinor, v.Currency),
            v.SoldUtc,
            v.ExpiresOn,
            v.PurchaserBrandCustomerId is { } cid ? Customer(cid, names) : null,
            v.Status.ToString(),
            ETagVersion.Format(v.Version));

    private static CustomerRefView? Customer(Guid brandCustomerId, IReadOnlyDictionary<Guid, CustomerDisplayInfo> names) =>
        names.TryGetValue(brandCustomerId, out var info) ? new CustomerRefView(info.BrandCustomerId, info.FullName, info.PhoneMasked) : null;
}
