using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Salt okunura ReadOnlyNoticeDays kaldı (bir kez; e-posta brif C3, T-143).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="ReadOnlyOn">Salt okunura geçeceği gün.</param>
/// <param name="TransferCode">Abonelik havalesinin açıklama kodu.</param>
public sealed record SubscriptionReadOnlySoon(Guid BrandId, LocalDate ReadOnlyOn, string TransferCode) : IIntegrationEvent;
