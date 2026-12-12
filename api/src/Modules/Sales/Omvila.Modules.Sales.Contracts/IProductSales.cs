using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// "Tamamla ve ödeme al"da ürün satırları (C3, dilim-11 kabul kriteri 5). Fiyat randevu toplamından önce okunur; satış, stok ve prim
/// <see cref="IAppointmentPayments.RecordCompletionAsync"/> içinde, aynı transaction'da yazılır.
/// </summary>
public interface IProductSales
{
    /// <summary>
    /// Satırların toplamı (ürünün güncel fiyatı × adet). Biçim 400 (<c>productLines</c>, <c>productLines.quantity</c>), satan personel
    /// şubede çalışmıyorsa 400 (<c>productSellerStaffId</c>), bilinmeyen ürün 404, arşivdeki ürün 409 <c>product_unavailable</c>
    /// (meta.productId). Satır yoksa 0.
    /// </summary>
    Task<Result<long>> QuoteAsync(ProductQuoteRequest request, CancellationToken ct);
}
