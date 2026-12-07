using NodaTime;
using Omvila.Modules.Scheduling.Domain.Availability;
using static Omvila.Modules.Scheduling.Tests.Availability.Scenario;

namespace Omvila.Modules.Scheduling.Tests.Availability;

// Kural: musaitlik.md § Gece yarısını aşan aralık ve M21, docs/acik-sorular.md T-163. Şube ve Defne yalnız cuma 18:00–02:00 açık;
// ızgara 15 dk, saç kesimi 45 dk. Cuma 27 Kasım 2026, cumartesi 28 Kasım.
public sealed class OvernightHoursTests
{
    private static readonly LocalDate Friday = new(2026, 11, 27);
    private static readonly LocalDate Saturday = Friday.PlusDays(1);
    private static readonly LocalDate Sunday = Friday.PlusDays(2);
    private static readonly RequestedItem HaircutDefne = new(Offers.HaircutId, Defne);

    private static Dictionary<IsoDayOfWeek, IReadOnlyList<LocalTimeRange>> FridayNight(int endHour = 2) =>
        new() { [IsoDayOfWeek.Friday] = Range(18, 0, endHour, 0) };

    private static Scenario Night() =>
        new Scenario().BranchDays(FridayNight()).Staff(Defne, hours: FridayNight()).Offer(Offers.Haircut(Defne));

    [Fact]
    public void FridayGrid_OffersStartsUntilMidnight_AndAppointmentMayCrossIt()
    {
        var s = Night();

        var day = AvailabilityEngine.GetSlots(s.Build(), Request(HaircutDefne), Friday);

        day.IsClosed.ShouldBeFalse();
        day.Slots[0].LocalTime.ShouldBe(new LocalTime(18, 0));
        day.Slots[^1].LocalTime.ShouldBe(new LocalTime(23, 45), "23:45 + 45 dk = cumartesi 00:30, aralığın içinde");
        day.UnavailableTimes.ShouldBeEmpty();
    }

    [Fact]
    public void SaturdayGrid_ListsTheSpillFromFriday_AsSaturdaySlots()
    {
        var s = Night();

        var day = AvailabilityEngine.GetSlots(s.Build(), Request(HaircutDefne), Saturday);

        day.IsClosed.ShouldBeFalse("cumadan taşan 00:00–02:00 cumartesiyi açık sayar");
        day.Slots.Select(c => c.LocalTime).ShouldBe([.. Enumerable.Range(0, 6).Select(i => new LocalTime(0, 0).PlusMinutes(i * 15))]);
        day.UnavailableTimes.ShouldBe([new LocalTime(1, 30), new LocalTime(1, 45)], "02:00'yi aşar");
    }

    [Fact]
    public void DayAfterSpill_WithoutOwnHours_IsClosed()
    {
        var days = AvailabilityEngine.GetDays(Night().Build(), Request(HaircutDefne), Friday, Sunday);

        days.Select(d => d.IsClosed).ShouldBe([false, false, true]);
        days[1].FirstSlot!.LocalTime.ShouldBe(new LocalTime(0, 0));
    }

    [Fact]
    public void BusyAfterMidnight_BlocksFridayStartThatCrossesIt()
    {
        var s = Night();
        s.Busy(Defne, s.At(Saturday, 0, 0), s.At(Saturday, 0, 45));
        var snapshot = s.Build();

        AvailabilityEngine.Evaluate(snapshot, Request(HaircutDefne), s.At(Friday, 23, 30)).Violations.ShouldBe(SlotViolation.StaffBusy);
        AvailabilityEngine.IsSlotAvailable(snapshot, Request(HaircutDefne), s.At(Friday, 23, 15)).ShouldBeTrue("23:15–00:00");
        AvailabilityEngine.IsSlotAvailable(snapshot, Request(HaircutDefne), s.At(Saturday, 0, 45)).ShouldBeTrue();
    }

    [Fact]
    public void StartPastTheNextDayEnd_IsOutsideWorkingHours() =>
        AvailabilityEngine.Evaluate(Night().Build(), Panel(HaircutDefne), Night().At(Saturday, 1, 30)).Violations
            .ShouldBe(SlotViolation.OutsideWorkingHours);

    [Fact]
    public void StaffWithDaytimeHours_DoesNotWorkTheNight()
    {
        var s = new Scenario().BranchDays(FridayNight())
            .Staff(Defne, hours: new() { [IsoDayOfWeek.Friday] = Range(10, 0, 20, 0) })
            .Offer(Offers.Haircut(Defne));

        var saturday = AvailabilityEngine.GetSlots(s.Build(), Request(HaircutDefne), Saturday);

        saturday.Slots.ShouldBeEmpty();
        AvailabilityEngine.IsSlotAvailable(s.Build(), Request(HaircutDefne), s.At(Friday, 19, 0)).ShouldBeTrue("18:00–20:00 kesişimi");
    }

    [Fact]
    public void StaffOvernightOverride_AppliesToItsOwnDate()
    {
        var s = new Scenario().BranchDays(FridayNight()).Staff(Defne, hours: new()).Offer(Offers.Haircut(Defne));
        s.StaffOverride(Defne, Friday, Range(22, 0, 1, 0));

        var saturday = AvailabilityEngine.GetSlots(s.Build(), Request(HaircutDefne), Saturday);

        saturday.Slots.Select(c => c.LocalTime).ShouldBe([new LocalTime(0, 0), new LocalTime(0, 15)]);
    }

    [Fact]
    public void WorkingHours_OnSaturday_ReturnsFridayNightWhole_AndOccupancyCountsOnlySaturdayPart()
    {
        var s = Night();
        var snapshot = s.Build();
        var night = new Interval(s.At(Friday, 18, 0), s.At(Saturday, 2, 0));

        WorkingHours.On(snapshot, null, Friday).Intervals.ShouldBe([night]);
        WorkingHours.On(snapshot, snapshot.Staff[Defne], Saturday).Intervals.ShouldBe([night]);
        WorkingHours.On(snapshot, snapshot.Staff[Defne], Sunday).IsEmpty.ShouldBeTrue();

        var (_, saturdayOnly) = Occupancy.Measure(snapshot, snapshot.Staff[Defne], Saturday, Saturday, []);
        var (_, bothDays) = Occupancy.Measure(snapshot, snapshot.Staff[Defne], Friday, Saturday, []);
        saturdayOnly.ShouldBe(2 * 3600);
        bothDays.ShouldBe(8 * 3600);
    }

    [Fact]
    public void EndAtMidnight_EndsAtStartOfNextDay()
    {
        var s = new Scenario().BranchDays(FridayNight(endHour: 0));

        WorkingHours.On(s.Build(), null, Friday).Intervals.ShouldBe([new Interval(s.At(Friday, 18, 0), s.At(Saturday, 0, 0))]);
        AvailabilityEngine.GetDays(s.Staff(Defne, hours: FridayNight(0)).Offer(Offers.Haircut(Defne)).Build(), Request(HaircutDefne), Saturday, Saturday)[0]
            .IsClosed.ShouldBeTrue();
    }

    // Saat dilimi genel kalır: Europe/Berlin'de 25 Ekim 2026 03:00'te saat bir geri alınır; cumartesi 22:00–04:00 yerel aralık 7 saattir.
    [Fact]
    public void OvernightAcrossDstFallBack_UsesZoneRules()
    {
        var saturday = new LocalDate(2026, 10, 24);
        var s = new Scenario().InZone("Europe/Berlin")
            .BranchDays(new() { [IsoDayOfWeek.Saturday] = Range(22, 0, 4, 0) });

        var interval = WorkingHours.On(s.Build(), null, saturday).Intervals.ShouldHaveSingleItem();

        interval.Duration.ShouldBe(Duration.FromHours(7));
        interval.End.ShouldBe(s.At(saturday.PlusDays(1), 4, 0));
    }
}
