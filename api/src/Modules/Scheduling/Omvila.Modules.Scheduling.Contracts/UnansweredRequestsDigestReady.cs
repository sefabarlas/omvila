using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>
/// Dün onay süresi dolduğu için iptal olan talepler (brif C10, T-147): markanın saat diliminde her sabah 09:00. Müşteri adı taşınmaz
/// (kart kimliği); hizmet adları gösterim içindir.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="Day">İptallerin olduğu yerel gün (dün).</param>
/// <param name="TimeZoneId">Markanın saat dilimi.</param>
/// <param name="Requests">Talepler, istenen saate göre artan.</param>
public sealed record UnansweredRequestsDigestReady(Guid BrandId, LocalDate Day, string TimeZoneId, IReadOnlyList<UnansweredRequest> Requests)
    : IIntegrationEvent;
