using NodaTime;

namespace Omvila.Modules.Tenancy.Features.PublicBrand;

/// <summary>
/// Şube kartındaki "Şu an açık · 19:00'a kadar" / "Bugün kapalı · Yarın 10:00'da açılır" (sözleşme PublicBrand.branches:
/// openNow, todayClosesAt, nextOpeningUtc). Gün saatleri: o güne özel gün varsa onun saatleri, yoksa haftalık saatler.
/// Hesap şubenin saat dilimindedir. Açıkken "kadar" saati içinde bulunulan aralığın bitişidir (gece aralığında ertesi günün saati).
/// </summary>
internal static class BranchOpening
{
    /// <summary>Kapalıyken ileriye bakılan gün sayısı (iki hafta; daha uzun kapalı şubede null).</summary>
    private const int LookAheadDays = 14;

    public static (bool OpenNow, LocalTime? TodayClosesAt, Instant? NextOpening) Compute(
        Instant now,
        DateTimeZone zone,
        IReadOnlyList<(IsoDayOfWeek Day, LocalTime Start, LocalTime End)> weekly,
        IReadOnlyDictionary<LocalDate, IReadOnlyList<(LocalTime Start, LocalTime End)>> overrides)
    {
        ArgumentNullException.ThrowIfNull(zone);
        var local = now.InZone(zone);

        // Gece yarısını aşan aralık (End ≤ Start) ertesi gün End'de biter; dünden taşan aralık bugünü açık sayar (T-163).
        var current = Intervals(local.Date.PlusDays(-1), weekly, overrides, zone)
            .Concat(Intervals(local.Date, weekly, overrides, zone))
            .FirstOrDefault(i => i.Start <= now && now < i.End);
        if (current != default)
        {
            return (true, current.End.InZone(zone).TimeOfDay, null);
        }

        var today = Intervals(local.Date, weekly, overrides, zone);
        LocalTime? closesAt = today.Count == 0 ? null : today.Max(i => i.End).InZone(zone).TimeOfDay;
        for (var offset = 0; offset <= LookAheadDays; offset++)
        {
            var next = Intervals(local.Date.PlusDays(offset), weekly, overrides, zone).Where(i => i.Start > now).OrderBy(i => i.Start).FirstOrDefault();
            if (next != default)
            {
                return (false, closesAt, next.Start);
            }
        }

        return (false, closesAt, null);
    }

    private static List<(Instant Start, Instant End)> Intervals(
        LocalDate date,
        IReadOnlyList<(IsoDayOfWeek Day, LocalTime Start, LocalTime End)> weekly,
        IReadOnlyDictionary<LocalDate, IReadOnlyList<(LocalTime Start, LocalTime End)>> overrides,
        DateTimeZone zone) =>
        [.. RangesOn(date, weekly, overrides).Select(r => (
            zone.AtLeniently(date.At(r.Start)).ToInstant(),
            zone.AtLeniently((r.End <= r.Start ? date.PlusDays(1) : date).At(r.End)).ToInstant()))];

    private static List<(LocalTime Start, LocalTime End)> RangesOn(
        LocalDate date,
        IReadOnlyList<(IsoDayOfWeek Day, LocalTime Start, LocalTime End)> weekly,
        IReadOnlyDictionary<LocalDate, IReadOnlyList<(LocalTime Start, LocalTime End)>> overrides) =>
        overrides.TryGetValue(date, out var special)
            ? [.. special]
            : [.. weekly.Where(w => w.Day == date.DayOfWeek).Select(w => (w.Start, w.End))];
}
