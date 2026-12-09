using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Kartın son tamamlanan randevusu (tekrar zamanı listesi "Son ziyaret" sütunu; dilim 7).</summary>
/// <param name="AppointmentId">Randevu.</param>
/// <param name="BranchId">Şube (şube yöneticisinin kapsamı).</param>
/// <param name="StartUtc">Başlangıç.</param>
/// <param name="ServiceNames">İptal edilmemiş kalemlerin kopyalanan hizmet adları, kalem sırasıyla.</param>
/// <param name="StaffIds">Kalemlerin personeli (tekrarsız, kalem sırasıyla; personelsiz kalem yer almaz).</param>
public sealed record CustomerLastVisit(Guid AppointmentId, Guid BranchId, Instant StartUtc, IReadOnlyList<string> ServiceNames, IReadOnlyList<Guid> StaffIds);
