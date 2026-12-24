namespace Omvila.Modules.Sales.Contracts;

/// <summary>Markanın bir penceredeki satış kayıtları (yalnız sayı; tutar yoktur).</summary>
/// <param name="Deposits">"Kapora geldi" ile işaretlenen havale.</param>
/// <param name="CashPayments">Kasaya giren tahsilat (nakit, kart, havale; kapora hariç).</param>
/// <param name="PackagesSold">Satılan paket (devirle açılan sayılmaz).</param>
/// <param name="LoyaltyStamps">Tamamlanan randevudan kazanılan damga.</param>
/// <param name="GiftVouchersSold">Satılan hediye çeki (iptal edilen sayılmaz).</param>
/// <param name="ProductSales">Ürün satışı.</param>
/// <param name="LoyaltyEnabled">Sadakat kartı kuralı açık.</param>
public sealed record PlatformSalesUsage(
    int Deposits, int CashPayments, int PackagesSold, int LoyaltyStamps, int GiftVouchersSold, int ProductSales, bool LoyaltyEnabled);
