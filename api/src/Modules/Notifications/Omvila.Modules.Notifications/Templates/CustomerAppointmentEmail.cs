using NodaTime;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// Müşteriye salon adına giden randevu e-postasının ortak verisi (brif B1, D1–D3; T-149). Saatler şubenin saat diliminde.
/// </summary>
/// <param name="BrandName">Salon adı (gönderen adı da budur).</param>
/// <param name="AddressLine">Şube adresi ve ilçesi.</param>
/// <param name="CustomerFirstName">Müşterinin adı (selamlama).</param>
/// <param name="Start">Randevunun başlangıcı (yerel).</param>
/// <param name="ServiceNames">Hizmetler.</param>
/// <param name="StaffNames">Personelin müşteriye görünen adları.</param>
/// <param name="ManageUrl">Randevu sayfası (/r/); yoksa boş.</param>
/// <param name="DirectionsUrl">Yol tarifi (şubenin konumu varsa); yoksa boş.</param>
/// <param name="BookingUrl">Rezervasyon sayfası.</param>
internal sealed record CustomerAppointmentEmail(
    string BrandName,
    string AddressLine,
    string CustomerFirstName,
    LocalDateTime Start,
    IReadOnlyList<string> ServiceNames,
    IReadOnlyList<string> StaffNames,
    Uri? ManageUrl,
    Uri? DirectionsUrl,
    Uri BookingUrl);
