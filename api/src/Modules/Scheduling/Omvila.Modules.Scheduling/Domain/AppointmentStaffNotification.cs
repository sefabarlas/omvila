using NodaTime;

namespace Omvila.Modules.Scheduling.Domain;

/// <summary>
/// İşletmeye ilk bildirimin yazıldığı an (randevu geçmişi "İşletmeye bildirim gönderildi", sözleşme NotificationSent).
/// Randevu satırında tutulmaz: bildirim olaydan sonra işlenir ve randevunun sürümünü (xmin) değiştirmemelidir; yoksa bildirime
/// tıklayıp talebi açan kullanıcı "Onayla"da 412 alırdı. Randevu başına tektir (A13'te yeniden bildirim ilk anı değiştirmez).
/// </summary>
internal sealed class AppointmentStaffNotification
{
    private AppointmentStaffNotification()
    {
    }

    public Guid BrandId { get; private set; }

    public Guid AppointmentId { get; private set; }

    public Instant NotifiedUtc { get; private set; }

    public static AppointmentStaffNotification Record(Guid brandId, Guid appointmentId, Instant notifiedUtc) =>
        new() { BrandId = brandId, AppointmentId = appointmentId, NotifiedUtc = notifiedUtc };
}
