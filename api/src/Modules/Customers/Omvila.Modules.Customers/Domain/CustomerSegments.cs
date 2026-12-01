using NodaTime;

namespace Omvila.Modules.Customers.Domain;

/// <summary>
/// Hesaplanan müşteri durumları ve sistem etiketleri (sozluk.md § Müşteri listesi filtreleri; alan-modeli.md § Tag:
/// sistem etiketleri saklanmaz, hesaplanır). Tanımlar sözlükteki kural tablosundandır; marka ayarı değildir.
/// </summary>
internal static class CustomerSegments
{
    /// <summary>"Yeni": ilk ziyaret son 30 günde veya hiç tamamlanan randevusu yok.</summary>
    public const int NewCustomerDays = Contracts.CustomerDisplayInfo.NewCustomerDays;

    /// <summary>"Düzenli": son 180 günde en az 3 tamamlanan randevu.</summary>
    public const int RegularWindowDays = 180;

    public const int RegularMinVisits = 3;

    /// <summary>"60+ gündür gelmeyen".</summary>
    public const int LapsedDays = 60;

    public const string RegularTag = "Düzenli";
    public const string NewTag = "Yeni";

    /// <summary>"Paketli": Active ve kalan seansı olan en az bir paket (Sales; T-137).</summary>
    public const string PackageTag = "Paketli";

    public static bool IsNew(CustomerActivity a, LocalDate today) =>
        a.VisitCount == 0 || (a.FirstVisitOn is { } first && first >= today.PlusDays(-NewCustomerDays));

    /// <summary>
    /// Yaklaşık hesap (T-46): ziyaret tarihleri Scheduling'de olduğundan "son 180 günde ≥ 3" yerine toplam ziyaret ≥ 3
    /// ve son ziyaret son 180 gün içinde kullanılır. Scheduling gelince randevu geçmişinden kesin hesaplanmalı.
    /// </summary>
    public static bool IsRegular(CustomerActivity a, LocalDate today) =>
        a.VisitCount >= RegularMinVisits && a.LastVisitOn is { } last && last >= today.PlusDays(-RegularWindowDays);

    /// <summary>"Riskli müşteri" türetilmiş durumdur: NoShowCount ≥ BrandSettings.RiskyCustomerNoShowThreshold.</summary>
    public static bool IsNoShowRisk(CustomerActivity a, int riskyThreshold) => a.NoShowCount >= riskyThreshold;

    /// <summary>
    /// Son ziyaret 60 günden eski. "Yaklaşan randevu yok" koşulu Scheduling gelince eklenecek (T-46).
    /// </summary>
    public static bool IsLapsed(CustomerActivity a, LocalDate today) =>
        a.LastVisitOn is { } last && last < today.PlusDays(-LapsedDays);

    /// <summary>
    /// Listedeki etiketler, bu sırayla (Musteriler: "Düzenli", "Yeni", "Paketli", "2 kez gelmedi"). Paket bilgisi Sales'tendir;
    /// çağıran verir.
    /// </summary>
    public static IReadOnlyList<string> Tags(CustomerActivity a, LocalDate today, int riskyThreshold, bool hasActivePackage = false)
    {
        var tags = new List<string>(4);
        if (IsRegular(a, today))
        {
            tags.Add(RegularTag);
        }

        if (IsNew(a, today))
        {
            tags.Add(NewTag);
        }

        if (hasActivePackage)
        {
            tags.Add(PackageTag);
        }

        if (IsNoShowRisk(a, riskyThreshold))
        {
            tags.Add($"{a.NoShowCount} kez gelmedi");
        }

        return tags;
    }

    /// <summary>Hesaplanmış etiketlere "Paketli"yi <see cref="Tags"/> ile aynı yere (Düzenli/Yeni'den sonra) bir kez ekler.</summary>
    public static IReadOnlyList<string> WithPackageTag(IReadOnlyList<string> tags)
    {
        ArgumentNullException.ThrowIfNull(tags);
        if (tags.Contains(PackageTag, StringComparer.Ordinal))
        {
            return tags;
        }

        var at = 0;
        while (at < tags.Count && (string.Equals(tags[at], RegularTag, StringComparison.Ordinal) || string.Equals(tags[at], NewTag, StringComparison.Ordinal)))
        {
            at++;
        }

        return [.. tags.Take(at), PackageTag, .. tags.Skip(at)];
    }
}
