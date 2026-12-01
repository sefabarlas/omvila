using NodaTime;
using Omvila.Modules.Scheduling.Domain.Availability;

namespace Omvila.Modules.Scheduling.Tests.Availability;

// Kural: sözleşme ManageToday.workingHours ("ÇALIŞMA 10–20 · bugün açık"); musaitlik.md § 1–3. Şube Pzt–Cmt 10:00–20:00.
public sealed class WorkingHoursTests
{
    [Fact]
    public void On_WithoutStaff_IsBranchOpenHours()
    {
        var scenario = new Scenario();
        var snapshot = scenario.Build();

        WorkingHours.On(snapshot, null, Scenario.Tuesday).Intervals
            .ShouldBe([new Interval(scenario.At(10, 0), scenario.At(20, 0))]);
    }

    [Fact]
    public void On_Staff_IsStaffHoursWithinBranchHours_MinusTimeOff()
    {
        var scenario = new Scenario().Staff(Scenario.Defne, hours: Scenario.Week(new LocalTime(9, 0), new LocalTime(18, 0)));
        scenario.TimeOff(Scenario.Defne, scenario.At(13, 0), scenario.At(14, 0));
        var snapshot = scenario.Build();

        WorkingHours.On(snapshot, snapshot.Staff[Scenario.Defne], Scenario.Tuesday).Intervals.ShouldBe(
            [new Interval(scenario.At(10, 0), scenario.At(13, 0)), new Interval(scenario.At(14, 0), scenario.At(18, 0))],
            "şube 10:00'da açılır; izin düşülür");
    }

    [Fact]
    public void On_BranchClosedOverride_IsEmpty()
    {
        var snapshot = new Scenario().Staff(Scenario.Defne).BranchOverride(Scenario.Tuesday, []).Build();

        WorkingHours.On(snapshot, null, Scenario.Tuesday).IsEmpty.ShouldBeTrue();
        WorkingHours.On(snapshot, snapshot.Staff[Scenario.Defne], Scenario.Tuesday).IsEmpty.ShouldBeTrue();
    }
}
