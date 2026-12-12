namespace Omvila.Modules.Sales.Domain;

/// <summary>Stok hareketi türü (alan-modeli.md § ProductStockMovement).</summary>
internal enum ProductStockMovementKind
{
    /// <summary>"Stok girişi" (+).</summary>
    Received,

    /// <summary>Satış (−).</summary>
    Sold,

    /// <summary>İade ile stoka geri ekleme (+).</summary>
    Returned,

    /// <summary>"Salonda kullanıldı" (−).</summary>
    Consumed,

    /// <summary>"Fire" (−).</summary>
    Damaged,

    /// <summary>Sayım düzeltmesi (+/−).</summary>
    Counted,
}
