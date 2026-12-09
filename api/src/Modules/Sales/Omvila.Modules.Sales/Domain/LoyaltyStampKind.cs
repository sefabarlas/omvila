namespace Omvila.Modules.Sales.Domain;

/// <summary>Damga defteri satırının türü (alan-modeli.md § LoyaltyStampEntry).</summary>
internal enum LoyaltyStampKind
{
    /// <summary>Tamamlanan randevunun damgası (+1).</summary>
    Earned,

    /// <summary>"Damgayı düzelt" (±n, neden zorunlu).</summary>
    Adjusted,

    /// <summary>Hedefe ulaşınca hakka dönüşen damgalar (−hedef).</summary>
    Converted,
}
