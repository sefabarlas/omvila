namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Platform paneli marka detayı (Tenancy alanları).</summary>
/// <param name="Brand">Marka satırı.</param>
/// <param name="Branches">Etkin şubeler (açılış sırasıyla).</param>
/// <param name="BookingUrl">Rezervasyon bağlantısı.</param>
/// <param name="HasEmail">İşletme e-postası kayıtlı mı (askı e-postaları oraya gider).</param>
/// <param name="Suspension">Süren askı; marka askıda değilse null.</param>
public sealed record PlatformBrandProfile(
    PlatformBrandRow Brand, IReadOnlyList<BranchSummary> Branches, Uri BookingUrl, bool HasEmail, BrandSuspensionInfo? Suspension);
