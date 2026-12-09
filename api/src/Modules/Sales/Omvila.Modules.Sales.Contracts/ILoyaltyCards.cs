using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Sadakat kartı (alan-modeli.md § LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward; dilim-08; C6). "Tamamla ve ödeme al" bunları
/// Scheduling istek transaction'ında çağırır; kiracı bağlamı kurulmuş olmalıdır. Randevum ilerlemeyi buradan okur. Damga ve hak hiçbir bildirim üretmez.
/// </summary>
public interface ILoyaltyCards
{
    /// <summary>409 loyalty_reward_unavailable hatasının meta anahtarı (sözleşme manageCompleteAppointment).</summary>
    public const string LoyaltyRewardMeta = "loyaltyRewardId";

    /// <summary>
    /// Hediye hakkını kaleme uygular (hak Redeemed). Kural kapalıysa, hak bu müşterinin değilse, kullanılmış veya süresi geçmişse ya da
    /// hizmet uyuşmuyorsa hiçbir şey yazılmaz ve 409 <c>loyalty_reward_unavailable</c> (<c>meta.loyaltyRewardId</c>) döner.
    /// </summary>
    Task<Result> RedeemAsync(LoyaltyRewardRedemption redemption, CancellationToken ct);

    /// <summary>
    /// Tamamlanan randevunun damgası: kural açıksa ve randevu damga veriyorsa 1 damga yazar; sayaç hedefe ulaşırsa hak doğar.
    /// Damga vermeyen randevuda bir şey yapmaz. Kart satırı başına kilitlenir.
    /// </summary>
    Task AwardForCompletionAsync(LoyaltyCompletion completion, CancellationToken ct);

    /// <summary>
    /// Müşteriye gösterilen ilerleme (Randevum, Paketlerim; dilim-08 kabul kriteri 12). Kural kapalıysa veya tanımlı değilse null.
    /// Markanın kiracı bağlamında veya platform bağlamında çağrılır.
    /// </summary>
    Task<LoyaltyCardProgress?> GetProgressAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct);
}
