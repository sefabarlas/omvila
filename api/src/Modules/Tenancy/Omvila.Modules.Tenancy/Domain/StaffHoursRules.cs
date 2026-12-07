using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Personel saatleri (alan-modeli.md § StaffWorkingHours): bir personelin farklı şubelerdeki aralıkları aynı anda
/// örtüşemez (gece yarısını aşan aralığın ertesi güne taşan kısmı dahil; T-163). Şubeler arası geçiş süresi burada değil, müsaitlikte uygulanır (musaitlik.md § 5).
/// "İşletme saatleriyle aynı" şube saatlerinin kopyasıdır; bağ tutulmaz (dilim-01).
/// Hata: validation_failed + days[n].intervals = overlaps_other_branch (sözleşme; acik-sorular.md T-16).
/// </summary>
internal static class StaffHoursRules
{
    /// <summary>
    /// Bir şubede kaydedilen saatleri personelin diğer şubelerdeki saatleriyle karşılaştırır. Sözleşme
    /// (manageSetStaffWorkingHours): çakışan gün <c>days[n].intervals = overlaps_other_branch</c>; n istekteki sıradır.
    /// </summary>
    public static Result CheckAgainstOtherBranches(IReadOnlyList<IsoDayOfWeek> requestDays, WeeklyHours edited, IEnumerable<WeeklyHours> otherBranches)
    {
        ArgumentNullException.ThrowIfNull(requestDays);
        ArgumentNullException.ThrowIfNull(edited);
        ArgumentNullException.ThrowIfNull(otherBranches);
        var others = otherBranches.SelectMany(o => o.Days.SelectMany(d => d.Value.SelectMany(i => WeekSegments(d.Key, i)))).ToList();
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        for (var n = 0; n < requestDays.Count; n++)
        {
            var segments = edited.Days[requestDays[n]].SelectMany(i => WeekSegments(requestDays[n], i));
            if (segments.Any(a => others.Exists(b => a.Start < b.End && b.Start < a.End)))
            {
                errors[$"days[{n}].intervals"] = ["overlaps_other_branch"];
            }
        }

        return errors.Count > 0 ? Error.Validation(errors) : Result.Success();
    }

    /// <summary>
    /// Aralığı haftanın dakikalarına çevirir (pazartesi 00:00 = 0). Gece yarısını aşan aralık ertesi güne uzanır; pazar gecesinden
    /// pazartesiye taşan kısım haftanın başına ayrıca eklenir (T-163).
    /// </summary>
    private static IEnumerable<(int Start, int End)> WeekSegments(IsoDayOfWeek day, OpeningInterval interval)
    {
        const int week = 7 * 24 * 60;
        var offset = ((int)day - 1) * 24 * 60;
        var start = offset + interval.StartMinute;
        var end = offset + interval.EndMinute;
        yield return (start, end);
        if (end > week)
        {
            yield return (start - week, end - week);
        }
    }
}
