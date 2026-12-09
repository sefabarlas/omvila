using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Domain;

/// <summary>
/// Olağan ziyaret aralığı (dilim-07-tekrar-randevu.md § Olağan aralık; sozluk.md "Tekrar zamanı"): en az
/// <see cref="PlatformDefaults.RebookMinVisits"/> farklı ziyaret gününün en yeni <see cref="PlatformDefaults.RebookIntervalSampleSize"/>
/// tanesi arasındaki gün farklarının ortancası, yukarı yuvarlanır. Çift sayıda aralıkta iki ortanın ortalamasıdır.
/// </summary>
internal static class UsualVisitInterval
{
    /// <summary>Ziyaret günlerinden (sırasız, tekrarlı olabilir) aralığı hesaplar; yeterli ziyaret yoksa null.</summary>
    /// <param name="visitDays">Tamamlanan ziyaretlerin şube yerel günleri.</param>
    // Kural: dilim-07-tekrar-randevu.md kabul kriterleri 1, 2
    public static int? Compute(IEnumerable<LocalDate> visitDays)
    {
        ArgumentNullException.ThrowIfNull(visitDays);
        var sample = visitDays.Distinct().OrderDescending().Take(PlatformDefaults.RebookIntervalSampleSize).ToList();
        if (sample.Count < PlatformDefaults.RebookMinVisits)
        {
            return null;
        }

        var gaps = sample.Zip(sample.Skip(1), (newer, older) => Period.DaysBetween(older, newer)).Order().ToList();
        var middle = gaps.Count / 2;
        var doubledMedian = gaps.Count % 2 == 1 ? 2 * gaps[middle] : gaps[middle - 1] + gaps[middle];
        return (doubledMedian + 1) / 2;
    }
}
