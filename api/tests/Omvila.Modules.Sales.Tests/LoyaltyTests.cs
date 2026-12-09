using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Tests;

// Kural: alan-modeli.md § LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward; dilim-08 kabul kriterleri 2, 3, 5, 6, 7, 8, 10;
// sureler-ve-ayarlar.md § Sadakat kartı (hedef 2–50, geçerlilik 90/180/365 gün).
public sealed class LoyaltyTests
{
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-0000000000b1");
    private static readonly Guid Customer = Guid.Parse("0193a8f0-0000-7000-8000-0000000000c2");
    private static readonly Guid User = Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1");
    private static readonly Guid Appointment = Guid.Parse("0193a8f0-0000-7000-8000-0000000000d1");
    private static readonly Guid Item = Guid.Parse("0193a8f0-0000-7000-8000-0000000000d2");
    private static readonly Guid Fon = Guid.Parse("0193a8f0-0000-7000-8000-0000000000f1");
    private static readonly Guid Boya = Guid.Parse("0193a8f0-0000-7000-8000-0000000000f2");
    private static readonly Guid Kesim = Guid.Parse("0193a8f0-0000-7000-8000-0000000000f3");
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 8, 9, 15);
    private static readonly LocalDate Today = new(2026, 12, 8);

    [Fact]
    public void Create_CopiesDraft_AndClearsSelectionForAllServices()
    {
        var program = LoyaltyProgram.Create(new Ids(), Brand, Draft(eligible: [Boya]), User, Now);

        program.BrandId.ShouldBe(Brand);
        program.IsEnabled.ShouldBeTrue();
        program.StampTarget.ShouldBe(10);
        program.RewardServiceId.ShouldBe(Fon);
        program.EligibleScope.ShouldBe(LoyaltyEligibleScope.AllServices);
        program.EligibleServiceIds.ShouldBeEmpty();
        program.RewardValidityDays.ShouldBeNull();
        program.UpdatedByUserId.ShouldBe(User);
        program.CreatedUtc.ShouldBe(Now);
    }

    [Theory]
    [InlineData(1)]
    [InlineData(51)]
    public void Create_TargetOutOfRange_Throws(int target) =>
        Should.Throw<DomainException>(() => LoyaltyProgram.Create(new Ids(), Brand, Draft(target: target), User, Now));

    [Fact]
    public void Create_InvalidCombinations_Throw()
    {
        Should.Throw<DomainException>(() => LoyaltyProgram.Create(new Ids(), Brand, Draft(withoutReward: true), User, Now));
        Should.Throw<DomainException>(() => LoyaltyProgram.Create(new Ids(), Brand, Draft(scope: LoyaltyEligibleScope.SelectedServices), User, Now));
        Should.Throw<DomainException>(() => LoyaltyProgram.Create(new Ids(), Brand, Draft(validity: 30), User, Now));
        LoyaltyProgram.Create(new Ids(), Brand, Draft(enabled: false, withoutReward: true), User, Now).IsEnabled.ShouldBeFalse();
    }

    [Fact]
    public void GivesStamp_AllServices_AnyNonRewardItem()
    {
        var program = LoyaltyProgram.Create(new Ids(), Brand, Draft(), User, Now);

        program.GivesStamp([Kesim]).ShouldBeTrue();
        // Kriter 7: yalnız hediye kalemiyle tamamlanan randevu damga vermez.
        program.GivesStamp([]).ShouldBeFalse();
    }

    [Fact]
    public void GivesStamp_SelectedServices_RequiresSelectedService()
    {
        var program = LoyaltyProgram.Create(new Ids(), Brand, Draft(scope: LoyaltyEligibleScope.SelectedServices, eligible: [Boya, Boya]), User, Now);

        program.EligibleServiceIds.ShouldBe([Boya]);
        program.GivesStamp([Kesim]).ShouldBeFalse();
        program.GivesStamp([Boya, Fon]).ShouldBeTrue();
    }

    [Fact]
    public void GivesStamp_Disabled_IsFalse_AndUpdateKeepsIdentity()
    {
        var program = LoyaltyProgram.Create(new Ids(), Brand, Draft(), User, Now);
        var id = program.Id;

        program.Update(Draft(enabled: false), User, Now.Plus(Duration.FromDays(1)));

        program.Id.ShouldBe(id);
        program.GivesStamp([Kesim]).ShouldBeFalse();
        program.UpdatedUtc.ShouldBe(Now.Plus(Duration.FromDays(1)));
    }

    [Fact]
    public void RewardExpiresOn_FollowsValidity()
    {
        LoyaltyProgram.Create(new Ids(), Brand, Draft(), User, Now).RewardExpiresOn(Today).ShouldBeNull();
        LoyaltyProgram.Create(new Ids(), Brand, Draft(validity: 90), User, Now).RewardExpiresOn(Today).ShouldBe(new LocalDate(2027, 3, 8));
    }

    [Fact]
    public void StampEntries_CarryKindAndDelta()
    {
        var ids = new Ids();

        var earned = LoyaltyStampEntry.Earn(ids, Brand, Customer, Appointment, Now);
        var adjusted = LoyaltyStampEntry.Adjust(ids, Brand, Customer, -2, "  Yanlış düştü ", User, Now);
        var converted = LoyaltyStampEntry.Convert(ids, Brand, Customer, 10, Now);

        (earned.Kind, earned.Delta, earned.AppointmentId).ShouldBe((LoyaltyStampKind.Earned, 1, (Guid?)Appointment));
        (adjusted.Kind, adjusted.Delta, adjusted.Reason, adjusted.ByUserId).ShouldBe((LoyaltyStampKind.Adjusted, -2, "Yanlış düştü", (Guid?)User));
        (converted.Kind, converted.Delta).ShouldBe((LoyaltyStampKind.Converted, -10));
    }

    [Fact]
    public void Adjust_RequiresReasonAndNonZeroDelta()
    {
        Should.Throw<DomainException>(() => LoyaltyStampEntry.Adjust(new Ids(), Brand, Customer, 2, " ", User, Now));
        Should.Throw<DomainException>(() => LoyaltyStampEntry.Adjust(new Ids(), Brand, Customer, 0, "Kâğıt kart", User, Now));
        Should.Throw<DomainException>(() => LoyaltyStampEntry.Adjust(new Ids(), Brand, Customer, 2, new string('a', 201), User, Now));
    }

    [Fact]
    public void Redeem_MatchingService_MarksRedeemed()
    {
        var reward = LoyaltyReward.Earn(new Ids(), Brand, Customer, Fon, null, Now);

        reward.Redeem(Item, Fon, Today, User, Now).IsSuccess.ShouldBeTrue();

        reward.Status.ShouldBe(LoyaltyRewardStatus.Redeemed);
        reward.RedeemedAppointmentItemId.ShouldBe(Item);
        reward.RedeemedByUserId.ShouldBe(User);
        // İkinci kullanım reddedilir.
        reward.Redeem(Item, Fon, Today, User, Now).Error!.Code.ShouldBe(ErrorCodes.LoyaltyRewardUnavailable);
    }

    [Fact]
    public void Redeem_OtherServiceOrExpired_IsUnavailable()
    {
        var reward = LoyaltyReward.Earn(new Ids(), Brand, Customer, Fon, Today.PlusDays(90), Now);

        var other = reward.Redeem(Item, Boya, Today, User, Now);
        other.Error!.Code.ShouldBe(ErrorCodes.LoyaltyRewardUnavailable);
        other.Error.Meta!["loyaltyRewardId"].ShouldBe(reward.Id);
        reward.IsUsableOn(Today.PlusDays(90)).ShouldBeTrue();
        reward.Redeem(Item, Fon, Today.PlusDays(91), User, Now).IsSuccess.ShouldBeFalse();
        reward.Status.ShouldBe(LoyaltyRewardStatus.Available);
    }

    [Fact]
    public void ExpireIfPast_OnlyAfterLastDay_Idempotent()
    {
        var reward = LoyaltyReward.Earn(new Ids(), Brand, Customer, Fon, Today, Now);
        var forever = LoyaltyReward.Earn(new Ids(), Brand, Customer, Fon, null, Now);

        reward.ExpireIfPast(Today).ShouldBeFalse();
        reward.ExpireIfPast(Today.PlusDays(1)).ShouldBeTrue();
        reward.Status.ShouldBe(LoyaltyRewardStatus.Expired);
        reward.ExpireIfPast(Today.PlusDays(2)).ShouldBeFalse();
        forever.ExpireIfPast(Today.PlusDays(5000)).ShouldBeFalse();
    }

    private static LoyaltyProgramDraft Draft(
        bool enabled = true, int target = 10, bool withoutReward = false, LoyaltyEligibleScope scope = LoyaltyEligibleScope.AllServices,
        Guid[]? eligible = null, int? validity = null) =>
        new(enabled, target, withoutReward ? null : Fon, scope, eligible ?? [], validity);

    private sealed class Ids : IIdGenerator
    {
        private int _next;

        public Guid New() => Guid.Parse($"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _next):D12}");
    }
}
