using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Contracts;

/// <summary>İşletme sahibi kapatma talebi gönderdi (R1, T-179; bildirimler.md owner.brand_closure_requested).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="NotifyEmail">Talep anındaki işletme e-postası; yoksa e-posta gitmez.</param>
/// <param name="RequestedUtc">Talep anı.</param>
/// <param name="ArchiveAfterDays">Kapatılınca verilerin salt okunur kaldığı gün (CancelledArchiveDays).</param>
public sealed record BrandClosureRequested(Guid BrandId, string? NotifyEmail, Instant RequestedUtc, int ArchiveAfterDays) : IIntegrationEvent;
