namespace Omvila.Modules.Sales.Domain;

/// <summary>Müşteri paketi durumu (durum-makinesi.md § 5). Transferred: kalan seanslar başka müşteriye devredildi (T-164).</summary>
internal enum CustomerPackageStatus
{
    Active,
    Expired,
    Refunded,
    Transferred,
}
