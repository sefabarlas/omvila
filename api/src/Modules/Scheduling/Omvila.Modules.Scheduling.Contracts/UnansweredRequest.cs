using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Yanıtlanmadığı için iptal olan talep (brif C10).</summary>
/// <param name="BrandCustomerId">Müşteri kartı.</param>
/// <param name="StartUtc">İstenen saat.</param>
/// <param name="ServiceNames">Hizmet adları, sırayla.</param>
public sealed record UnansweredRequest(Guid BrandCustomerId, Instant StartUtc, IReadOnlyList<string> ServiceNames);
