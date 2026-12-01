using NodaTime;

namespace Omvila.Modules.Scheduling.Domain.Availability;

/// <summary>
/// Bir günün çalışma aralıkları, müsaitlik motoruyla aynı kurallarla (musaitlik.md § 1–3): şubenin açık saatleri (özel günler
/// dahil); personel verilirse personelin bu şubedeki saatleri ∩ şube saatleri ("Yalnızca bu gün için aç" motordaki gibi) − izinler.
/// Doluluk (<see cref="Occupancy"/>) ve işletme uygulaması "ÇALIŞMA" kartı (sözleşme ManageToday.workingHours) kullanır.
/// </summary>
internal static class WorkingHours
{
    // Kural: musaitlik.md § 1 (şube saatleri, özel gün), § 2 (personel saatleri, ezme), § 3 (izin)
    public static IntervalSet On(AvailabilitySnapshot snapshot, StaffSchedule? staff, LocalDate date)
    {
        ArgumentNullException.ThrowIfNull(snapshot);
        var open = ZoneTime.ToSet(date, snapshot.BranchHours.RangesOn(date), snapshot.Zone);
        if (staff is null)
        {
            return open;
        }

        return ZoneTime.ToSet(date, AvailabilityEngine.StaffHoursOn(snapshot, staff, date), snapshot.Zone)
            .Intersect(open)
            .Subtract(IntervalSet.From(staff.TimeOffs));
    }
}
