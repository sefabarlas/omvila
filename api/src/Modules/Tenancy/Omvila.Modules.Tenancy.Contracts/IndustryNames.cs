namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>
/// Sözleşme IndustryCode değerleri ve sektör adları (salon paneli kayıt ekranıyla aynı adlar): salon kartı ve OMVILA
/// ekibine yeni kayıt e-postası (T-180).
/// </summary>
public static class IndustryNames
{
    private static readonly Dictionary<string, string> Names = new(StringComparer.Ordinal)
    {
        ["hair_salon"] = "Kuaför",
        ["barber"] = "Berber",
        ["beauty"] = "Güzellik salonu",
        ["nail"] = "Tırnak",
        ["spa"] = "Spa ve masaj",
        ["dietitian"] = "Diyetisyen",
        ["tattoo"] = "Dövme ve piercing",
        ["pet_grooming"] = "Pet kuaförü",
        ["personal_training"] = "Kişisel antrenör",
        ["tutoring"] = "Özel ders",
        ["photography"] = "Fotoğraf stüdyosu",
        ["consulting"] = "Danışmanlık ve koçluk",
    };

    /// <summary>Geçerli kodlar: adı olanlar ve "other". Sözleşmedeki enum'la aynı küme (IndustryNamesTests).</summary>
    public static IReadOnlySet<string> Codes { get; } = new HashSet<string>([.. Names.Keys, "other"], StringComparer.Ordinal);

    /// <summary>Bilinmeyen kodda null.</summary>
    public static string? For(string? code) => code is null ? null : Names.GetValueOrDefault(code);
}
