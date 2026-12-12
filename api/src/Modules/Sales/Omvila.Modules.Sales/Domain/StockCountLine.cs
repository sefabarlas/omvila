using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Domain;

/// <summary>Sayım satırı: beklenen (defter) ve sayılan adet.</summary>
internal sealed class StockCountLine
{
    private StockCountLine()
    {
    }

    internal StockCountLine(Guid id, Guid brandId, Guid stockCountId, Guid productId, int expectedQuantity, int countedQuantity)
    {
        Id = id;
        BrandId = brandId;
        StockCountId = stockCountId;
        ProductId = productId;
        ExpectedQuantity = expectedQuantity;
        CountedQuantity = countedQuantity;
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Guid StockCountId { get; private set; }

    public Guid ProductId { get; private set; }

    public int ExpectedQuantity { get; private set; }

    public int CountedQuantity { get; private set; }

    public int Delta => CountedQuantity - ExpectedQuantity;
}
