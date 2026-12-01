using NodaTime;

namespace Omvila.Modules.Scheduling.Features.CustomerSms;

/// <summary>Sözleşme CustomerSmsTemplateOption.</summary>
/// <param name="Template">Şablon (CustomerSmsTemplate).</param>
/// <param name="Available">Seçilebilir mi.</param>
/// <param name="UnavailableReason">Seçilemiyorsa neden (CustomerSmsUnavailableReason).</param>
/// <param name="AppointmentId">Mesajın ait olduğu randevu (uygunsa).</param>
/// <param name="AppointmentStartUtc">Randevunun başlangıcı (uygunsa).</param>
/// <param name="TimeZone">Şubenin saat dilimi (uygunsa).</param>
/// <param name="PreviewText">Gidecek metin (uygunsa; kapora metninde IBAN maskeli).</param>
/// <param name="Credits">Harcanacak kontör (uygunsa).</param>
/// <param name="DeferredUntilUtc">Sessiz saat nedeniyle kaydırılacağı an.</param>
internal sealed record CustomerSmsTemplateOption(
    string Template,
    bool Available,
    string? UnavailableReason = null,
    Guid? AppointmentId = null,
    Instant? AppointmentStartUtc = null,
    string? TimeZone = null,
    string? PreviewText = null,
    int? Credits = null,
    Instant? DeferredUntilUtc = null);
