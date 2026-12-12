using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>İade satırı.</summary>
internal sealed class ProductReturnLine
{
    private ProductReturnLine()
    {
    }

    internal ProductReturnLine(Guid id, Guid brandId, Guid productReturnId, Guid productSaleLineId, int quantity)
    {
        Id = id;
        BrandId = brandId;
        ProductReturnId = productReturnId;
        ProductSaleLineId = productSaleLineId;
        Quantity = quantity;
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid ProductReturnId { get; private set; }

    public Guid ProductSaleLineId { get; private set; }

    public int Quantity { get; private set; }
}
