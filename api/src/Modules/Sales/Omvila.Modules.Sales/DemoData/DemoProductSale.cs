using Omvila.Modules.Sales.Contracts;

namespace Omvila.Modules.Sales.DemoData;

/// <summary>Randevusuz demo ürün satışı: şube, müşteri ve satan personel (isteğe bağlı), satırlar ve tek ödeme yöntemi.</summary>
/// <param name="BrandId">Marka.</param>
/// <param name="BranchId">Şube.</param>
/// <param name="BrandCustomerId">Müşteri kartı.</param>
/// <param name="SellerStaffId">Satan personel.</param>
/// <param name="Lines">Ürün ve adet.</param>
/// <param name="Method">Ödeme yöntemi (tutar satış toplamı).</param>
public sealed record DemoProductSale(
    Guid BrandId, Guid BranchId, Guid? BrandCustomerId, Guid? SellerStaffId, IReadOnlyList<ProductLineDraft> Lines, CollectedPaymentMethod Method);
