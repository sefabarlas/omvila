using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>
/// Kurulumda takılan işletmeler (T-180): kaydının üzerinden tam StalledOnboardingDays gün geçmiş, arşivlenmemiş ve hizmet veya
/// çalışma saati eksik markalar. Liste boşsa yazılmaz. Sahibin adı ve telefonu taşınmaz; işleyici okur.
/// </summary>
/// <param name="Day">Listenin günü (Europe/Istanbul); e-posta gün başına bir kez.</param>
/// <param name="Brands">Markalar (kayıt anına göre sıralı).</param>
public sealed record StalledOnboardingDigestDue(LocalDate Day, IReadOnlyList<StalledBrand> Brands) : IIntegrationEvent;
