using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Bildirim kuyruğuna zamanlanmış e-posta satırı (T-150): randevu hatırlatma e-postası SMS hatırlatmasıyla aynı yoldan planlanır ve
/// düşer (<see cref="INotificationOutbox.CancelPendingAsync"/>). Değerler şablonun girdisidir; alıcı adresi <c>eposta</c> değeridir.
/// </summary>
/// <param name="EventCode">Olay (ör. appointment.reminder.email).</param>
/// <param name="BrandId">Marka.</param>
/// <param name="Values">Şablon değerleri.</param>
/// <param name="ScheduledUtc">Gönderim anı.</param>
/// <param name="Reference">Bağlı kayıt (randevu).</param>
public sealed record EmailNotification(string EventCode, Guid BrandId, IReadOnlyDictionary<string, string> Values, Instant ScheduledUtc, NotificationReference Reference);
