namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>
/// Sözleşme IndustryCode → sektör adı (salon paneli kayıt ekranıyla aynı adlar): salon kartı ve OMVILA ekibine yeni kayıt
/// e-postası (T-180).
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
    };

    /// <summary>Bilinmeyen kodda null.</summary>
    public static string? For(string? code) => code is null ? null : Names.GetValueOrDefault(code);
}
