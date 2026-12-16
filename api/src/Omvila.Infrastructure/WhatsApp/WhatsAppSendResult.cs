namespace Omvila.Infrastructure.WhatsApp;

/// <param name="Status">Sonuç.</param>
/// <param name="ProviderMessageId">Sağlayıcının mesaj kimliği; teslim durumu bununla sorgulanır.</param>
/// <param name="FailureReason">Kısa hata kodu (kişisel veri içermez).</param>
public sealed record WhatsAppSendResult(WhatsAppSendStatus Status, string? ProviderMessageId = null, string? FailureReason = null);
