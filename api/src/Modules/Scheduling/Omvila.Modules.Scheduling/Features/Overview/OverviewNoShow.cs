using NodaTime;

namespace Omvila.Modules.Scheduling.Features.Overview;

/// <summary>"Ece Koç gelmedi olarak işaretlendi · 12:30 randevusu · Geldiyse geri al" (sözleşme OverviewNoShow).</summary>
/// <param name="AppointmentId">Randevu.</param>
/// <param name="StartUtc">Randevu başlangıcı.</param>
/// <param name="CustomerName">Müşteri adı.</param>
/// <param name="Version">Randevunun ETag'i; "Geldiyse geri al" If-Match olarak gönderir.</param>
internal sealed record OverviewNoShow(Guid AppointmentId, Instant StartUtc, string CustomerName, string Version);
