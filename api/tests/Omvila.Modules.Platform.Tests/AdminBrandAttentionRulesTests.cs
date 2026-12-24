using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Features.AdminBrands;

namespace Omvila.Modules.Platform.Tests;

// Kural: dilim-12 § Dikkat işaretleri ve KK7 (her kural eşiğin iki yanında; askıdaki markada işaret yok), sureler-ve-ayarlar.md
// BrandAttention:* ve StalledOnboardingDays, T-185. Eski üç işaret Genel bakış'taki kuralla aynıdır (T-116 (7)).
public sealed class AdminBrandAttentionRulesTests
{
    private const int StalledDays = 3;
    private static readonly LocalDate Today = new(2026, 11, 25);

    private static readonly BrandAttentionOptions Thresholds = new()
    {
        InactiveDays = 7,
        AppointmentDropPercent = 50,
        AppointmentDropMinWeekly = 5,
        FailedMessageMinCount = 5,
        FailedMessagePercent = 10,
    };

    // Hiç işareti olmayan, kurulumu tamam marka.
    private static readonly AdminBrandSignals Healthy = new()
    {
        BrandStatus = "Active",
        SubscriptionStatus = SubscriptionStatus.Active,
        SignedUpOn = new LocalDate(2026, 9, 1),
        CreditBalance = 100,
        HasAppointments = true,
        HasWorkingHours = true,
        HasServices = true,
        LastActiveOn = Today,
    };

    [Fact]
    public void HealthyBrand_HasNoSigns() => Evaluate(Healthy).ShouldBeEmpty();

    [Fact]
    public void PastDue_CarriesDays() =>
        Evaluate(Healthy with { SubscriptionStatus = SubscriptionStatus.PastDue, PastDueDays = 0 }).ShouldBe([new AdminBrandAttention("PastDue", Days: 0)]);

    [Theory]
    [InlineData(4, false)]
    [InlineData(3, true)]
    [InlineData(0, true)]
    public void TrialEnding_WithinThreeDays_SaysWhetherBrandHasAppointments(int left, bool expected)
    {
        var signs = Evaluate(Healthy with { SubscriptionStatus = SubscriptionStatus.Trialing, TrialDaysLeft = left, HasAppointments = false });
        signs.ShouldBe(expected ? [new AdminBrandAttention("TrialEnding", Days: left, HasAppointments: false)] : []);
    }

    [Theory]
    [InlineData(1, "Active", false)]
    [InlineData(0, "Active", true)]
    [InlineData(-2, "Trialing", true)]
    [InlineData(0, "ReadOnly", false)]
    public void CreditsDepleted_OnlyWithLiveSubscription(int balance, string status, bool expected) =>
        Reasons(Healthy with { CreditBalance = balance, SubscriptionStatus = Enum.Parse<SubscriptionStatus>(status) })
            .ShouldBe(expected ? ["CreditsDepleted"] : []);

    [Theory]
    [InlineData(2, false, false, "")]
    [InlineData(3, false, false, "WorkingHours,Services")]
    [InlineData(3, true, false, "Services")]
    [InlineData(4, false, true, "WorkingHours")]
    [InlineData(4, true, true, "")]
    public void StalledOnboarding_AfterThresholdDays_ListsMissingSteps(int days, bool hours, bool services, string missing)
    {
        var signs = Evaluate(Healthy with { BrandStatus = "Onboarding", SignedUpOn = Today.PlusDays(-days), HasWorkingHours = hours, HasServices = services });
        if (missing.Length == 0)
        {
            signs.ShouldBeEmpty();
            return;
        }

        var sign = signs.ShouldHaveSingleItem();
        sign.Reason.ShouldBe("StalledOnboarding");
        sign.Days.ShouldBe(days);
        string.Join(',', sign.MissingSteps!).ShouldBe(missing);
    }

    [Theory]
    [InlineData(6, false, null)]
    [InlineData(7, true, 7)]
    [InlineData(30, true, 30)]
    [InlineData(31, true, null)]
    public void Inactive_AfterThresholdDays_HidesDaysOlderThanThirty(int days, bool expected, int? shown) =>
        Evaluate(Healthy with { LastActiveOn = Today.PlusDays(-days) }).ShouldBe(expected ? [new AdminBrandAttention("Inactive", Days: shown)] : []);

    [Fact]
    public void Inactive_WithoutAnySession_CountsFromSignup()
    {
        Reasons(Healthy with { LastActiveOn = null, SignedUpOn = Today.PlusDays(-6) }).ShouldBeEmpty();
        Evaluate(Healthy with { LastActiveOn = null, SignedUpOn = Today.PlusDays(-7) }).ShouldBe([new AdminBrandAttention("Inactive", Days: 7)]);
        Evaluate(Healthy with { LastActiveOn = null }).ShouldBe([new AdminBrandAttention("Inactive")]);
    }

    [Theory]
    [InlineData(10, 80, false)] // tam yüzde 50
    [InlineData(9, 80, true)]
    [InlineData(2, 20, true)] // ortalama tam 5
    [InlineData(0, 19, false)] // ortalama 4,75
    public void AppointmentDrop_BelowPercentOfFourWeekAverage(int recent, int prior, bool expected) =>
        Evaluate(Healthy with { RecentAppointments = recent, PriorAppointments = prior })
            .ShouldBe(expected ? [new AdminBrandAttention("AppointmentDrop", RecentAppointmentCount: recent, WeeklyAppointmentAverage: prior / 4.0)] : []);

    [Theory]
    [InlineData(4, 4, false)]
    [InlineData(5, 50, true)]
    [InlineData(5, 51, false)]
    public void MessagesFailing_NeedsBothCountAndPercent(int failed, int attempted, bool expected) =>
        Evaluate(Healthy with { FailedMessages = failed, AttemptedMessages = attempted })
            .ShouldBe(expected ? [new AdminBrandAttention("MessagesFailing", FailedMessageCount: failed, AttemptedMessageCount: attempted)] : []);

    [Theory]
    [InlineData("Onboarding", true)]
    [InlineData("Active", true)]
    [InlineData("Suspended", false)]
    [InlineData("Archived", false)]
    public void AllSigns_InUrgencyOrder_AndNoneWhenBrandIsNotLive(string status, bool expected)
    {
        var troubled = new AdminBrandSignals
        {
            BrandStatus = status,
            SubscriptionStatus = SubscriptionStatus.PastDue,
            SignedUpOn = Today.PlusDays(-20),
            PastDueDays = 6,
            TrialDaysLeft = 1,
            PriorAppointments = 80,
            AttemptedMessages = 5,
            FailedMessages = 5,
        };
        Reasons(troubled).ShouldBe(expected
            ? ["PastDue", "TrialEnding", "CreditsDepleted", "StalledOnboarding", "Inactive", "AppointmentDrop", "MessagesFailing"]
            : []);
    }

    private static IReadOnlyList<AdminBrandAttention> Evaluate(AdminBrandSignals brand) =>
        AdminBrandAttentionRules.Evaluate(brand, Today, StalledDays, Thresholds);

    private static List<string> Reasons(AdminBrandSignals brand) => [.. Evaluate(brand).Select(s => s.Reason)];
}
