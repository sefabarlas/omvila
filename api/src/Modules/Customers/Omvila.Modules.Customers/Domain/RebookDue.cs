using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Domain;

/// <summary>
/// Tekrar zamanı kuralı (dilim-07-tekrar-randevu.md § Tekrar zamanı; sureler-ve-ayarlar.md § Tekrar randevu). Yaklaşan randevu,
/// engel ve anonimlik çağıranın süzgecidir; burada yalnız gün ve "Arandı" kuralları vardır.
/// </summary>
internal static class RebookDue
{
    /// <summary>Son ziyaretten geçen gün olağan aralığın <see cref="PlatformDefaults.RebookOverdueFactor"/> katını aşıyor mu (eşit değil).</summary>
    // Kural: dilim-07-tekrar-randevu.md kabul kriteri 3 (43 gün listede, 42 gün değil; aralık 28)
    public static bool IsOverdue(int usualIntervalDays, LocalDate lastVisitOn, LocalDate today) =>
        Period.DaysBetween(lastVisitOn, today) > usualIntervalDays * PlatformDefaults.RebookOverdueFactor;

    /// <summary>"Arandı" işareti son <see cref="PlatformDefaults.RebookCalledSnoozeDays"/> gün içinde mi; tam süre dolunca yeniden görünür.</summary>
    // Kural: dilim-07-tekrar-randevu.md kabul kriteri 5
    public static bool IsSnoozed(Instant? calledUtc, Instant now) =>
        calledUtc is { } called && now - called < Duration.FromDays(PlatformDefaults.RebookCalledSnoozeDays);

    /// <summary>Gecikme = geçen gün − olağan aralık.</summary>
    public static int OverdueDays(int usualIntervalDays, LocalDate lastVisitOn, LocalDate today) =>
        Period.DaysBetween(lastVisitOn, today) - usualIntervalDays;
}
