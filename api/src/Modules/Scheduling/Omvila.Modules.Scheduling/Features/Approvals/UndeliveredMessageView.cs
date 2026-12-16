namespace Omvila.Modules.Scheduling.Features.Approvals;

/// <summary>Sözleşme UndeliveredMessage.</summary>
/// <param name="EventCode">Ulaşmayan mesajın olay kodu.</param>
/// <param name="AutoCancelDisabled">Kapora isteği ulaşmadı: "Otomatik iptal: Kapalı".</param>
internal sealed record UndeliveredMessageView(string EventCode, bool AutoCancelDisabled);
