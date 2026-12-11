using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>
/// Hediye çeki (alan-modeli.md § GiftVoucher; dilim-09, C4). OMVILA para almaz: çek yalnız salonda satılır ve kasada kullanılır
/// (kural 1). Kod tek anahtardır (hamiline); satın alan müşteri yalnız bilgidir. Bakiye bir alan değil, kullanım defterinden
/// hesaplanır; bakiye 0 olunca <see cref="GiftVoucherStatus.Redeemed"/>. Son kullanma günü satış şubesinin yerel günüdür.
/// </summary>
internal sealed class GiftVoucher
{
    public const int CancelReasonMaxLength = 300;

    private readonly List<GiftVoucherRedemption> _redemptions = [];

    private GiftVoucher()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    /// <summary>Satış şubesi.</summary>
    public Guid BranchId { get; private set; }

    /// <summary>8 karakter, tiresiz (<see cref="GiftVoucherCode"/>).</summary>
    public string Code { get; private set; } = string.Empty;

    public long AmountMinor { get; private set; }

    public string CurrencyCode { get; private set; } = string.Empty;

    public Instant SoldUtc { get; private set; }

    /// <summary>Son kullanma günü (bu gün dahil).</summary>
    public LocalDate ExpiresOn { get; private set; }

    public Guid? PurchaserBrandCustomerId { get; private set; }

    public Guid? SoldByUserId { get; private set; }

    public GiftVoucherStatus Status { get; private set; }

    public Instant? CancelledUtc { get; private set; }

    public Guid? CancelledByUserId { get; private set; }

    public string? CancelReason { get; private set; }

    public uint Version { get; private set; }

    public IReadOnlyList<GiftVoucherRedemption> Redemptions => _redemptions;

    /// <summary>Kalan: tutar − kullanımlar.</summary>
    public long BalanceMinor => AmountMinor - _redemptions.Sum(r => r.AmountMinor);

    public Currency Currency => Enum.TryParse<Currency>(CurrencyCode, out var c) ? c : PlatformDefaults.DefaultCurrency;

    /// <summary>
    /// "Hediye çeki sat": tutar tam lira ve <see cref="PlatformDefaults.GiftVoucherMinAmountMinor"/>–<see cref="PlatformDefaults.GiftVoucherMaxAmountMinor"/>
    /// arasında, geçerlilik <see cref="PlatformDefaults.GiftVoucherValidityOptionsDays"/> içinde olmalı; değilse 400 validation_failed.
    /// Son kullanma günü = satış günü + gün.
    /// </summary>
    // Kural: dilim-09 kabul kriteri 1, 2
    public static Result<GiftVoucher> Sell(
        IIdGenerator ids, Guid brandId, Guid branchId, string code, Money amount, int validityDays, LocalDate today, Guid? purchaserBrandCustomerId,
        Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        ArgumentException.ThrowIfNullOrWhiteSpace(code);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (amount.AmountMinor is < PlatformDefaults.GiftVoucherMinAmountMinor or > PlatformDefaults.GiftVoucherMaxAmountMinor
            || amount.AmountMinor % 100 != 0)
        {
            errors["amount"] = ["out_of_range"];
        }

        if (!PlatformDefaults.GiftVoucherValidityOptionsDays.Contains(validityDays))
        {
            errors["validityDays"] = ["out_of_range"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors);
        }

        return new GiftVoucher
        {
            Id = ids.New(),
            BrandId = brandId,
            BranchId = branchId,
            Code = code,
            AmountMinor = amount.AmountMinor,
            CurrencyCode = amount.Currency.ToString(),
            SoldUtc = now,
            ExpiresOn = today.PlusDays(validityDays),
            PurchaserBrandCustomerId = purchaserBrandCustomerId,
            SoldByUserId = userId,
            Status = GiftVoucherStatus.Active,
        };
    }

    /// <summary>Kullanılabilir mi: Active, son günü geçmemiş ve bakiyesi var.</summary>
    public bool IsUsableOn(LocalDate today) => Status == GiftVoucherStatus.Active && today <= ExpiresOn && BalanceMinor > 0;

    /// <summary>
    /// Kasada kullan: tutar sıfırdan büyük, çekin para biriminde ve bakiyeden küçük veya eşit olmalı; çek kullanılabilir değilse veya tutar
    /// uymuyorsa 409 gift_voucher_unavailable. Bakiye 0 olunca Redeemed.
    /// </summary>
    // Kural: dilim-09 kabul kriteri 4, 5, 6
    public Result<GiftVoucherRedemption> Redeem(
        IIdGenerator ids, Guid appointmentId, Guid paymentId, Guid branchId, Money amount, LocalDate today, Guid? userId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(ids);
        if (!IsUsableOn(today) || amount.AmountMinor <= 0 || amount.AmountMinor > BalanceMinor
            || !string.Equals(amount.Currency.ToString(), CurrencyCode, StringComparison.Ordinal))
        {
            return Unavailable();
        }

        var redemption = GiftVoucherRedemption.Create(ids.New(), BrandId, Id, appointmentId, paymentId, branchId, amount.AmountMinor, userId, now);
        _redemptions.Add(redemption);
        if (BalanceMinor == 0)
        {
            Status = GiftVoucherStatus.Redeemed;
        }

        return redemption;
    }

    /// <summary>
    /// "Çeki iptal et": yalnız hiç kullanılmamış Active çek (değilse 409 invalid_state_transition); neden zorunlu (400). Satış tahsilatının
    /// iade işareti çağırandadır.
    /// </summary>
    // Kural: dilim-09 kabul kriteri 7
    public Result Cancel(string? reason, Guid? userId, Instant now)
    {
        var cleaned = reason?.Trim();
        if (string.IsNullOrEmpty(cleaned))
        {
            return Error.Validation("reason", "required");
        }

        if (cleaned.Length > CancelReasonMaxLength)
        {
            return Error.Validation("reason", "too_long");
        }

        if (Status != GiftVoucherStatus.Active || _redemptions.Count > 0)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Status = GiftVoucherStatus.Cancelled;
        CancelReason = cleaned;
        CancelledByUserId = userId;
        CancelledUtc = now;
        return Result.Success();
    }

    /// <summary>Son kullanma günü geçen Active çek Expired olur (idempotent).</summary>
    // Kural: dilim-09 kabul kriteri 8
    public bool ExpireIfPast(LocalDate today)
    {
        if (Status != GiftVoucherStatus.Active || today <= ExpiresOn)
        {
            return false;
        }

        Status = GiftVoucherStatus.Expired;
        return true;
    }

    /// <summary>Birleştirmede satın alanı hayatta kalan karta taşı.</summary>
    public void MovePurchaserTo(Guid brandCustomerId) => PurchaserBrandCustomerId = brandCustomerId;

    /// <summary>KVKK silmesi: satın alan bağlantısı boşalır; çek ve kullanımları kalır.</summary>
    public void ErasePurchaser() => PurchaserBrandCustomerId = null;

    private Error Unavailable() =>
        Error.Conflict(ErrorCodes.GiftVoucherUnavailable, new Dictionary<string, object?>(StringComparer.Ordinal) { ["giftVoucherId"] = Id });
}
