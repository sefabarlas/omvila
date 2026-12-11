using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Hediye çeki kullanımı (alan-modeli.md § GiftVoucher, GiftVoucherRedemption; dilim-09; C4). "Tamamla ve ödeme al" bunu Scheduling istek
/// transaction'ında çağırır; kiracı bağlamı kurulmuş olmalıdır. Çekle ödeme tahsilat değildir (Kasa toplamına ve net tahsilata girmez),
/// prim tabanında sayılır. Bildirim üretilmez.
/// </summary>
public interface IGiftVouchers
{
    /// <summary>409 gift_voucher_unavailable hatasının meta anahtarı (sözleşme manageCompleteAppointment).</summary>
    public const string GiftVoucherMeta = "giftVoucherId";

    /// <summary>
    /// Çekleri randevuya uygular: çek satırları kimlik sırasıyla kilitlenir, her çek için <c>Payment(GiftVoucher)</c> ve kullanım kaydı
    /// yazılır, bakiye 0 olan çek Redeemed olur. Çeklerden biri bulunamazsa, Active değilse, son günü geçtiyse veya tutar bakiyeyi aşıyorsa
    /// hiçbir şey yazılmaz ve 409 <c>gift_voucher_unavailable</c> (<c>meta.giftVoucherId</c>) döner.
    /// </summary>
    Task<Result> RedeemAsync(GiftVoucherRedemptionBatch batch, CancellationToken ct);
}
