namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Kurulum adımı ve tamamlanma durumu.</summary>
/// <param name="Step">Adım.</param>
/// <param name="Done">Tamamlandı mı.</param>
public sealed record OnboardingProgress(OnboardingStep Step, bool Done);
