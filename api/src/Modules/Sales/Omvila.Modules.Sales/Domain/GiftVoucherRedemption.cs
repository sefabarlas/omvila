using NodaTime;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Hediye çeki kullanımı (alan-modeli.md § GiftVoucherRedemption; C4): tamamlamada çekten düşülen tutar. Karşılığı aynı tutarlı
/// <c>Payment(GiftVoucher)</c> kaydıdır.
/// </summary>
internal sealed class GiftVoucherRedemption
{
    private GiftVoucherRedemption()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid GiftVoucherId { get; private set; }

    public Guid AppointmentId { get; private set; }

    public Guid PaymentId { get; private set; }

    /// <summary>Kullanıldığı şube (çek marka geneli geçerli).</summary>
    public Guid BranchId { get; private set; }

    public long AmountMinor { get; private set; }

    public Instant RedeemedUtc { get; private set; }

    public Guid? ByUserId { get; private set; }

    internal static GiftVoucherRedemption Create(
        Guid id, Guid brandId, Guid giftVoucherId, Guid appointmentId, Guid paymentId, Guid branchId, long amountMinor, Guid? userId, Instant now) =>
        new()
        {
            Id = id,
            BrandId = brandId,
            GiftVoucherId = giftVoucherId,
            AppointmentId = appointmentId,
            PaymentId = paymentId,
            BranchId = branchId,
            AmountMinor = amountMinor,
            RedeemedUtc = now,
            ByUserId = userId,
        };
}
