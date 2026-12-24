using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Tests;

// Kural: T-188 deneme kampanyası (alan-modeli.md § TrialCampaign): durum türetilir, son gün dahil, başlamış kampanya düzenlenmez,
// koşullar standart denemenin altına inemez.
public sealed class TrialCampaignTests
{
    private static readonly LocalDate Start = new(2026, 12, 26);
    private static readonly LocalDate End = new(2027, 1, 31);
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 24, 9, 0);
    private static readonly TrialCampaignLimits Limits = new(MinDays: 14, MaxDays: 90, MinCredits: 200, MaxCredits: 5000);

    [Theory]
    [InlineData(-1, "Planned")]
    [InlineData(0, "Active")]
    [InlineData(36, "Active")]
    [InlineData(37, "Ended")]
    public void StatusOn_BothEndsInclusive(int dayOffset, string expected) =>
        Campaign().StatusOn(Start.PlusDays(dayOffset)).ToString().ShouldBe(expected);

    [Fact]
    public void End_ActiveOrPlanned_EndsImmediately_AndCannotRepeat()
    {
        var campaign = Campaign();

        campaign.End(Start, Now).IsSuccess.ShouldBeTrue();

        campaign.StatusOn(Start).ShouldBe(TrialCampaignStatus.Ended);
        campaign.End(Start, Now).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
        Campaign().End(Start.PlusDays(-1), Now).IsSuccess.ShouldBeTrue("planlanan da bitirilir");
    }

    [Fact]
    public void Change_OnlyWhilePlanned()
    {
        var terms = Terms() with { TrialDays = 45 };
        var planned = Campaign();

        planned.Change(terms, Start.PlusDays(-1)).IsSuccess.ShouldBeTrue();

        planned.TrialDays.ShouldBe(45);
        Campaign().Change(terms, Start).Error!.Code.ShouldBe(ErrorCodes.InvalidStateTransition);
    }

    [Fact]
    public void Check_ValidInput_TrimsTexts()
    {
        var terms = TrialCampaign.Check(" Açılış ", Start, End, 30, 400, " 31 Ocak’a kadar 30 gün ücretsiz. ", Start, Limits).Value;

        terms.Name.ShouldBe("Açılış");
        terms.SiteText.ShouldBe("31 Ocak’a kadar 30 gün ücretsiz.");
    }

    [Theory]
    [InlineData(13, 400, "trialDays")]
    [InlineData(91, 400, "trialDays")]
    [InlineData(30, 199, "trialCredits")]
    [InlineData(30, 5001, "trialCredits")]
    public void Check_TermsOutsideLimits_OutOfRange(int days, int credits, string field) =>
        Errors(TrialCampaign.Check("Açılış", Start, End, days, credits, "31 Ocak’a kadar 30 gün.", Start, Limits))[field].ShouldBe(["out_of_range"]);

    [Fact]
    public void Check_DatesAndMissingFields()
    {
        Errors(TrialCampaign.Check("Açılış", Start, Start.PlusDays(-1), 30, 400, "31 Ocak’a kadar 30 gün.", Start, Limits))["endsOn"].ShouldBe(["out_of_range"]);
        Errors(TrialCampaign.Check("Açılış", Start, End, 30, 400, "31 Ocak’a kadar 30 gün.", Start.PlusDays(1), Limits))["startsOn"].ShouldBe(["out_of_range"]);
        Errors(TrialCampaign.Check(null, null, null, null, null, " ", Start, Limits)).Keys
            .ShouldBe(["name", "siteText", "startsOn", "endsOn", "trialDays", "trialCredits"], ignoreOrder: true);
    }

    private static IReadOnlyDictionary<string, string[]> Errors(Result<TrialCampaignTerms> result) => result.Error!.FieldErrors!;

    private static TrialCampaignTerms Terms() => new("Açılış", Start, End, 30, 400, "31 Ocak’a kadar 30 gün ücretsiz.");

    private static TrialCampaign Campaign() => TrialCampaign.Create(Guid.Parse("0193a8f0-0000-7000-8000-0000000000c1"), Terms(), Now);
}
