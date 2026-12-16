using NodaTime;

namespace Omvila.Infrastructure.WhatsApp;

/// <param name="Status">Teslim durumu.</param>
/// <param name="DeliveredUtc">Sağlayıcının bildirdiği teslim anı; yoksa boş.</param>
/// <param name="FailureReason">Kısa hata kodu (kişisel veri içermez).</param>
public sealed record WhatsAppDelivery(WhatsAppDeliveryStatus Status, Instant? DeliveredUtc = null, string? FailureReason = null);
