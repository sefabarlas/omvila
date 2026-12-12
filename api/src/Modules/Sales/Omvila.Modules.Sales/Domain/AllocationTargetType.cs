namespace Omvila.Modules.Sales.Domain;

/// <summary>Tahsisin hedefi (alan-modeli.md § PaymentAllocation).</summary>
internal enum AllocationTargetType
{
    Appointment,
    CustomerPackage,

    /// <summary>Hediye çeki satışı (C4).</summary>
    GiftVoucher,

    /// <summary>Ürün satışı (C3).</summary>
    ProductSale,
}
