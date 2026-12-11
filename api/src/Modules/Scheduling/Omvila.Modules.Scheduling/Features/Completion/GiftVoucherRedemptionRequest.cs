using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Features.Completion;

/// <summary>Sözleşme GiftVoucherRedemptionRequest ("Hediye çeki" ödeme satırı; C4).</summary>
/// <param name="GiftVoucherId">Çek.</param>
/// <param name="Amount">Çekten düşülecek tutar (0'dan büyük).</param>
internal sealed record GiftVoucherRedemptionRequest(Guid? GiftVoucherId, CompletionAmount? Amount)
{
    public void Validate(string path, Currency currency, Dictionary<string, string[]> errors)
    {
        ArgumentNullException.ThrowIfNull(errors);
        if (GiftVoucherId is null)
        {
            errors[$"{path}.giftVoucherId"] = ["required"];
        }

        if (Amount is not { AmountMinor: not null, Currency: not null })
        {
            errors[$"{path}.amount"] = ["required"];
        }
        else if (!string.Equals(Amount.Currency, currency.ToString(), StringComparison.Ordinal))
        {
            errors[$"{path}.amount.currency"] = ["invalid_format"];
        }
        else if (Amount.AmountMinor <= 0)
        {
            errors[$"{path}.amount"] = ["out_of_range"];
        }
    }
}
