using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <param name="Status">Teslim durumu.</param>
/// <param name="DeliveredUtc">Sağlayıcının bildirdiği teslim anı; yoksa boş.</param>
/// <param name="FailureReason">Kısa hata kodu (kişisel veri içermez).</param>
public sealed record WhatsAppDelivery(WhatsAppDeliveryStatus Status, Instant? DeliveredUtc = null, string? FailureReason = null)
{
    /// <summary>Teslim edilemedi hata kodunun öneki; ardından Meta hata kodu gelebilir (<c>whatsapp_undelivered_131026</c>).</summary>
    public const string UndeliveredReason = "whatsapp_undelivered";
}
