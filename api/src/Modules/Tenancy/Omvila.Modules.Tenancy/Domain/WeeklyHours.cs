using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Şubenin (veya personelin) haftalık saatleri: listede olmayan gün kapalıdır, mola iki aralık arasındaki
/// boşluktur (sözleşme WeeklyHours). Günde birden çok aralık olabilir; aralıklar örtüşmez. Gece yarısını aşan aralık
/// ertesi güne taşar; taşan kısım ertesi günün aralıklarıyla örtüşemez (T-163).
/// </summary>
internal sealed class WeeklyHours
{
    private const int MinutesPerDay = 24 * 60;

    private WeeklyHours(IReadOnlyDictionary<IsoDayOfWeek, IReadOnlyList<OpeningInterval>> days) => Days = days;

    public IReadOnlyDictionary<IsoDayOfWeek, IReadOnlyList<OpeningInterval>> Days { get; }

    public static WeeklyHours Closed { get; } = new(new Dictionary<IsoDayOfWeek, IReadOnlyList<OpeningInterval>>());

    public bool HasAnyOpening => Days.Count > 0;

    public static Result<WeeklyHours> Create(IReadOnlyList<(IsoDayOfWeek Day, IReadOnlyList<(LocalTime Start, LocalTime End)> Intervals)> days)
    {
        ArgumentNullException.ThrowIfNull(days);
        var result = new Dictionary<IsoDayOfWeek, IReadOnlyList<OpeningInterval>>();
        for (var i = 0; i < days.Count; i++)
        {
            var (day, raw) = days[i];
            if (day == IsoDayOfWeek.None || !result.TryAdd(day, []))
            {
                return Error.Validation($"days[{i}].dayOfWeek", "invalid_format");
            }

            var intervals = HoursValidation.Intervals(raw, $"days[{i}].intervals");
            if (!intervals.IsSuccess)
            {
                return intervals.Error;
            }

            result[day] = intervals.Value;
        }

        // Kural: T-163 (gece yarısını aşan aralığın ertesi güne taşan kısmı ertesi günün aralıklarıyla örtüşemez)
        for (var i = 0; i < days.Count; i++)
        {
            var day = days[i].Day;
            var previous = day == IsoDayOfWeek.Monday ? IsoDayOfWeek.Sunday : day - 1;
            if (result.TryGetValue(previous, out var before)
                && before.Where(b => b.EndsNextDay).Any(b => result[day].Any(a => a.StartMinute < b.EndMinute - MinutesPerDay)))
            {
                return Error.Validation($"days[{i}].intervals", "overlapping");
            }
        }

        return new WeeklyHours(result);
    }
}
