namespace Omvila.Modules.Sales.Contracts;

/// <summary>Tamamlamada ürün satırlarının fiyatlanması ve doğrulanması (C3).</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BranchId">Randevunun şubesi.</param>
/// <param name="Lines">"Ürünler" satırları.</param>
/// <param name="SellerStaffId">Satan personel (verilmezse çağıran randevunun ilk kalemindeki personeli verir); şubede çalışmalı.</param>
/// <param name="SellerGiven">Satan personel istekte açıkça verildi mi (hata alanı yalnız o zaman <c>productSellerStaffId</c>).</param>
public sealed record ProductQuoteRequest(Guid BrandId, Guid BranchId, IReadOnlyList<ProductLineDraft> Lines, Guid? SellerStaffId, bool SellerGiven);
