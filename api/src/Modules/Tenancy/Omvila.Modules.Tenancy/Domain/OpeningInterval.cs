using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Yerel saat aralığı (şubenin saat diliminde). Bitiş başlangıçtan önceyse (veya 00:00 ise) aralık gece yarısını aşar ve
/// ertesi gün biter (18:00–02:00; yol-haritasi.md B7). Ertesi gün bitişi en geç <see cref="PlatformDefaults.OvernightLatestEnd"/>;
/// başlangıç = bitiş geçersizdir (alan-modeli.md § BranchWorkingHours, acik-sorular.md T-163).
/// </summary>
internal readonly record struct OpeningInterval
{
    private const int MinutesPerDay = 24 * 60;

    private OpeningInterval(LocalTime start, LocalTime end)
    {
        Start = start;
        End = end;
    }

    public LocalTime Start { get; }

    public LocalTime End { get; }

    /// <summary>Aralık gece yarısını aşıyor (bitiş ertesi gün).</summary>
    public bool EndsNextDay => End <= Start;

    /// <summary>Günün başından dakika olarak başlangıç.</summary>
    public int StartMinute => Minutes(Start);

    /// <summary>Günün başından dakika olarak bitiş; ertesi güne taşan aralıkta 1440'tan büyük.</summary>
    public int EndMinute => Minutes(End) + (EndsNextDay ? MinutesPerDay : 0);

    // Kural: T-163 (gece yarısını aşan aralık en geç PlatformDefaults.OvernightLatestEnd'de biter; süre 24 saati aşamaz)
    public static Result<OpeningInterval> Create(LocalTime start, LocalTime end, string field)
    {
        if (start == end)
        {
            return Error.Validation(field, "invalid_range");
        }

        if (end < start && end > PlatformDefaults.OvernightLatestEnd)
        {
            return Error.Validation(field, "invalid_range");
        }

        return new OpeningInterval(start, end);
    }

    /// <summary>Aynı günün iki aralığı örtüşüyor mu (ertesi güne taşan kısım dahil).</summary>
    public bool Overlaps(OpeningInterval other) => StartMinute < other.EndMinute && other.StartMinute < EndMinute;

    private static int Minutes(LocalTime time) => (time.Hour * 60) + time.Minute;
}
