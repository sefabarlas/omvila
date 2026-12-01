using NodaTime;

namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>Sözleşme CustomerSmsSendResult.</summary>
/// <param name="Template">Şablon.</param>
/// <param name="AppointmentId">Mesajın ait olduğu randevu.</param>
/// <param name="DeferredUntilUtc">Sessiz saat nedeniyle gönderileceği an; hemen gidiyorsa yazılmaz.</param>
internal sealed record CustomerSmsSendResult(string Template, Guid AppointmentId, Instant? DeferredUntilUtc = null);
