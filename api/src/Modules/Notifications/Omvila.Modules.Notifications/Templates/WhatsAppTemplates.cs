using System.Globalization;
using System.Text.RegularExpressions;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// Meta onaylı WhatsApp şablonları (bildirimler.md § WhatsApp şablonları). Ad, değişken sırası ve metin Verimor
/// panelindekiyle birebir aynı olmalıdır: metin değişirse önce şablon yeniden onaylanır. Sağlayıcıya yalnız ad ve değişkenler
/// gider; buradaki metin bildirim kaydı ve sahte sağlayıcı içindir. Değişkenler SMS ile aynı değerlerden üretilir.
/// Şablonu olmayan olay (değerlendirme daveti, sıra yaklaştı, personel daveti, elle gönderilen SMS) WhatsApp'a gitmez.
/// </summary>
internal static partial class WhatsAppTemplates
{
    private const string Footer = "\n\nBu mesaj işletme adına OMVILA ile gönderilmiştir.";

    // Meta boş değişkeni reddeder.
    private const string EmptyParameter = "-";

    private const int RegexTimeoutMilliseconds = 1000;

    private static readonly Template Confirmed = new(
        "randevu_onaylandi",
        "Randevunuz onaylandı.\n\nİşletme: {{1}}\nTarih: {{2}}\nHizmet: {{3}}\n\nDeğişiklik ve iptal: https://r.omvila.com.tr/r/{{4}}\n\nGörüşmek üzere.",
        ["{salon}", "{tarih} {saat}", "{hizmet} ({personel})", "{bağlantı}"]);

    private static readonly Template ConfirmedWithoutStaff = Confirmed with
    {
        Parameters = ["{salon}", "{tarih} {saat}", "{hizmet}", "{bağlantı}"],
    };

    private static readonly Template RequestCancelled = new(
        "talep_iptal",
        "Randevu talebiniz iptal edildi.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nBaşka bir saat seçmek için: https://r.omvila.com.tr/{{3}}\n\nUygun bir saatte sizi bekleriz.",
        ["{salon}", "{tarih} {saat}", "{rezervasyon bağlantısı}"]);

    private static readonly Template Reminder = new(
        "randevu_hatirlatma",
        "Randevu hatırlatması.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nAyrıntı, yol tarifi ve değişiklik: https://r.omvila.com.tr/r/{{3}}\n\nGörüşmek üzere.",
        ["{salon}", "Yarın {saat}", "{bağlantı}"]);

    private static readonly Dictionary<(string EventCode, string? Variant), Template> Templates = new()
    {
        [(NotificationEvents.AppointmentConfirmed, null)] = Confirmed,
        [(NotificationEvents.AppointmentConfirmed, SmsTemplates.WithoutStaffVariant)] = ConfirmedWithoutStaff,
        [(NotificationEvents.AppointmentApproved, null)] = ConfirmedWithoutStaff,
        [(NotificationEvents.AppointmentRequested, null)] = new(
            "randevu_talebi_alindi",
            "Randevu talebiniz alındı.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nTalebinizin durumu: https://r.omvila.com.tr/r/{{3}}\n\nİşletme onaylayınca size haber vereceğiz.",
            ["{salon}", "{tarih} {saat}", "{bağlantı}"]),
        [(NotificationEvents.AppointmentReminder, null)] = Reminder,
        [(NotificationEvents.AppointmentReminder, SmsTemplates.SameDayVariant)] = Reminder with
        {
            Parameters = ["{salon}", "Bugün {saat}", "{bağlantı}"],
        },
        [(NotificationEvents.AppointmentRescheduled, null)] = new(
            "randevu_saati_degisti",
            "Randevunuzun saati değişti.\n\nİşletme: {{1}}\nYeni tarih: {{2}}\n\nAyrıntı: https://r.omvila.com.tr/r/{{3}}\n\nYeni saat size uymuyorsa bu bağlantıdan değiştirebilir veya iptal edebilirsiniz.",
            ["{salon}", "{yeni tarih} {saat}", "{bağlantı}"]),
        [(NotificationEvents.AppointmentCancelledBySalon, null)] = new(
            "randevu_iptal_edildi",
            "İşletme randevunuzu iptal etti.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nBaşka bir saat seçmek için: https://r.omvila.com.tr/{{3}}\n\nSorunuz varsa işletmeyle iletişime geçin.",
            ["{salon}", "{tarih} {saat}", "{rezervasyon bağlantısı}"]),
        [(NotificationEvents.AppointmentCancelledBySalon, SmsTemplates.DepositReceivedVariant)] = new(
            "randevu_iptal_kapora_iadesi",
            "İşletme randevunuzu iptal etti.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nBaşka bir saat seçmek için: https://r.omvila.com.tr/{{3}}\n\nKaporanızın iadesi için işletme sizinle iletişime geçecek.",
            ["{salon}", "{tarih} {saat}", "{rezervasyon bağlantısı}"]),
        [(NotificationEvents.AppointmentDeclined, null)] = RequestCancelled,
        [(NotificationEvents.AppointmentApprovalExpired, null)] = RequestCancelled,
        [(NotificationEvents.WaitlistOffer, null)] = new(
            "bekleme_yer_acildi",
            "Bekleme listesindeki talebiniz için yer açıldı.\n\nİşletme: {{1}}\nTarih: {{2}}\n\nRandevuyu {{3}} dakika içinde bu bağlantıdan onaylayabilirsiniz: https://r.omvila.com.tr/b/{{4}}\n\nSüre dolarsa talebiniz bekleme listesinde kalır.",
            ["{salon}", "{tarih} {saat}", "{dakika}", "{b bağlantısı}"]),
        [(NotificationEvents.DepositAwaiting, null)] = new(
            "kapora_bekleniyor",
            "Randevunuz için kapora bekleniyor.\n\nİşletme: {{1}}\nTarih: {{2}}\nTutar: {{3}} TL\nGönderim süresi: {{4}}\n\nIBAN: {{5}}\nAlıcı: {{6}}\nAçıklama: {{7}}\n\nHavaleyi yaptıysanız buradan bildirin: https://r.omvila.com.tr/r/{{8}}\n\nKapora işletmenin hesabına gider; işletme onaylayınca randevunuz kesinleşir.",
            ["{salon}", "{tarih} {saat}", "{tutar}", "{süre}", "{iban}", "{alıcı}", "{kod}", "{bağlantı}"]),
        [(NotificationEvents.DepositReceived, null)] = new(
            "kapora_alindi",
            "Kaporanız alındı, randevunuz kesinleşti.\n\nİşletme: {{1}}\nTarih: {{2}}\nTutar: {{3}} TL\n\nAyrıntı: https://r.omvila.com.tr/r/{{4}}\n\nGörüşmek üzere.",
            ["{salon}", "{tarih} {saat}", "{tutar}", "{bağlantı}"]),
        [(NotificationEvents.DepositNotReceived, null)] = new(
            "kapora_gelmedi_iptal",
            "Randevunuz iptal edildi.\n\nİşletme: {{1}}\nTarih: {{2}}\n\n{{3}} TL kapora süresi içinde gelmediği için randevu iptal edildi. Havale yaptıysanız işletmeyi arayın.",
            ["{salon}", "{tarih} {saat}", "{tutar}"]),

        // Authentication şablonu: alt bilgisi "OMVILA" değil geçerlilik süresidir (OtpTtlSeconds 180 = 3 dakika; süre değişirse
        // şablon yeniden onaya gider).
        [(NotificationEvents.OtpCode, null)] = new(
            "giris_kodu",
            "Doğrulama kodunuz: *{{1}}*. Güvenliğiniz için bu kodu paylaşmayın.\n\nSüresi 3 dakika sonra doluyor.",
            ["{kod}"],
            IsOneTimeCode: true),
    };

    /// <summary>Tanımlı (olay kodu, çeşit) çiftleri.</summary>
    public static IReadOnlyCollection<(string EventCode, string? Variant)> Keys => Templates.Keys;

    public static bool Has(string eventCode, string? variant) => Templates.ContainsKey((eventCode, variant));

    /// <summary>Şablon yoksa veya kuyruktaki satırda bir değişken eksikse null: mesaj sıradaki kanala geçer.</summary>
    public static WhatsAppMessage? TryRender(
        string eventCode, IReadOnlyDictionary<string, string> values, string? variant, string phoneE164)
    {
        ArgumentNullException.ThrowIfNull(values);
        if (!Templates.TryGetValue((eventCode, variant), out var template))
        {
            return null;
        }

        var parameters = new List<string>(template.Parameters.Length);
        var body = template.Body;
        for (var i = 0; i < template.Parameters.Length; i++)
        {
            var missing = false;
            var value = Placeholder().Replace(template.Parameters[i], match =>
            {
                if (values.TryGetValue(match.Groups["name"].Value, out var found))
                {
                    return found;
                }

                missing = true;
                return string.Empty;
            });
            if (missing)
            {
                return null;
            }

            value = Clean(value);
            var slot = "{{" + (i + 1).ToString(CultureInfo.InvariantCulture) + "}}";
            if (template.Parameters[i].EndsWith("bağlantı}", StringComparison.Ordinal) || template.Parameters[i].EndsWith("bağlantısı}", StringComparison.Ordinal))
            {
                // Şablonda adres sabittir, yalnız son parça (kod veya salon adresi) değişkendir.
                var code = value[(value.LastIndexOf('/') + 1)..];
                body = FixedLink().Replace(body, match => match.Value.EndsWith(slot, StringComparison.Ordinal) ? value : match.Value);
                value = code;
            }

            body = body.Replace(slot, value, StringComparison.Ordinal);
            parameters.Add(value);
        }

        return new WhatsAppMessage(phoneE164, template.Name, parameters, template.IsOneTimeCode ? body : body + Footer, template.IsOneTimeCode);
    }

    // Meta değişkende satır sonu, sekme ve art arda boşluk kabul etmez.
    private static string Clean(string value)
    {
        var text = string.Join(' ', value.Split((char[]?)null, StringSplitOptions.RemoveEmptyEntries));
        return text.Length == 0 ? EmptyParameter : text;
    }

    [GeneratedRegex(@"\{(?<name>[^{}]+)\}", RegexOptions.ExplicitCapture, RegexTimeoutMilliseconds)]
    private static partial Regex Placeholder();

    [GeneratedRegex(@"https://r\.omvila\.com\.tr/\S*\{\{\d\}\}", RegexOptions.ExplicitCapture, RegexTimeoutMilliseconds)]
    private static partial Regex FixedLink();

    /// <param name="Name">Verimor'daki şablon adı.</param>
    /// <param name="Body">Onaylı gövde; değişkenler <c>{{1}}</c>…</param>
    /// <param name="Parameters">Değişkenlerin SMS değerlerinden kurulumu, sırayla.</param>
    /// <param name="IsOneTimeCode">Authentication şablonu.</param>
    private sealed record Template(string Name, string Body, string[] Parameters, bool IsOneTimeCode = false);
}
