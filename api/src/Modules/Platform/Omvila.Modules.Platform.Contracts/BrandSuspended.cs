using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>Platform ekibi markayı askıya aldı (durum-makinesi.md § 10, T-189; bildirimler.md owner.brand_suspended). İç neden taşınmaz.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="SuspendedOn">Askıya alındığı gün (OMVILA takvimi).</param>
/// <param name="MessageToBrand">Salona yazılan not.</param>
/// <param name="SubscriptionPaused">Abonelik süresi durdu mu (iptal edilmiş abonelikte false).</param>
public sealed record BrandSuspended(Guid BrandId, LocalDate SuspendedOn, string MessageToBrand, bool SubscriptionPaused) : IIntegrationEvent;
