namespace Omvila.Modules.Sales.Domain;

/// <summary>Ürün satışının durumu: kayıtlı, bir kısmı iade edildi, tümü iade edildi.</summary>
internal enum ProductSaleStatus
{
    Recorded,
    PartiallyReturned,
    Returned,
}
