using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Features.Completion;

/// <summary>
/// "Tamamla ve ödeme al" (A11; dilim-05 KK5; sözleşme manageCompleteAppointment). Sıra: yükle → kapsam (404) → If-Match (412)
/// → biçim (400) → durum (409 invalid_state_transition) → "Paketten" (kalem 400; seans Sales'te ayrılır, uygun değilse 409
/// package_session_unavailable) → "Sadakat hediyesini kullan" (hak Sales'te; uygun değilse 409 loyalty_reward_unavailable) → "Hediye çeki"
/// (çek Sales'te kilitlenir; uygun değilse 409 gift_voucher_unavailable; C4) → toplam (ödeme satırları + çekler) (409 payment_total_mismatch) → geçiş → Sales'te tahsilatlar, 0 TL'lik paket kayıtları ve
/// hizmet primi (<see cref="IAppointmentPayments"/>) →
/// müşteri sayaçları → kaydet → sadakat damgası (<see cref="ILoyaltyCards"/>) → <see cref="AppointmentCompleted"/>. Hepsi aynı bağlantı ve transaction'dadır: randevunun yazımı
/// düşerse (412) tahsilat ve prim de geri alınır.
/// </summary>
internal sealed class AppointmentCompletions(
    SchedulingDbContext db,
    IAppointmentPayments payments,
    IPackageSessions packageSessions,
    ILoyaltyCards loyaltyCards,
    IGiftVouchers giftVouchers,
    IProductSales productSales,
    ICustomerDirectory customers,
    ITenantQueries tenants,
    IOutbox outbox,
    IClock clock)
{

    // Kural: durum-makinesi.md A11
    public async Task<Result<Appointment>> CompleteAsync(
        Guid brandId, Guid appointmentId, ManageCompleteRequest body, ManageAccess access, Guid? userId, uint expectedVersion, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        ArgumentNullException.ThrowIfNull(access);
        var appointment = await db.Appointments.Include(a => a.Items).ThenInclude(i => i.Segments).SingleOrDefaultAsync(a => a.Id == appointmentId, ct);
        if (appointment is null || !access.Covers(appointment))
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(appointment, appointment.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var currency = Enum.TryParse<Currency>(appointment.CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;
        var checkedBody = Precheck(body, appointment, currency);
        if (!checkedBody.IsSuccess)
        {
            return checkedBody.Error;
        }

        var quoted = await productSales.QuoteAsync(
            new ProductQuoteRequest(brandId, appointment.BranchId, body.Products(), Seller(body, appointment), body.ProductSellerStaffId is not null), ct);
        if (!quoted.IsSuccess)
        {
            return quoted.Error;
        }

        var zone = await ZoneAsync(brandId, appointment.BranchId, ct);
        var vouchers = body.GiftVoucherUses(currency);
        var redeemed = await RedeemAllAsync(brandId, appointment, body, vouchers, zone, userId, ct);
        if (!redeemed.IsSuccess)
        {
            return redeemed.Error;
        }

        var lines = body.Lines(currency);
        var voucherMinor = vouchers.Sum(v => v.Amount.AmountMinor);
        var retainedDeposit = appointment.RetainedDepositMinor;
        var now = clock.GetCurrentInstant();
        var completed = Complete(appointment, lines.Sum(l => l.Amount.AmountMinor) + voucherMinor, voucherMinor, quoted.Value, now, userId);
        if (!completed.IsSuccess)
        {
            return completed.Error;
        }

        var recorded = await RecordAsync(
            brandId, appointment, currency, lines, retainedDeposit, voucherMinor, (body.Products(), Seller(body, appointment)), zone, now, userId, ct);
        if (!recorded.IsSuccess)
        {
            return recorded.Error;
        }

        await db.SaveChangesAsync(ct);
        await AwardStampAsync(brandId, appointment, zone, now, ct);
        await EnqueueCompletedAsync(brandId, appointment, now, userId, ct);
        return appointment;
    }

    private Task EnqueueCompletedAsync(Guid brandId, Appointment appointment, Instant now, Guid? userId, CancellationToken ct) =>
        outbox.EnqueueAsync(
            new AppointmentCompleted(
                brandId,
                appointment.Id,
                appointment.BranchId,
                appointment.BrandCustomerId,
                now,
                [.. appointment.Items.Where(i => i.Status == AppointmentItemStatus.Completed && i.StaffId is not null)
                    .OrderBy(i => i.SeqNo).Select(i => i.StaffId!.Value).Distinct()],
                userId),
            ct);

    /// <summary>"Paketten", "Sadakat hediyesini kullan" ve "Hediye çeki" sırayla; ilk hata döner.</summary>
    private async Task<Result> RedeemAllAsync(
        Guid brandId, Appointment appointment, ManageCompleteRequest body, IReadOnlyList<GiftVoucherUse> vouchers, DateTimeZone zone, Guid? userId,
        CancellationToken ct)
    {
        var redeemed = await RedeemAsync(brandId, appointment, body, zone, ct);
        if (redeemed.IsSuccess)
        {
            redeemed = await RedeemRewardAsync(brandId, appointment, body.LoyaltyRewardRedemption, zone, userId, ct);
        }

        return redeemed.IsSuccess ? await RedeemGiftVouchersAsync(brandId, appointment, vouchers, zone, userId, ct) : redeemed;
    }

    /// <summary>
    /// "Ürünler" (C3): alınacak tutara ürün toplamı eklenir; hediye çeki ürünü ödemez (çekler hizmet kısmını aşarsa 400
    /// errors.giftVoucherRedemptions). Toplam tutmazsa 409 payment_total_mismatch, meta.expectedAmountMinor ürünler dahil.
    /// </summary>
    // Kural: sözleşme manageCompleteAppointment (productLines); dilim-11 kabul kriteri 5
    private static Result Complete(Appointment appointment, long paidMinor, long voucherMinor, long productMinor, Instant now, Guid? userId)
    {
        if (productMinor > 0 && appointment.CanComplete().IsSuccess)
        {
            if (voucherMinor > appointment.AmountDueMinor)
            {
                return Error.Validation("giftVoucherRedemptions", "out_of_range");
            }

            if (paidMinor != appointment.AmountDueMinor + productMinor)
            {
                return Error.Conflict(
                    ErrorCodes.PaymentTotalMismatch,
                    new Dictionary<string, object?>(StringComparer.Ordinal) { [Appointment.ExpectedAmountMeta] = appointment.AmountDueMinor + productMinor });
            }
        }

        return appointment.Complete(paidMinor - productMinor, now, userId);
    }

    /// <summary>Ürün satış primi alan personel: istekte verilen, yoksa randevunun ilk kalemindeki personel (C3).</summary>
    private static Guid? Seller(ManageCompleteRequest body, Appointment appointment) =>
        body.ProductSellerStaffId ?? appointment.Items.Where(i => i.Status != AppointmentItemStatus.Cancelled).OrderBy(i => i.SeqNo).FirstOrDefault()?.StaffId;

    /// <summary>Biçim (400) ve durum (409) denetimi; paket ve toplam sonra denetlenir.</summary>
    private static Result Precheck(ManageCompleteRequest body, Appointment appointment, Currency currency)
    {
        var errors = body.Validate(currency);
        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        return appointment.CanComplete();
    }

    /// <summary>
    /// "Paketten" (W1): kalemler randevuda paketten düşülür, seanslar Sales'te ayrılır (aynı transaction; toplam tutmazsa birlikte
    /// geri alınır). Kalem yoksa, etkin değilse veya zaten paketten düşülüyorsa 400; seans uygun değilse 409
    /// package_session_unavailable.
    /// </summary>
    // Kural: sözleşme manageCompleteAppointment (packageRedemptions); durum-makinesi.md A11
    private async Task<Result> RedeemAsync(Guid brandId, Appointment appointment, ManageCompleteRequest body, DateTimeZone zone, CancellationToken ct)
    {
        var redemptions = body.PackageRedemptions ?? [];
        var claims = new List<PackageSessionClaim>();
        for (var i = 0; i < redemptions.Count; i++)
        {
            var (itemId, packageItemId) = (redemptions[i].AppointmentItemId!.Value, redemptions[i].CustomerPackageItemId!.Value);
            var redeemed = appointment.RedeemFromPackage(itemId, packageItemId, $"packageRedemptions[{i}].appointmentItemId");
            if (!redeemed.IsSuccess)
            {
                return redeemed;
            }

            claims.Add(new PackageSessionClaim(itemId, appointment.Items.Single(x => x.Id == itemId).ServiceId, packageItemId));
        }

        return claims.Count == 0
            ? Result.Success()
            : await packageSessions.ReserveAsync(
                new PackageSessionReservation(
                    brandId, appointment.BranchId, appointment.BrandCustomerId, appointment.Id, appointment.StartUtc.InZone(zone).Date, claims),
                ct);
    }

    /// <summary>
    /// "Sadakat hediyesini kullan" (C6): kalem 0 TL "Hediye" olur (alınacak tutardan düşer), hak Sales'te kullanılır (aynı transaction).
    /// Kalem yoksa veya etkin değilse 400; kalem paketten düşülüyorsa veya hak uygun değilse 409 loyalty_reward_unavailable.
    /// </summary>
    // Kural: dilim-08 kabul kriteri 5, 6
    private async Task<Result> RedeemRewardAsync(
        Guid brandId, Appointment appointment, LoyaltyRewardRedemptionRequest? request, DateTimeZone zone, Guid? userId, CancellationToken ct)
    {
        if (request is null)
        {
            return Result.Success();
        }

        var (itemId, rewardId) = (request.AppointmentItemId!.Value, request.LoyaltyRewardId!.Value);
        var marked = appointment.RedeemLoyaltyReward(itemId, rewardId, "loyaltyRewardRedemption.appointmentItemId");
        if (!marked.IsSuccess)
        {
            return marked;
        }

        var item = appointment.Items.Single(i => i.Id == itemId);
        return await loyaltyCards.RedeemAsync(
            new LoyaltyRewardRedemption(
                brandId, appointment.BrandCustomerId, rewardId, itemId, item.ServiceId, clock.GetCurrentInstant().InZone(zone).Date, userId),
            ct);
    }

    /// <summary>
    /// "Hediye çeki" (C4): çekten düşülen tutarlar Sales'te çek satırları kilitlenerek kullanılır (aynı transaction; toplam tutmazsa birlikte
    /// geri alınır). Aynı çek iki kez yazılırsa veya çek uygun değilse 409 gift_voucher_unavailable.
    /// </summary>
    // Kural: dilim-09 kabul kriteri 4, 5, 6
    private async Task<Result> RedeemGiftVouchersAsync(
        Guid brandId, Appointment appointment, IReadOnlyList<GiftVoucherUse> uses, DateTimeZone zone, Guid? userId, CancellationToken ct)
    {
        if (uses.Count == 0)
        {
            return Result.Success();
        }

        var duplicate = uses.GroupBy(u => u.GiftVoucherId).FirstOrDefault(g => g.Count() > 1);
        if (duplicate is not null)
        {
            return Error.Conflict(
                ErrorCodes.GiftVoucherUnavailable,
                new Dictionary<string, object?>(StringComparer.Ordinal) { [IGiftVouchers.GiftVoucherMeta] = duplicate.Key });
        }

        return await giftVouchers.RedeemAsync(
            new GiftVoucherRedemptionBatch(
                brandId, appointment.BranchId, appointment.BrandCustomerId, appointment.Id, uses, clock.GetCurrentInstant().InZone(zone).Date, userId),
            ct);
    }

    /// <summary>Sadakat damgası: hediye dışı tamamlanan kalemlerin hizmetleriyle (yalnız hediye kalemi damga vermez; C6).</summary>
    // Kural: dilim-08 kabul kriteri 2, 3, 7
    private Task AwardStampAsync(Guid brandId, Appointment appointment, DateTimeZone zone, Instant now, CancellationToken ct) =>
        loyaltyCards.AwardForCompletionAsync(
            new LoyaltyCompletion(
                brandId,
                appointment.BrandCustomerId,
                appointment.Id,
                [.. appointment.Items.Where(i => i.Status == AppointmentItemStatus.Completed && !i.IsLoyaltyReward).Select(i => i.ServiceId).Distinct()],
                now.InZone(zone).Date),
            ct);

    private async Task<DateTimeZone> ZoneAsync(Guid brandId, Guid branchId, CancellationToken ct)
    {
        var zoneId = await tenants.GetBranchTimeZoneAsync(brandId, branchId, ct) ?? PlatformDefaults.DefaultTimeZoneId;
        return DateTimeZoneProviders.Tzdb.GetZoneOrNull(zoneId) ?? DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];
    }

    /// <summary>Sales'te tahsilatlar ve hizmet primi, Customers'ta sayaçlar (aynı transaction).</summary>
    private async Task<Result> RecordAsync(
        Guid brandId,
        Appointment appointment,
        Currency currency,
        IReadOnlyList<CompletionPaymentLine> lines,
        long retainedDeposit,
        long giftVoucherMinor,
        (IReadOnlyList<ProductLineDraft> Lines, Guid? Seller) products,
        DateTimeZone zone,
        Instant now,
        Guid? userId,
        CancellationToken ct)
    {
        var items = appointment.Items.Where(i => i.Status == AppointmentItemStatus.Completed).OrderBy(i => i.SeqNo).ToList();
        await payments.RecordCompletionAsync(
            new AppointmentCompletionRequest(
                brandId,
                appointment.BranchId,
                appointment.BrandCustomerId,
                appointment.Id,
                currency,
                lines,
                [.. items.Select(i => new CompletedItem(i.Id, i.ServiceId, i.StaffId, i.NetAmountMinor, i.CustomerPackageItemId, i.LoyaltyRewardId))],
                retainedDeposit,
                now.InZone(zone).Date,
                userId,
                giftVoucherMinor,
                products.Lines,
                products.Lines.Count > 0 ? products.Seller : null),
            ct);

        return await customers.ApplyCountersAsync(
            brandId,
            appointment.BrandCustomerId,
            new CustomerCounterChange(Visits: 1, SpentMinor: appointment.PayableAmountMinor, VisitedOn: appointment.StartUtc.InZone(zone).Date),
            ct);
    }
}
