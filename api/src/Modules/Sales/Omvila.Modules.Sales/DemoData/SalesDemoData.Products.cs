using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Features.ProductSales;
using Omvila.Modules.Sales.Features.Products;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.DemoData;

/// <summary>
/// Ürün ve stok demo verisi (C3, dilim-11 § Demo verisi): ürünler, stok girişi, sayım, randevusuz satış ve iade. Kayıtlar üretimdeki
/// sınıflarla (<see cref="ProductCatalog"/>, <see cref="ProductStock"/>, <see cref="ProductSaleWriter"/>) verilen anda yazılır; satış
/// kasaya ve prim dönemine kendi gününde düşer. Bildirim yazılmaz.
/// </summary>
public sealed partial class SalesDemoData
{
    /// <summary>Demo kullanıcısı bütün şubeleri görür (sahip).</summary>
    private static readonly BranchScope AllBranches = BranchScope.From(
        new ClaimsPrincipal(new ClaimsIdentity([new Claim(OmvilaClaims.BranchIds, OmvilaClaims.AllBranches)])));

    /// <summary>Ürün ekler (başlangıç stoku yok); arşivlenecekse pasif yazar. Dönüş: ürün kimliği.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="input">Ürün.</param>
    /// <param name="archived">Arşivde mi.</param>
    /// <param name="at">Oluşturma anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<Guid> AddProductAsync(Guid brandId, DemoProduct input, bool archived, Instant at, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(input);
        var created = await new ProductCatalog(_db, _tenants, _ids, new AtClock(at)).CreateAsync(
            brandId,
            new ProductCreateRequest(
                input.Name, input.Manufacturer, input.Barcode, new MoneyInput(input.PriceMinor, PlatformDefaults.DefaultCurrency.ToString()),
                input.SaleCommissionPercent, input.LowStockThreshold, InitialStock: null),
            AllBranches,
            userId: null,
            ct);
        if (!created.IsSuccess)
        {
            throw new DomainException("Demo ürünü eklenemedi.");
        }

        var product = created.Value.Product;
        if (archived)
        {
            product.SetActive(false);
            await _db.SaveChangesAsync(ct);
        }

        return product.Id;
    }

    /// <summary>Şubeye stok girişi ("Tedarikçi teslimatı").</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Şube.</param>
    /// <param name="productId">Ürün.</param>
    /// <param name="quantity">Adet.</param>
    /// <param name="note">Not.</param>
    /// <param name="at">Hareket anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task ReceiveStockAsync(Guid brandId, Guid branchId, Guid productId, int quantity, string? note, Instant at, CancellationToken ct)
    {
        var moved = await new ProductStock(_db, _tenants, _ids, new AtClock(at)).RecordMovementAsync(
            brandId, productId, new StockMovementRequest(branchId, "Received", quantity, note), AllBranches, userId: null, ct);
        if (!moved.IsSuccess)
        {
            throw new DomainException("Demo stok girişi yazılamadı.");
        }
    }

    /// <summary>Şubede sayım: verilen ürünlerin sayılan adetleri; farkı olana sayım düzeltmesi.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Şube.</param>
    /// <param name="counted">Ürün → sayılan adet.</param>
    /// <param name="at">Sayım anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task CountStockAsync(Guid brandId, Guid branchId, IReadOnlyDictionary<Guid, int> counted, Instant at, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(counted);
        var result = await new ProductStock(_db, _tenants, _ids, new AtClock(at)).RecordCountAsync(
            brandId,
            new StockCountRequest(branchId, null, [.. counted.Select(c => new StockCountLineRequest(c.Key, c.Value))]),
            AllBranches,
            userId: null,
            ct);
        if (!result.IsSuccess)
        {
            throw new DomainException("Demo sayımı yazılamadı.");
        }
    }

    /// <summary>Randevusuz ürün satışı (tutar satış toplamı, tek ödeme). Dönüş: satış ve satır kimlikleri.</summary>
    /// <param name="input">Satış.</param>
    /// <param name="at">Satış anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task<(Guid SaleId, IReadOnlyList<Guid> LineIds)> SellProductsAsync(DemoProductSale input, Instant at, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(input);
        var productIds = input.Lines.Select(l => l.ProductId).ToList();
        var prices = await _db.Products.Where(p => p.BrandId == input.BrandId && productIds.Contains(p.Id))
            .ToDictionaryAsync(p => p.Id, p => p.PriceMinor, ct);
        var total = input.Lines.Sum(l => prices[l.ProductId] * l.Quantity);
        var sold = await Writer(at).SellAsync(
            input.BrandId,
            new ProductSaleRequest(
                input.BranchId, input.BrandCustomerId, input.SellerStaffId,
                [.. input.Lines.Select(l => new ProductLineRequest(l.ProductId, l.Quantity))],
                [new ProductPaymentRequest(input.Method.ToString(), new MoneyInput(total, PlatformDefaults.DefaultCurrency.ToString()))]),
            AllBranches,
            userId: null,
            ct);
        if (!sold.IsSuccess)
        {
            throw new DomainException("Demo ürün satışı yazılamadı.");
        }

        return (sold.Value.Id, [.. sold.Value.Lines.Select(l => l.Id)]);
    }

    /// <summary>Satışın bir satırından iade (stoka geri ekler, tahsilat iade işaretlenir, prime ters kayıt).</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="saleId">Satış.</param>
    /// <param name="lineId">Satır.</param>
    /// <param name="quantity">Adet.</param>
    /// <param name="reason">İade nedeni.</param>
    /// <param name="at">İade anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task ReturnProductAsync(Guid brandId, Guid saleId, Guid lineId, int quantity, string reason, Instant at, CancellationToken ct)
    {
        var version = await _db.ProductSales.Where(s => s.Id == saleId).Select(s => s.Version).SingleAsync(ct);
        var returned = await Writer(at).ReturnAsync(
            brandId, saleId, new ProductReturnRequest([new ProductReturnLineRequest(lineId, quantity)], Restock: true, reason), AllBranches, version,
            userId: null, ct);
        if (!returned.IsSuccess)
        {
            throw new DomainException("Demo ürün iadesi yazılamadı.");
        }
    }

    private ProductSaleWriter Writer(Instant at) => new(_db, _customers, _tenants, _ids, new AtClock(at));
}
