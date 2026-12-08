using NodaTime;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>Tamamlanan randevunun damga girdisi.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BrandCustomerId">Müşteri kartı.</param>
/// <param name="AppointmentId">Randevu (randevu başına en çok bir damga).</param>
/// <param name="NonRewardServiceIds">Hediye uygulanmayan tamamlanan kalemlerin hizmetleri.</param>
/// <param name="Today">Şubenin yerel günü (doğan hakkın geçerliliği).</param>
public sealed record LoyaltyCompletion(Guid BrandId, Guid BrandCustomerId, Guid AppointmentId, IReadOnlyCollection<Guid> NonRewardServiceIds, LocalDate Today);
