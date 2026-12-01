using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Salt okunurda süre doldu, abonelik iptal (durum-makinesi.md § 8 ReadOnly → Cancelled; e-posta brif C4, T-143).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="ArchivesOn">Markanın arşive alınacağı gün (CancelledArchiveDays).</param>
public sealed record SubscriptionCancelled(Guid BrandId, LocalDate ArchivesOn) : IIntegrationEvent;
