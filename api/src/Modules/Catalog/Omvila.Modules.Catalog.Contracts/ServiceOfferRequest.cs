namespace Omvila.Modules.Catalog.Contracts;

/// <summary>Çözülecek hizmet ve personel.</summary>
/// <param name="ServiceId">Hizmet.</param>
/// <param name="StaffId">Personel; <c>null</c> personelsiz çözüm.</param>
/// <param name="AllowInactive">
/// Pasif hizmet de çözülür: var olan randevunun saati değiştirilirken ve yalnız ad gösterilirken (B8). Yeni randevuda verilmez.
/// </param>
public sealed record ServiceOfferRequest(Guid ServiceId, Guid? StaffId, bool AllowInactive = false);
