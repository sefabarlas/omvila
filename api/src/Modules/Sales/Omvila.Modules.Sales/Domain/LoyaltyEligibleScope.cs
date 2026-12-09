namespace Omvila.Modules.Sales.Domain;

/// <summary>"Damga veren hizmetler" (alan-modeli.md § LoyaltyProgram).</summary>
internal enum LoyaltyEligibleScope
{
    /// <summary>Her tamamlanan randevu damga verir.</summary>
    AllServices,

    /// <summary>Yalnız seçili hizmetlerden birini içeren randevu damga verir.</summary>
    SelectedServices,
}
