using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Tests;

// Kural: dilim-09 kabul kriteri 1, 2, 4, 5, 6, 7, 8; alan-modeli.md § GiftVoucher, GiftVoucherRedemption; sureler-ve-ayarlar.md
// § Hediye çeki (GiftVoucherMinAmountMinor, GiftVoucherMaxAmountMinor, GiftVoucherValidityOptionsDays).
public sealed class GiftVoucherTests
{
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1");
    private static readonly Guid Kadikoy = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b2");
    private static readonly Guid Nisantasi = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b3");
    private static readonly Guid Purchaser = Guid.Parse("0193a8f0-0000-7000-8000-0000000000c2");
    private static readonly Guid Appointment = Guid.Parse("0193a8f0-0000-7000-8000-0000000000d1");
    private static readonly Guid PaymentId = Guid.Parse("0193a8f0-0000-7000-8000-0000000000d2");
    private static readonly Guid User = Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1");
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 11, 9, 15);
    private static readonly LocalDate Today = new(2026, 12, 11);

    [Fact]
    public void Criterion1_Sell1500_Active_ExpiresAfterValidity_BalanceIsAmount()
    {
        var voucher = Sell(150000, 365);

        voucher.Status.ShouldBe(GiftVoucherStatus.Active);
        voucher.AmountMinor.ShouldBe(150000);
        voucher.BalanceMinor.ShouldBe(150000);
        voucher.CurrencyCode.ShouldBe("TRY");
        voucher.ExpiresOn.ShouldBe(new LocalDate(2027, 12, 11));
        voucher.BranchId.ShouldBe(Kadikoy);
        voucher.PurchaserBrandCustomerId.ShouldBe(Purchaser);
        voucher.SoldByUserId.ShouldBe(User);
        voucher.SoldUtc.ShouldBe(Now);
        voucher.Code.ShouldBe("7K4MQ2PX");
        voucher.IsUsableOn(Today).ShouldBeTrue();
    }

    [Theory]
    [InlineData(4900, 365, "amount")]
    [InlineData(5000050, 365, "amount")]
    [InlineData(150050, 365, "amount")]
    [InlineData(150000, 90, "validityDays")]
    public void Criterion2_AmountOrValidityOutOfRange_Is400(long amountMinor, int days, string field)
    {
        var sold = GiftVoucher.Sell(new Ids(), Brand, Kadikoy, "7K4MQ2PX", Money.Try(amountMinor), days, Today, null, User, Now);

        sold.IsSuccess.ShouldBeFalse();
        sold.Error!.Code.ShouldBe(ErrorCodes.ValidationFailed);
        sold.Error.FieldErrors.Keys.ShouldBe([field]);
    }

    [Theory]
    [InlineData(5000)]
    [InlineData(5000000)]
    public void Criterion2_LimitsAreInclusive(long amountMinor) =>
        GiftVoucher.Sell(new Ids(), Brand, Kadikoy, "7K4MQ2PX", Money.Try(amountMinor), 180, Today, null, null, Now).IsSuccess.ShouldBeTrue();

    [Fact]
    public void Criterion4_PartialRedemption_AnyBranch_LowersBalance_StaysActive()
    {
        var voucher = Sell(150000, 365);

        var redeemed = voucher.Redeem(new Ids(), Appointment, PaymentId, Nisantasi, Money.Try(104000), Today, User, Now);

        redeemed.IsSuccess.ShouldBeTrue();
        redeemed.Value.BranchId.ShouldBe(Nisantasi);
        redeemed.Value.AmountMinor.ShouldBe(104000);
        redeemed.Value.GiftVoucherId.ShouldBe(voucher.Id);
        voucher.BalanceMinor.ShouldBe(46000);
        voucher.Status.ShouldBe(GiftVoucherStatus.Active);
    }

    [Fact]
    public void Criterion5_RedeemWholeBalance_Redeemed_ThenUnavailable()
    {
        var voucher = Sell(150000, 365);
        voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(150000), Today, User, Now).IsSuccess.ShouldBeTrue();

        voucher.Status.ShouldBe(GiftVoucherStatus.Redeemed);
        voucher.BalanceMinor.ShouldBe(0);
        Unavailable(voucher.Redeem(new Ids(100), Appointment, PaymentId, Kadikoy, Money.Try(100), Today, User, Now), voucher);
    }

    [Fact]
    public void Criterion6_MoreThanBalance_Expired_OrZero_Is409GiftVoucherUnavailable()
    {
        var voucher = Sell(150000, 180);

        Unavailable(voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(150100), Today, User, Now), voucher);
        Unavailable(voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(0), Today, User, Now), voucher);
        voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(100), voucher.ExpiresOn, User, Now).IsSuccess
            .ShouldBeTrue("son gün dahil");
        Unavailable(voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(100), voucher.ExpiresOn.PlusDays(1), User, Now), voucher);
    }

    [Fact]
    public void Criterion7_CancelUnused_RequiresReason_SetsCancelled()
    {
        var voucher = Sell(150000, 365);

        voucher.Cancel("  ", User, Now).Error!.FieldErrors["reason"].ShouldBe(["required"]);
        voucher.Cancel(new string('x', GiftVoucher.CancelReasonMaxLength + 1), User, Now).Error!.FieldErrors["reason"].ShouldBe(["too_long"]);
        voucher.Cancel(" Yanlış tutar girildi ", User, Now).IsSuccess.ShouldBeTrue();

        voucher.Status.ShouldBe(GiftVoucherStatus.Cancelled);
        voucher.CancelReason.ShouldBe("Yanlış tutar girildi");
        voucher.CancelledByUserId.ShouldBe(User);
        voucher.CancelledUtc.ShouldBe(Now);
        voucher.IsUsableOn(Today).ShouldBeFalse();
        voucher.Cancel("tekrar", User, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
    }

    [Fact]
    public void Criterion7_CancelAfterAnyRedemption_Is409()
    {
        var voucher = Sell(150000, 365);
        voucher.Redeem(new Ids(), Appointment, PaymentId, Kadikoy, Money.Try(1000), Today, User, Now);

        voucher.Cancel("Müşteri vazgeçti", User, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        voucher.Status.ShouldBe(GiftVoucherStatus.Active);
    }

    [Fact]
    public void Criterion8_ExpireIfPast_OnlyActiveAfterLastDay_Idempotent()
    {
        var voucher = Sell(150000, 180);

        voucher.ExpireIfPast(voucher.ExpiresOn).ShouldBeFalse("son gün dahil");
        voucher.ExpireIfPast(voucher.ExpiresOn.PlusDays(1)).ShouldBeTrue();
        voucher.Status.ShouldBe(GiftVoucherStatus.Expired);
        voucher.ExpireIfPast(voucher.ExpiresOn.PlusDays(2)).ShouldBeFalse();

        var cancelled = Sell(150000, 180);
        cancelled.Cancel("Yanlış satış", User, Now);
        cancelled.ExpireIfPast(cancelled.ExpiresOn.PlusDays(1)).ShouldBeFalse();
        cancelled.Status.ShouldBe(GiftVoucherStatus.Cancelled);
    }

    [Fact]
    public void Purchaser_MovesOnMerge_ClearsOnErasure()
    {
        var voucher = Sell(150000, 365);
        var survivor = Guid.Parse("0193a8f0-0000-7000-8000-0000000000c3");

        voucher.MovePurchaserTo(survivor);
        voucher.PurchaserBrandCustomerId.ShouldBe(survivor);
        voucher.ErasePurchaser();
        voucher.PurchaserBrandCustomerId.ShouldBeNull();
    }

    [Theory]
    [InlineData("7k4m-q2px", "7K4MQ2PX")]
    [InlineData(" 7K4M Q2PX ", "7K4MQ2PX")]
    [InlineData("7K4MQ2PX", "7K4MQ2PX")]
    [InlineData("7K4M-Q2P0", null)]
    [InlineData("7K4M-Q2P", null)]
    [InlineData("", null)]
    public void Code_Normalize(string input, string? expected) => GiftVoucherCode.Normalize(input).ShouldBe(expected);

    [Fact]
    public void Code_New_IsEightCharsFromAlphabet_DisplayHasDash()
    {
        var code = new GiftVoucherCode().New();

        code.Length.ShouldBe(GiftVoucherCode.Length);
        code.All(c => GiftVoucherCode.Alphabet.Contains(c, StringComparison.Ordinal)).ShouldBeTrue();
        GiftVoucherCode.Display("7K4MQ2PX").ShouldBe("7K4M-Q2PX");
        GiftVoucherCode.Fragment("q2-px").ShouldBe("Q2PX");
    }

    [Fact]
    public void Payment_GiftVoucherSale_IsCollection_Redemption_IsNot()
    {
        var voucher = Sell(150000, 365);
        var sale = Payment.RecordGiftVoucherSale(new Ids(), Brand, Kadikoy, null, voucher.Id, PaymentMethod.Card, Money.Try(150000), User, Now);
        var use = Payment.RecordGiftVoucherRedemption(new Ids(50), Brand, Nisantasi, Purchaser, Appointment, Money.Try(104000), voucher.Code, User, Now);

        sale.IsCollection.ShouldBeTrue();
        sale.BrandCustomerId.ShouldBeNull();
        sale.Allocations.ShouldHaveSingleItem().TargetType.ShouldBe(AllocationTargetType.GiftVoucher);
        sale.Allocations[0].TargetId.ShouldBe(voucher.Id);
        use.IsCollection.ShouldBeFalse();
        use.Method.ShouldBe(PaymentMethod.GiftVoucher);
        use.Reference.ShouldBe("7K4MQ2PX");
        use.Allocations.ShouldHaveSingleItem().TargetType.ShouldBe(AllocationTargetType.Appointment);
    }

    private static GiftVoucher Sell(long amountMinor, int days)
    {
        var sold = GiftVoucher.Sell(new Ids(), Brand, Kadikoy, "7K4MQ2PX", Money.Try(amountMinor), days, Today, Purchaser, User, Now);
        sold.IsSuccess.ShouldBeTrue();
        return sold.Value;
    }

    private static void Unavailable(Result<GiftVoucherRedemption> result, GiftVoucher voucher)
    {
        result.IsSuccess.ShouldBeFalse();
        result.Error!.Code.ShouldBe(ErrorCodes.GiftVoucherUnavailable);
        result.Error.Meta["giftVoucherId"].ShouldBe(voucher.Id);
    }

    private sealed class Ids(int start = 0) : IIdGenerator
    {
        private int _next = start;

        public Guid New() => Guid.Parse($"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _next):D12}");
    }
}
