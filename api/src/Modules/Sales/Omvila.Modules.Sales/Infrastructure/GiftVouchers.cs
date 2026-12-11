using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// <see cref="IGiftVouchers"/>: çek kullanımı isteğin transaction'ında yazılır. Çek satırları kimlik sırasıyla <c>FOR UPDATE</c> kilitlenir:
/// aynı çekin bakiyesi eşzamanlı iki kasada iki kez harcanamaz.
/// </summary>
internal sealed class GiftVouchers(SalesDbContext db, IIdGenerator ids, IClock clock) : IGiftVouchers
{
    // Kural: dilim-09 kabul kriteri 4, 5, 6
    public async Task<Result> RedeemAsync(GiftVoucherRedemptionBatch batch, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(batch);
        if (batch.Uses.Count == 0)
        {
            return Result.Success();
        }

        var voucherIds = batch.Uses.Select(u => u.GiftVoucherId).Distinct().Order().ToArray();
        var vouchers = await db.GiftVouchers
            .FromSql($"SELECT *, xmin FROM sales.gift_vouchers WHERE id = ANY({voucherIds}) ORDER BY id FOR UPDATE")
            .Where(v => v.BrandId == batch.BrandId)
            .Include(v => v.Redemptions)
            .ToDictionaryAsync(v => v.Id, ct);
        var now = clock.GetCurrentInstant();
        var payments = new List<Payment>();
        foreach (var use in batch.Uses)
        {
            if (!vouchers.TryGetValue(use.GiftVoucherId, out var voucher))
            {
                return Error.Conflict(
                    ErrorCodes.GiftVoucherUnavailable,
                    new Dictionary<string, object?>(StringComparer.Ordinal) { [IGiftVouchers.GiftVoucherMeta] = use.GiftVoucherId });
            }

            var payment = Payment.RecordGiftVoucherRedemption(
                ids, batch.BrandId, batch.BranchId, batch.BrandCustomerId, batch.AppointmentId, use.Amount, voucher.Code, batch.UserId, now);
            var redeemed = voucher.Redeem(ids, batch.AppointmentId, payment.Id, batch.BranchId, use.Amount, batch.Today, batch.UserId, now);
            if (!redeemed.IsSuccess)
            {
                return redeemed.Error;
            }

            payments.Add(payment);
            db.GiftVoucherRedemptions.Add(redeemed.Value);
        }

        db.Payments.AddRange(payments);
        await db.SaveChangesAsync(ct);
        return Result.Success();
    }
}
