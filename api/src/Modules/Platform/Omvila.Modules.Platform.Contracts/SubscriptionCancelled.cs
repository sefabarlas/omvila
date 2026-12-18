using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Abonelik iptal: salt okunurda süre doldu (durum-makinesi.md § 8 ReadOnly → Cancelled; e-posta brif C4, T-143) veya kapatma talebi onaylandı.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="ArchivesOn">Markanın arşive alınacağı gün (CancelledArchiveDays).</param>
/// <param name="OnRequest">İşletmeyi kapatma talebi onaylandı (R1, T-179); değilse ödeme gelmedi.</param>
public sealed record SubscriptionCancelled(Guid BrandId, LocalDate ArchivesOn, bool OnRequest = false) : IIntegrationEvent;
