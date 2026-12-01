namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>Sözleşme CustomerSmsSendRequest ("SMS'i gönder" gövdesi).</summary>
/// <param name="Template">Şablon (CustomerSmsTemplate metni).</param>
/// <param name="AppointmentId">Randevu; verilmezse en yakın uygun randevu.</param>
internal sealed record CustomerSmsSendRequest(string? Template, Guid? AppointmentId);
