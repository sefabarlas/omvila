using NodaTime;

namespace Omvila.Modules.Notifications.Domain;

/// <summary>
/// Sıklığı sınırlı işletme e-postasının gönderim damgası (marka × olay × gün; T-144). Aynı gün için ikinci satır yazılamaz;
/// <see cref="OwnerEmailOnce"/> bununla e-postayı bir kez gönderir.
/// </summary>
internal sealed class OwnerEmailSend
{
    private OwnerEmailSend()
    {
    }

    public Guid BrandId { get; private set; }

    public string EventCode { get; private set; } = string.Empty;

    /// <summary>Gönderim günü (OMVILA takvimi, Europe/Istanbul).</summary>
    public LocalDate SentOn { get; private set; }

    public Instant CreatedUtc { get; private set; }
}
