using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>İptal edilen aboneliğin markası ArchiveNoticeDays sonra arşive alınacak (bir kez; e-posta brif C5, T-143).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="ArchivesOn">Arşiv günü.</param>
public sealed record SubscriptionArchiveSoon(Guid BrandId, LocalDate ArchivesOn) : IIntegrationEvent;
