namespace Omvila.Modules.Sales.Domain;

/// <summary>Ürünün şubedeki stok durumu: "Stokta", "Azaldı" (eşik veya altı, 0'dan büyük), "Tükendi" (0 veya altı).</summary>
internal enum ProductStockStatus
{
    InStock,
    Low,
    Out,
}
