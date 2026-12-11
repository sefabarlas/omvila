using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>"Hediye çekiyle öde" isteği (bir randevunun çekleri).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BranchId">Kullanıldığı şube (çek bütün şubelerde geçerli).</param>
/// <param name="BrandCustomerId">Randevunun müşteri kartı.</param>
/// <param name="AppointmentId">Randevu (tahsis hedefi).</param>
/// <param name="Uses">Çekler ve düşülecek tutarlar (çağıranda biçimi doğrulanmış, çekler birbirinden farklı).</param>
/// <param name="Today">Şubenin yerel günü (son gün denetimi).</param>
/// <param name="UserId">Kullanan kullanıcı.</param>
public sealed record GiftVoucherRedemptionBatch(
    Guid BrandId, Guid BranchId, Guid BrandCustomerId, Guid AppointmentId, IReadOnlyList<GiftVoucherUse> Uses, LocalDate Today, Guid? UserId);
