using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>Satış satırı: satış anındaki ad ve birim fiyat, adet, iade edilen adet.</summary>
internal sealed class ProductSaleLine
{
    private ProductSaleLine()
    {
    }

    internal ProductSaleLine(Guid id, Guid brandId, Guid productSaleId, Guid productId, string nameSnapshot, long unitPriceMinor, int quantity)
    {
        Id = id;
        BrandId = brandId;
        ProductSaleId = productSaleId;
        ProductId = productId;
        NameSnapshot = nameSnapshot;
        UnitPriceMinor = unitPriceMinor;
        Quantity = quantity;
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid ProductSaleId { get; private set; }

    public Guid ProductId { get; private set; }

    public string NameSnapshot { get; private set; } = string.Empty;

    public long UnitPriceMinor { get; private set; }

    public int Quantity { get; private set; }

    public int ReturnedQuantity { get; private set; }

    public int RemainingQuantity => Quantity - ReturnedQuantity;

    public long LineTotalMinor => UnitPriceMinor * Quantity;

    internal void AddReturned(int quantity) => ReturnedQuantity += quantity;
}
