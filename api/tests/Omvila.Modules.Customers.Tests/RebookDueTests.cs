using NodaTime;
using Omvila.Modules.Customers.Domain;

namespace Omvila.Modules.Customers.Tests;

// Kural: dilim-07-tekrar-randevu.md § Tekrar zamanı, kabul kriterleri 3 ve 5 (geçen gün > aralık × 1,5; "Arandı" 14 gün).
public sealed class RebookDueTests
{
    private static readonly LocalDate Today = new(2027, 1, 7);
    private static readonly Instant Now = Instant.FromUtc(2027, 1, 7, 9, 0);

    [Theory]
    [InlineData(43, true)]
    [InlineData(42, false)]
    [InlineData(10, false)]
    public void Overdue_WhenElapsedExceedsOneAndHalfIntervals(int daysAgo, bool expected) =>
        RebookDue.IsOverdue(28, Today.PlusDays(-daysAgo), Today).ShouldBe(expected);

    [Fact]
    public void OddInterval_ComparesExactly()
    {
        // 15 × 1,5 = 22,5: 22 gün değil, 23 gün gecikmiştir.
        RebookDue.IsOverdue(15, Today.PlusDays(-22), Today).ShouldBeFalse();
        RebookDue.IsOverdue(15, Today.PlusDays(-23), Today).ShouldBeTrue();
    }

    [Fact]
    public void OverdueDays_IsElapsedMinusInterval() => RebookDue.OverdueDays(28, Today.PlusDays(-43), Today).ShouldBe(15);

    [Fact]
    public void Called_IsSnoozedFor14Days()
    {
        RebookDue.IsSnoozed(null, Now).ShouldBeFalse();
        RebookDue.IsSnoozed(Now - Duration.FromDays(14) + Duration.FromMinutes(1), Now).ShouldBeTrue();
        RebookDue.IsSnoozed(Now - Duration.FromDays(14), Now).ShouldBeFalse();
    }
}
