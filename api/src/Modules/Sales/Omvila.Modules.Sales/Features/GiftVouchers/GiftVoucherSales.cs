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

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>
/// Hediye çeki satışı ve iptali (sözleşme manageSellGiftVoucher, manageCancelGiftVoucher; dilim-09 kabul kriteri 1, 2, 7). Satış tek
/// transaction'da GiftVoucher(Active) + Payment (yöntem, çek tutarı, GiftVoucher tahsisi) yazar; satış primi yoktur. İptal yalnız hiç
/// kullanılmamış Active çekte; satış tahsilatı tutarın tamamıyla iade işaretlenir. Bildirim üretilmez.
/// </summary>
internal sealed class GiftVoucherSales(
    SalesDbContext db, ICustomerDirectory customers, ITenantQueries tenants, GiftVoucherCode codes, IIdGenerator ids, IClock clock)
{
    /// <summary>Kod çakışmasında yeniden deneme sayısı (32^8 olasılıkta çakışma pratikte görülmez).</summary>
    private const int CodeAttempts = 5;

    // Kural: dilim-09 kabul kriteri 1, 2; sözleşme manageSellGiftVoucher
    public async Task<Result<GiftVoucher>> SellAsync(Guid brandId, GiftVoucherSaleRequest body, BranchScope scope, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        var currency = PlatformDefaults.DefaultCurrency;
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (body.BranchId is null)
        {
            errors["branchId"] = ["required"];
        }

        var amount = MoneyInput.Read(body.Amount, "amount", currency, errors);
        if (body.ValidityDays is null)
        {
            errors["validityDays"] = ["required"];
        }

        if (body.PaymentMethod is null)
        {
            errors["paymentMethod"] = ["required"];
        }
        else if (!Enum.GetNames<CollectedPaymentMethod>().Contains(body.PaymentMethod, StringComparer.Ordinal))
        {
            errors["paymentMethod"] = ["invalid_format"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        var branchId = body.BranchId!.Value;
        if (!scope.Includes(branchId) || !await tenants.BranchExistsAsync(brandId, branchId, ct))
        {
            return Error.NotFound();
        }

        if (body.PurchaserCustomerId is { } purchaser && (await customers.GetDisplayInfoAsync(brandId, [purchaser], ct)).Count == 0)
        {
            return Error.Validation("purchaserCustomerId", "out_of_range");
        }

        var now = clock.GetCurrentInstant();
        var today = now.InZone(await BranchCalendar.ZoneAsync(tenants, brandId, branchId, ct)).Date;
        var sold = GiftVoucher.Sell(
            ids, brandId, branchId, await NewCodeAsync(brandId, ct), amount!.Value, body.ValidityDays!.Value, today, body.PurchaserCustomerId, userId, now);
        if (!sold.IsSuccess)
        {
            return sold.Error;
        }

        var voucher = sold.Value;
        db.GiftVouchers.Add(voucher);
        db.Payments.Add(Payment.RecordGiftVoucherSale(
            ids, brandId, branchId, voucher.PurchaserBrandCustomerId, voucher.Id,
            AppointmentPayments.ToDomain(Enum.Parse<CollectedPaymentMethod>(body.PaymentMethod!)), amount.Value, userId, now));
        await db.SaveChangesAsync(ct);
        return voucher;
    }

    // Kural: dilim-09 kabul kriteri 7; sözleşme manageCancelGiftVoucher
    public async Task<Result<GiftVoucher>> CancelAsync(
        Guid brandId, Guid giftVoucherId, GiftVoucherCancelRequest body, BranchScope scope, uint expectedVersion, Guid? userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(scope);
        var voucher = await db.GiftVouchers.Include(v => v.Redemptions).SingleOrDefaultAsync(v => v.Id == giftVoucherId && v.BrandId == brandId, ct);
        if (voucher is null || !scope.Includes(voucher.BranchId))
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(voucher, voucher.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var now = clock.GetCurrentInstant();
        var cancelled = voucher.Cancel(body.Reason, userId, now);
        if (!cancelled.IsSuccess)
        {
            return cancelled.Error;
        }

        var payment = await SalePaymentQuery(db, brandId, voucher.Id).SingleAsync(ct);
        payment.MarkRefunded(new Money(payment.AmountMinor, voucher.Currency), now);
        await db.SaveChangesAsync(ct);
        return voucher;
    }

    /// <summary>Çekin satış tahsilatı (GiftVoucher tahsisli tek Payment).</summary>
    internal static IQueryable<Payment> SalePaymentQuery(SalesDbContext db, Guid brandId, Guid giftVoucherId) =>
        from a in db.PaymentAllocations
        join p in db.Payments on a.PaymentId equals p.Id
        where a.BrandId == brandId && a.TargetType == AllocationTargetType.GiftVoucher && a.TargetId == giftVoucherId
        select p;

    private async Task<string> NewCodeAsync(Guid brandId, CancellationToken ct)
    {
        for (var attempt = 1; ; attempt++)
        {
            var code = codes.New();
            if (attempt >= CodeAttempts || !await db.GiftVouchers.AnyAsync(v => v.BrandId == brandId && v.Code == code, ct))
            {
                return code;
            }
        }
    }
}
