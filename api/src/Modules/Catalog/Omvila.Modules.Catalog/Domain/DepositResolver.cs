using Omvila.SharedKernel;

namespace Omvila.Modules.Catalog.Domain;

/// <summary>
/// Bir kalemin kaporası (sureler-ve-ayarlar.md § Kapora, "Bir kalem için kapora çözümü" birebir).
/// Yüzde kapora liraya yuvarlanır (en yakın tam lira, AwayFromZero): havale tutarı kuruşlu olmasın.
/// StartingFrom fiyatlı hizmette yüzde en düşük (gösterilen) fiyattan hesaplanır.
/// </summary>
internal static class DepositResolver
{
    private const long MinorPerLira = 100;

    public static Money? Resolve(DepositRule rule, Money itemPrice, DepositContext context)
    {
        ArgumentNullException.ThrowIfNull(rule);
        ArgumentNullException.ThrowIfNull(context);
        if (!context.HasActiveBankAccount || !context.IsOnlineChannel || context.IsPackageRedemption)
        {
            return null;
        }

        var applies = rule.Mode switch
        {
            DepositMode.Never => false,
            DepositMode.Always => true,
            _ => context.BrandPolicy switch
            {
                BrandDepositPolicy.Always => true,
                BrandDepositPolicy.RiskyCustomersOnly => context.CustomerNoShowCount >= context.RiskyCustomerNoShowThreshold,
                _ => false,
            },
        };

        return applies ? Amount(rule, itemPrice) : null;
    }

    /// <summary>
    /// Rezervasyon sayfasındaki bilgi amaçlı kapora ("Kapora 300 ₺"; sözleşme publicGetBranchCatalog hasDeposit/depositHint):
    /// online kanalda, geçmişi olmayan müşteri için çözüm. Riskli müşteri eşiği en az 1 olduğundan "yalnız riskli müşterilerde"
    /// politikası bu görünümde kapora istemez; kesin kapora randevu oluşturulurken müşteriye göre hesaplanır.
    /// </summary>
    public static Money? ResolveHint(DepositRule rule, Money itemPrice, bool hasActiveBankAccount, BrandDepositPolicy brandPolicy) =>
        Resolve(rule, itemPrice, new DepositContext(
            hasActiveBankAccount, IsOnlineChannel: true, IsPackageRedemption: false, brandPolicy, CustomerNoShowCount: 0, RiskyCustomerNoShowThreshold: 1));

    /// <summary>
    /// Panelde salonun istediği kapora önerisi (B4; acik-sorular.md T-161): aktif hesap yoksa veya hizmet "Hiç isteme" ise yok;
    /// aksi hâlde hizmetin tanımlı tutarı veya yüzdesi (marka politikası ve riskli müşteri kuralı aranmaz, salon istemiştir).
    /// </summary>
    public static Money? ResolveRequested(DepositRule rule, Money itemPrice, bool hasActiveBankAccount)
    {
        ArgumentNullException.ThrowIfNull(rule);
        return hasActiveBankAccount && rule.Mode != DepositMode.Never ? Amount(rule, itemPrice) : null;
    }

    private static Money? Amount(DepositRule rule, Money itemPrice)
    {
        if (rule.Amount is { } amount)
        {
            return amount;
        }

        if (rule.Percent is not { } percent)
        {
            return null;
        }

        var liras = decimal.Round(itemPrice.AmountMinor * percent / 100m / MinorPerLira, 0, MidpointRounding.AwayFromZero);
        return new Money((long)liras * MinorPerLira, itemPrice.Currency);
    }
}
