namespace Omvila.Modules.Platform.Domain;

/// <summary>İşletmeyi kapatma talebinin durumu (durum-makinesi.md § 10).</summary>
internal enum BrandClosureRequestStatus
{
    Pending,

    Completed,

    Rejected,
}
