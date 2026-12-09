using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Sadakat damga defteri (alan-modeli.md § LoyaltyStampEntry). Sayaç bir alan değil, <c>Σ Delta</c>'dır. Randevu başka modülde olduğu
/// için kimliği yabancı anahtarsız tutulur; bir randevu en çok bir <see cref="LoyaltyStampKind.Earned"/> satırı yazar.
/// </summary>
internal sealed class LoyaltyStampEntry
{
    public const int ReasonMaxLength = 200;

    private LoyaltyStampEntry()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid BrandCustomerId { get; private set; }

    public LoyaltyStampKind Kind { get; private set; }

    public int Delta { get; private set; }

    public Guid? AppointmentId { get; private set; }

    public string? Reason { get; private set; }

    public Guid? ByUserId { get; private set; }

    public Instant OccurredUtc { get; private set; }

    // Kural: dilim-08 kabul kriteri 2 (randevu başına bir damga)
    public static LoyaltyStampEntry Earn(IIdGenerator ids, Guid brandId, Guid brandCustomerId, Guid appointmentId, Instant now) =>
        New(ids, brandId, brandCustomerId, LoyaltyStampKind.Earned, 1, now, appointmentId: appointmentId);

    /// <summary>"Damgayı düzelt": <paramref name="delta"/> eksi ise geri alma. Sayacın 0'ın altına inmemesi çağıranda denetlenir.</summary>
    // Kural: dilim-08 kabul kriteri 8 (neden zorunlu, kullanıcı saklanır)
    public static LoyaltyStampEntry Adjust(IIdGenerator ids, Guid brandId, Guid brandCustomerId, int delta, string reason, Guid? userId, Instant now)
    {
        var trimmed = reason?.Trim();
        if (delta == 0 || string.IsNullOrEmpty(trimmed) || trimmed.Length > ReasonMaxLength)
        {
            throw new DomainException("Düzeltmede sayı sıfırdan farklı ve neden 1–200 karakter olmalı.");
        }

        return New(ids, brandId, brandCustomerId, LoyaltyStampKind.Adjusted, delta, now, reason: trimmed, userId: userId);
    }

    /// <summary>Hedef kadar damganın hakka dönüşmesi.</summary>
    // Kural: dilim-08 kabul kriteri 4
    public static LoyaltyStampEntry Convert(IIdGenerator ids, Guid brandId, Guid brandCustomerId, int stampTarget, Instant now) =>
        stampTarget > 0
            ? New(ids, brandId, brandCustomerId, LoyaltyStampKind.Converted, -stampTarget, now)
            : throw new DomainException("Hedef sıfırdan büyük olmalı.");

    /// <summary>Birleştirmede hayatta kalan karta taşıma.</summary>
    public void MoveTo(Guid brandCustomerId) => BrandCustomerId = brandCustomerId;

    private static LoyaltyStampEntry New(
        IIdGenerator ids, Guid brandId, Guid brandCustomerId, LoyaltyStampKind kind, int delta, Instant now,
        Guid? appointmentId = null, string? reason = null, Guid? userId = null)
    {
        ArgumentNullException.ThrowIfNull(ids);
        return new LoyaltyStampEntry
        {
            Id = ids.New(),
            BrandId = brandId,
            BrandCustomerId = brandCustomerId,
            Kind = kind,
            Delta = delta,
            AppointmentId = appointmentId,
            Reason = reason,
            ByUserId = userId,
            OccurredUtc = now,
        };
    }
}
