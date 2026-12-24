namespace Omvila.Modules.Notifications.Domain;

/// <summary>İletilemeyen mesajın platform panelindeki nedeni ve kanalı (sözleşme AdminUndeliveredMessageGroup; dilim-12 KK6).</summary>
internal static class UndeliveredReason
{
    public const string InsufficientCredits = "InsufficientCredits";
    public const string InvalidNumber = "InvalidNumber";
    public const string Undelivered = "Undelivered";
    public const string ProviderError = "ProviderError";
    public const string Other = "Other";

    /// <summary>Markanın kontörü yetmediğinde satıra yazılan kod; sağlayıcının benzer adlı kodu OMVILA hesabınındır.</summary>
    public const string CreditsCode = "insufficient_credits";

    private const string WhatsAppPrefix = "whatsapp_";

    private const string WhatsAppUndelivered = "whatsapp_undelivered";

    public static string Classify(string? code) => code switch
    {
        null => Other,
        CreditsCode => InsufficientCredits,
        "verimor_invalid_destination_address" or "verimor_missing_destination_address" => InvalidNumber,
        "undelivered" or "mutlucell_failed" or "mutlucell_timeout" or "verimor_not_delivered" or "verimor_expired" or "verimor_rejected"
            or "verimor_blacklisted_destination_address" => Undelivered,
        _ when code.StartsWith(WhatsAppUndelivered, StringComparison.Ordinal) => Undelivered,
        // Metni üretemedik veya kanal kapalıydı: sağlayıcıya hiç gidilmedi.
        "render_failed" or "sms_disabled" or "mutlucell_invalid_text" => Other,
        _ => ProviderError,
    };

    /// <summary>
    /// Mesajın takıldığı kanal. Gönderilemeyen satırda <paramref name="channelUsed"/> boştur; kanal hata kodundan ve plandan bulunur.
    /// Kontör, plandaki ilk ücretli kanalda (WhatsApp varsa o) yetmemiştir.
    /// </summary>
    public static string Channel(string? channelUsed, string? code, bool hasWhatsApp, bool hasSms, bool hasEmail)
    {
        if (channelUsed is not null)
        {
            return channelUsed;
        }

        if (code is not null
            && (code.StartsWith(WhatsAppPrefix, StringComparison.Ordinal) || (hasWhatsApp && string.Equals(code, CreditsCode, StringComparison.Ordinal))))
        {
            return NotificationMessage.WhatsAppChannel;
        }

        return hasSms ? NotificationMessage.SmsChannel : hasEmail ? NotificationMessage.EmailChannel : NotificationMessage.PushChannel;
    }
}
