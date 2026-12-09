using NodaTime;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>"Sadakat hediyesini kullan" isteği.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BrandCustomerId">Randevunun müşteri kartı.</param>
/// <param name="LoyaltyRewardId">Kullanılacak hak.</param>
/// <param name="AppointmentItemId">Hediye olacak kalem.</param>
/// <param name="ServiceId">Kalemin hizmeti (hakkın hizmetiyle aynı olmalı).</param>
/// <param name="Today">Şubenin yerel günü (geçerlilik).</param>
/// <param name="UserId">Kullanan kullanıcı.</param>
public sealed record LoyaltyRewardRedemption(
    Guid BrandId, Guid BrandCustomerId, Guid LoyaltyRewardId, Guid AppointmentItemId, Guid ServiceId, LocalDate Today, Guid? UserId);
