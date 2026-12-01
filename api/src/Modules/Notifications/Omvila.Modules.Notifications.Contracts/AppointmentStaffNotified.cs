using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Onay bekleyen talep için işletmeye bildirim yazıldı (<c>staff.approval_needed</c>: bildirim paneli kaydı ve push kuyruğu).
/// Scheduling randevu geçmişine "İşletmeye bildirim gönderildi" (sözleşme AppointmentHistoryEntry NotificationSent) olarak işler.
/// </summary>
/// <param name="BrandId">Marka.</param>
/// <param name="AppointmentId">Randevu.</param>
/// <param name="NotifiedUtc">Bildirimin yazıldığı an.</param>
public sealed record AppointmentStaffNotified(Guid BrandId, Guid AppointmentId, Instant NotifiedUtc) : IIntegrationEvent;
