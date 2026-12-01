using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Integrations.Contracts;

/// <summary>
/// Personelin Google Takvim bağlantısı koptu (durum-makinesi.md § CalendarLink Active → TokenExpired; e-posta brif C11, T-148).
/// Hesabın yalnız maskeli adresi taşınır.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="StaffId">Personel.</param>
/// <param name="UserId">Bağlantıyı kuran kullanıcı (personelin hesabı).</param>
/// <param name="AccountEmailMasked">Google hesabının maskeli adresi (yoksa boş).</param>
/// <param name="DisconnectedUtc">Koptuğu an.</param>
public sealed record CalendarLinkDisconnected(Guid BrandId, Guid StaffId, Guid UserId, string? AccountEmailMasked, Instant DisconnectedUtc)
    : IIntegrationEvent;
