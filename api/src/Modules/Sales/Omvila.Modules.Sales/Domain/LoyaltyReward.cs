using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Sadakat hediye hakkı (alan-modeli.md § LoyaltyReward). Doğduğu andaki hediye hizmete bağlıdır; kasada aynı hizmetteki kaleme
/// uygulanır (kalem 0 TL "Hediye"). Haklar birikir. Geçerlilik seçiliyse son kullanım günü geçince Expired olur.
/// </summary>
internal sealed class LoyaltyReward
{
    private LoyaltyReward()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BrandCustomerId { get; private set; }

    public Guid ServiceId { get; private set; }

    public Instant EarnedUtc { get; private set; }

    /// <summary>Son kullanım günü (bu gün dahil); süresizse null.</summary>
    public LocalDate? ExpiresOn { get; private set; }

    public LoyaltyRewardStatus Status { get; private set; }

    public Guid? RedeemedAppointmentItemId { get; private set; }

    public Instant? RedeemedUtc { get; private set; }

    public Guid? RedeemedByUserId { get; private set; }

    // Kural: dilim-08 kabul kriteri 4, 10
    public static LoyaltyReward Earn(IIdGenerator ids, Guid brandId, Guid brandCustomerId, Guid serviceId, LocalDate? expiresOn, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        return new LoyaltyReward
        {
            Id = ids.New(),
            BrandId = brandId,
            BrandCustomerId = brandCustomerId,
            ServiceId = serviceId,
            EarnedUtc = now,
            ExpiresOn = expiresOn,
            Status = LoyaltyRewardStatus.Available,
        };
    }

    /// <summary>Kullanılabilir mi: Available ve son kullanım günü geçmemiş.</summary>
    public bool IsUsableOn(LocalDate today) => Status == LoyaltyRewardStatus.Available && (ExpiresOn is null || today <= ExpiresOn);

    /// <summary>Kasada kullan; kullanılamıyorsa 409 loyalty_reward_unavailable.</summary>
    // Kural: dilim-08 kabul kriteri 5, 6
    public Result Redeem(Guid appointmentItemId, Guid serviceId, LocalDate today, Guid? userId, Instant now)
    {
        if (!IsUsableOn(today) || serviceId != ServiceId)
        {
            return Error.Conflict(ErrorCodes.LoyaltyRewardUnavailable, new Dictionary<string, object?>(StringComparer.Ordinal) { ["loyaltyRewardId"] = Id });
        }

        Status = LoyaltyRewardStatus.Redeemed;
        RedeemedAppointmentItemId = appointmentItemId;
        RedeemedUtc = now;
        RedeemedByUserId = userId;
        return Result.Success();
    }

    /// <summary>Son kullanım günü geçen Available hak Expired olur (idempotent).</summary>
    // Kural: dilim-08 kabul kriteri 10
    public bool ExpireIfPast(LocalDate today)
    {
        if (Status != LoyaltyRewardStatus.Available || ExpiresOn is not { } last || today <= last)
        {
            return false;
        }

        Status = LoyaltyRewardStatus.Expired;
        return true;
    }

    /// <summary>Birleştirmede hayatta kalan karta taşıma.</summary>
    public void MoveTo(Guid brandCustomerId) => BrandCustomerId = brandCustomerId;
}
