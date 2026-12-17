using System.Text.Json.Serialization;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Sms;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Sözleşme MessageChannels: platformda açık mesaj kanalları (T-177). İstemci metinleri ("WhatsApp'tan", "ulaşmazsa SMS ile")
/// buna göre yazılır; değer sağlayıcı ayarlarından gelir (<c>WhatsApp:Provider</c>, <c>Sms:Provider</c>).
/// </summary>
public sealed class MessageChannels(IOptions<WhatsAppOptions> whatsApp, IOptions<SmsOptions> sms)
{
    /// <summary>
    /// Deneme sırasında (izin listesi dolu, T-177) müşterilerin çoğuna mesaj SMS'ten gider; metinler SMS açıksa SMS'i anlatır.
    /// </summary>
    public bool WhatsAppEnabled => whatsApp.Value.IsEnabled && (!whatsApp.Value.RestrictsRecipients || !SmsEnabled);

    public bool SmsEnabled => sms.Value.IsEnabled;

    /// <summary>Doğrulama kodunun ilk deneneceği kanal (sözleşme MessageChannel).</summary>
    [JsonIgnore]
    public string CodeChannel => WhatsAppEnabled ? "WhatsApp" : "Sms";

    /// <summary>Kod WhatsApp'tan gönderilemezse SMS denenir.</summary>
    [JsonIgnore]
    public bool CodeSmsFallback => WhatsAppEnabled && SmsEnabled;
}
