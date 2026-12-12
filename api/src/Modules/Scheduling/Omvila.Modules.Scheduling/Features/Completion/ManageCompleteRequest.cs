using Omvila.Modules.Sales.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Features.Completion;

/// <summary>Sözleşme ManageCompleteRequest ("Tamamla ve ödeme al" gövdesi).</summary>
/// <param name="Payments">Ödeme satırları (en fazla 3; alınacak 0 ise boş).</param>
/// <param name="PackageRedemptions">"Paketten" düşülecek kalemler (en fazla 5).</param>
/// <param name="LoyaltyRewardRedemption">"Sadakat hediyesini kullan" (en çok bir hak; C6).</param>
/// <param name="GiftVoucherRedemptions">"Hediye çeki" satırları (en çok <see cref="PlatformDefaults.MaxGiftVoucherRedemptions"/>; C4).</param>
/// <param name="ProductLines">"Ürünler" satırları (C3; adet ve tekrar kuralları Sales'te).</param>
/// <param name="ProductSellerStaffId">"Satan personel · ürün primi" (C3; verilmezse ilk kalemin personeli).</param>
internal sealed record ManageCompleteRequest(
    IReadOnlyList<CompletionPayment>? Payments,
    IReadOnlyList<PackageRedemptionRequest>? PackageRedemptions,
    LoyaltyRewardRedemptionRequest? LoyaltyRewardRedemption = null,
    IReadOnlyList<GiftVoucherRedemptionRequest>? GiftVoucherRedemptions = null,
    IReadOnlyList<ProductLineRequest>? ProductLines = null,
    Guid? ProductSellerStaffId = null)
{
    public const int MaxProductLines = 20;

    public const int MaxPayments = 3;
    public const int MaxPackageRedemptions = 5;

    /// <summary>
    /// Biçim denetimi: payments zorunlu ve ≤ 3; her satırda yöntem Cash/Card/Transfer, tutar &gt; 0 ve randevunun para biriminde;
    /// packageRedemptions ≤ 5 ve iki kimlik dolu; giftVoucherRedemptions ≤ 2, çek ve tutar dolu. Toplam ve durum randevu kuralındadır.
    /// </summary>
    public Dictionary<string, string[]> Validate(Currency currency)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (Payments is null)
        {
            errors["payments"] = ["required"];
        }
        else if (Payments.Count > MaxPayments)
        {
            errors["payments"] = ["out_of_range"];
        }
        else
        {
            for (var i = 0; i < Payments.Count; i++)
            {
                if (Payments[i] is { } payment)
                {
                    payment.Validate($"payments[{i}]", currency, errors);
                }
                else
                {
                    errors[$"payments[{i}]"] = ["required"];
                }
            }
        }

        if (PackageRedemptions is { Count: > MaxPackageRedemptions })
        {
            errors["packageRedemptions"] = ["out_of_range"];
        }
        else if (PackageRedemptions is not null)
        {
            for (var i = 0; i < PackageRedemptions.Count; i++)
            {
                if (PackageRedemptions[i] is not { AppointmentItemId: not null, CustomerPackageItemId: not null })
                {
                    errors[$"packageRedemptions[{i}]"] = ["required"];
                }
            }
        }

        if (LoyaltyRewardRedemption is not null and not { AppointmentItemId: not null, LoyaltyRewardId: not null })
        {
            errors["loyaltyRewardRedemption"] = ["required"];
        }

        ValidateGiftVouchers(currency, errors);
        if (ProductLines is { Count: > MaxProductLines })
        {
            errors["productLines"] = ["out_of_range"];
        }
        else if (ProductLines is not null && ProductLines.Any(l => l is not { ProductId: not null, Quantity: not null }))
        {
            errors["productLines"] = ["required"];
        }

        return errors;
    }

    /// <summary>Doğrulanmış "Ürünler" satırları.</summary>
    public IReadOnlyList<ProductLineDraft> Products() =>
        [.. (ProductLines ?? []).Select(l => new ProductLineDraft(l.ProductId!.Value, l.Quantity!.Value))];

    private void ValidateGiftVouchers(Currency currency, Dictionary<string, string[]> errors)
    {
        if (GiftVoucherRedemptions is { Count: > PlatformDefaults.MaxGiftVoucherRedemptions })
        {
            errors["giftVoucherRedemptions"] = ["out_of_range"];
        }
        else if (GiftVoucherRedemptions is not null)
        {
            for (var i = 0; i < GiftVoucherRedemptions.Count; i++)
            {
                if (GiftVoucherRedemptions[i] is { } voucher)
                {
                    voucher.Validate($"giftVoucherRedemptions[{i}]", currency, errors);
                }
                else
                {
                    errors[$"giftVoucherRedemptions[{i}]"] = ["required"];
                }
            }
        }
    }

    /// <summary>Doğrulanmış çek satırları.</summary>
    public IReadOnlyList<GiftVoucherUse> GiftVoucherUses(Currency currency) =>
        [.. (GiftVoucherRedemptions ?? []).Select(v => new GiftVoucherUse(v.GiftVoucherId!.Value, new Money(v.Amount!.AmountMinor!.Value, currency)))];

    /// <summary>Doğrulanmış satırlar.</summary>
    public IReadOnlyList<CompletionPaymentLine> Lines(Currency currency) =>
        [.. (Payments ?? []).Select(p => new CompletionPaymentLine(Enum.Parse<CollectedPaymentMethod>(p.Method!), new Money(p.Amount!.AmountMinor!.Value, currency)))];
}
