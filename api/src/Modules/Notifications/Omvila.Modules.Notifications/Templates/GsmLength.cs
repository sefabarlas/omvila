namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// SMS uzunluğu, GSM 03.38 + Türkçe tekli kaydırma tablosu (3GPP TS 23.038): temel tablodaki karakter 1,
/// kaydırma tablosundaki (ğ ı ş ç İ Ğ Ş € ^ { } [ ] ~ \ |) 2 birim. Ulusal dil başlığıyla tek mesaj 155 birimdir; BTK
/// kuralı gereği sağlayıcı her mesajın sonuna kendi "Bxxx" kodunu (ör. B038, B186) ekler ve bu yaklaşık 5 birim tutar. Şablonun
/// kullanabileceği tek parça sınırı bu yüzden 150 (bildirimler.md: ≤ 150 = 1 kontör; ürün sahibi kararı 8.12.2026, T-03).
/// Tabloda olmayan karakter (emoji vb.) UCS-2'ye düşürür; şablonlarda yasak.
/// </summary>
internal static class GsmLength
{
    /// <summary>Ulusal dil başlığıyla tek GSM-7 mesajının birim kapasitesi.</summary>
    public const int SingleSmsCapacity = 155;

    /// <summary>Sağlayıcının her mesaja eklediği BTK "Bxxx" kodu için ayrılan birim.</summary>
    public const int ProviderSuffixUnits = 5;

    /// <summary>Şablon metninin 1 kontörde kalabileceği en çok birim.</summary>
    public const int SingleSmsLimit = SingleSmsCapacity - ProviderSuffixUnits;

    private const string Basic =
        "@£$¥èéùìòÇ\nØø\rÅåΔ_ΦΓΛΩΠΨΣΘΞÆæßÉ !\"#¤%&'()*+,-./0123456789:;<=>?¡ABCDEFGHIJKLMNOPQRSTUVWXYZÄÖÑÜ§¿abcdefghijklmnopqrstuvwxyzäöñüà";

    private const string TurkishShift = "ğışçİĞŞ€^{}[]~\\|\f";

    /// <summary>Birim sayısı; tabloda olmayan karakter varsa null.</summary>
    public static int? Units(string text)
    {
        ArgumentNullException.ThrowIfNull(text);
        var units = 0;
        foreach (var c in text)
        {
            if (CharUnits(c) is not { } charUnits)
            {
                return null;
            }

            units += charUnits;
        }

        return units;
    }

    /// <summary>Tek karakterin birimi: temel tablo 1, kaydırma tablosu 2 (kaçış + kod); tabloda yoksa null.</summary>
    public static int? CharUnits(char c)
    {
        if (Basic.Contains(c, StringComparison.Ordinal))
        {
            return 1;
        }

        return TurkishShift.Contains(c, StringComparison.Ordinal) ? 2 : null;
    }
}
