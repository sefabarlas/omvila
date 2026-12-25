using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Platform ekibi askıdaki markayı yeniden açtı (durum-makinesi.md § 10, T-189; bildirimler.md owner.brand_reopened).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="ReopenedOn">Açıldığı gün (OMVILA takvimi).</param>
/// <param name="TrialDaysLeft">Denemedeki markada kalan gün; değilse null.</param>
/// <param name="OnlineBookingOpen">Online rezervasyon da açıldı mı (kurulumu bitmemiş veya salt okunur markada kapalı kalır).</param>
/// <param name="UnmarkedAppointmentCount">Askıda saati geçip Onaylandı kalan randevu sayısı (K4).</param>
public sealed record BrandReopened(Guid BrandId, LocalDate ReopenedOn, int? TrialDaysLeft, bool OnlineBookingOpen, int UnmarkedAppointmentCount) : IIntegrationEvent;
