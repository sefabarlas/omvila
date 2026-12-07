using NodaTime;

namespace Omvila.Modules.Scheduling.Domain.Availability;

/// <summary>
/// Bir günün yerel saat aralığı <c>[Start, End)</c>. <c>End ≤ Start</c> ise aralık gece yarısını aşar ve ertesi gün <c>End</c>'de
/// biter (alan-modeli.md § BranchWorkingHours, T-163).
/// </summary>
internal readonly record struct LocalTimeRange(LocalTime Start, LocalTime End)
{
    public bool EndsNextDay => End <= Start;
}
