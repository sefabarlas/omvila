using NodaTime;

namespace Omvila.Modules.Scheduling.Domain.Availability;

/// <summary>
/// Bir günün çalışma aralıkları, müsaitlik motoruyla aynı kurallarla (musaitlik.md § 1–3): şubenin açık saatleri (özel günler
/// dahil); personel verilirse personelin bu şubedeki saatleri ∩ şube saatleri ("Yalnızca bu gün için aç" motordaki gibi) − izinler.
/// Doluluk (<see cref="Occupancy"/>) ve işletme uygulaması "ÇALIŞMA" kartı (sözleşme ManageToday.workingHours) kullanır.
/// Günle kesişen aralıklar kırpılmadan döner: önceki günden taşan gece aralığı da, ertesi güne taşan aralık da bütün olarak (T-163).
/// </summary>
internal static class WorkingHours
{
    // Kural: musaitlik.md § 1 (şube saatleri, özel gün), § 2 (personel saatleri, ezme), § 3 (izin)
    public static IntervalSet On(AvailabilitySnapshot snapshot, StaffSchedule? staff, LocalDate date)
    {
        ArgumentNullException.ThrowIfNull(snapshot);
        var open = ZoneTime.Around(date, snapshot.BranchHours.RangesOn, snapshot.Zone);
        var working = staff is null
            ? open
            : ZoneTime.Around(date, d => AvailabilityEngine.StaffHoursOn(snapshot, staff, d), snapshot.Zone)
                .Intersect(open)
                .Subtract(IntervalSet.From(staff.TimeOffs));
        var day = ZoneTime.Day(date, snapshot.Zone);
        return IntervalSet.From(working.Intervals.Where(i => i.Start < day.End && day.Start < i.End));
    }
}
