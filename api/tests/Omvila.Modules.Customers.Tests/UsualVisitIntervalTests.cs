using NodaTime;
using Omvila.Modules.Customers.Domain;

namespace Omvila.Modules.Customers.Tests;

// Kural: dilim-07-tekrar-randevu.md § Olağan aralık ve kabul kriterleri 1, 2, 8 (en az RebookMinVisits ziyaret; son
// RebookIntervalSampleSize ziyaretin aralıklarının ortancası, yukarı yuvarlanır; aynı gün tek ziyaret; KVKK silmesinde boşalır).
public sealed class UsualVisitIntervalTests
{
    private static readonly Instant Now = Instant.FromUtc(2026, 12, 8, 9, 0);

    [Fact]
    public void EqualGaps_GiveThatGap()
    {
        var days = Days("2026-09-01", "2026-09-29", "2026-10-27", "2026-11-24", "2026-12-22");

        UsualVisitInterval.Compute(days).ShouldBe(28);
    }

    [Fact]
    public void EvenNumberOfGaps_MedianIsMeanOfMiddleTwo_RoundedUp()
    {
        // Aralıklar 21, 35, 28, 70 → sıralı 21, 28, 35, 70 → (28 + 35) / 2 = 31,5 → 32.
        var days = Days("2026-07-01", "2026-07-22", "2026-08-26", "2026-09-23", "2026-12-02");

        UsualVisitInterval.Compute(days).ShouldBe(32);
    }

    [Fact]
    public void OddNumberOfGaps_MedianIsTheMiddleGap()
    {
        // Aralıklar 10, 40, 20 → ortanca 20.
        UsualVisitInterval.Compute(Days("2026-09-01", "2026-09-11", "2026-10-21", "2026-11-10")).ShouldBe(20);
    }

    [Theory]
    [InlineData(0)]
    [InlineData(1)]
    [InlineData(2)]
    public void FewerThanMinVisits_IsNull(int visits)
    {
        var days = Enumerable.Range(0, visits).Select(i => new LocalDate(2026, 9, 1).PlusDays(30 * i)).ToList();

        UsualVisitInterval.Compute(days).ShouldBeNull();
    }

    [Fact]
    public void SameDayTwice_IsOneVisit()
    {
        UsualVisitInterval.Compute(Days("2026-10-01", "2026-10-01", "2026-10-29")).ShouldBeNull("iki farklı gün, iki ziyaret");
        UsualVisitInterval.Compute(Days("2026-10-01", "2026-10-01", "2026-10-29", "2026-11-26")).ShouldBe(28);
    }

    [Fact]
    public void OnlyTheNewestSampleIsUsed_InAnyInputOrder()
    {
        // En eski ziyaret (200 gün önce) örneğe girmez: son beş ziyaretin aralıkları 14, 14, 14, 14.
        var days = Days("2026-12-01", "2026-11-17", "2026-11-03", "2026-10-20", "2026-10-06", "2026-03-20");

        UsualVisitInterval.Compute(days).ShouldBe(14);
    }

    [Fact]
    public void Card_StoresInterval_AndErasureClearsRebookFields()
    {
        var card = BrandCustomer.Create(TestIds.Next(), TestIds.Next(), TestIds.Next(), "Burcu Aydın", null, null, BrandCustomerSource.Panel, true, Now);
        var user = TestIds.Next();

        card.RecomputeUsualVisitInterval(Days("2026-09-01", "2026-09-29", "2026-10-27"));
        card.MarkRebookCalled(user, Now);

        card.UsualVisitIntervalDays.ShouldBe(28);
        card.RebookCalledUtc.ShouldBe(Now);
        card.RebookCalledByUserId.ShouldBe(user);

        card.Anonymize(TestIds.Next(), Now).IsSuccess.ShouldBeTrue();

        card.UsualVisitIntervalDays.ShouldBeNull();
        card.RebookCalledUtc.ShouldBeNull();
        card.RebookCalledByUserId.ShouldBeNull();
    }

    [Fact]
    public void Recompute_WithTooFewVisits_ClearsAnEarlierInterval()
    {
        var card = BrandCustomer.Create(TestIds.Next(), TestIds.Next(), TestIds.Next(), "Burcu Aydın", null, null, BrandCustomerSource.Panel, true, Now);
        card.RecomputeUsualVisitInterval(Days("2026-09-01", "2026-09-29", "2026-10-27"));

        card.RecomputeUsualVisitInterval(Days("2026-09-01"));

        card.UsualVisitIntervalDays.ShouldBeNull();
    }

    private static List<LocalDate> Days(params string[] values) =>
        [.. values.Select(v => NodaTime.Text.LocalDatePattern.Iso.Parse(v).Value)];
}
