namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Rezervasyon sayfasında personel (sözleşme PublicCatalog.staff).</summary>
/// <param name="StaffId">Personel.</param>
/// <param name="DisplayName">Görünen ad (yoksa ad soyad).</param>
/// <param name="Title">Unvan.</param>
/// <param name="PhotoUrl">Fotoğrafın herkese açık adresi (T-159); yoksa null.</param>
public sealed record PublicStaffCard(Guid StaffId, string DisplayName, string? Title, string? PhotoUrl);
