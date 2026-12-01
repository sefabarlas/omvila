using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>
/// İşletme e-postası ilk kez girildi (boştan dolu; Ayarlar → İşletme). Hoş geldiniz e-postasının tetikleyicisi (brif C1, T-148).
/// Kurulum adımları olayın yazıldığı andaki durumdur.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BookingUrl">Rezervasyon sayfası bağlantısı.</param>
/// <param name="Steps">Kurulum adımları ve tamamlanma durumu (sözleşme OnboardingChecklist sırası).</param>
public sealed record BrandEmailAdded(Guid BrandId, Uri BookingUrl, IReadOnlyList<OnboardingProgress> Steps) : IIntegrationEvent;
