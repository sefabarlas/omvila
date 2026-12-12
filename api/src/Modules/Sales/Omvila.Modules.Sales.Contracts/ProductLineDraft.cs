namespace Omvila.Modules.Sales.Contracts;

/// <summary>"Tamamla ve ödeme al"ın "Ürünler" satırı (C3): ürün ve adet; fiyat ürünün güncel fiyatıdır.</summary>
/// <param name="ProductId">Ürün.</param>
/// <param name="Quantity">Adet.</param>
public sealed record ProductLineDraft(Guid ProductId, int Quantity);
