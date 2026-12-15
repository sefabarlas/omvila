using System.Collections.Frozen;
using System.Globalization;
using System.Net.Http.Headers;
using System.Text;
using System.Xml;
using System.Xml.Linq;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Mutlucell SMS adaptörü (T-03): XML <c>smspack</c> <c>POST /smsgw-ws/sndblkex</c>, kimlik öznitelikte (kullanıcı adı + API
/// anahtarı). Her mesaj kendi paketidir; başarılı yanıt <c>$paketId#kredi</c>, paket kimliği sağlayıcı mesaj kimliğidir (teslim
/// raporu sorgusu bununla eşlenir). Başarısız yanıt sayısal hata kodudur: 20 (XML hatalı) kalıcı, çünkü aynı metin yine
/// reddedilir; başlık (21), kontör (22), kimlik (23), eşzamanlı işlem (24), SMSC durması (25), hesap kapalı (30, 34), HTTP ve
/// ağ hatası geri çekilmeyle yeniden denenir. XML'e yazılamayan karakter içeren metin gönderilmeden kalıcı hatadır. Kodlama
/// kontör hesabıyla aynı: GSM-7 Türkçe → <c>charset="turkish"</c>, değilse <c>unicode</c>. Telefon, gövde ve parola günlüğe yazılmaz.
/// </summary>
internal sealed partial class MutlucellSmsSender(
    IHttpClientFactory httpFactory, IOptions<MutlucellSmsProviderOptions> options, ILogger<MutlucellSmsSender> logger) : ISmsSender
{
    public const string HttpClientName = "mutlucell";

    public const string SendUrl = "https://smsgw.mutlucell.com/smsgw-ws/sndblkex";

    private const string MalformedXml = "20";

    private static readonly FrozenSet<string> KnownErrors = FrozenSet.Create(
        StringComparer.Ordinal, MalformedXml, "21", "22", "23", "24", "25", "30", "34");

    private static readonly XmlWriterSettings WriterSettings = new() { Encoding = new UTF8Encoding(false), CheckCharacters = true };

    public async Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(message);
        if (!TryBuildXml(message, options.Value, out var xml))
        {
            LogRejected(logger, 0, "invalid_text");
            return new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: "mutlucell_invalid_text", IsPermanent: true);
        }

        try
        {
            var http = httpFactory.CreateClient(HttpClientName);
            using var content = new ByteArrayContent(xml);
            content.Headers.ContentType = new MediaTypeHeaderValue("text/xml") { CharSet = "utf-8" };
            using var response = await http.PostAsync(SendUrl, content, ct);
            var status = (int)response.StatusCode;
            if (!response.IsSuccessStatusCode)
            {
                LogRejected(logger, status, "-");
                return new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: $"mutlucell_{status}");
            }

            var body = (await response.Content.ReadAsStringAsync(ct)).Trim();
            if (TryReadPackageId(body) is { } packageId)
            {
                return new SmsSendResult(Succeeded: true, ProviderMessageId: packageId, FailureReason: null);
            }

            var code = KnownErrors.Contains(body) ? body : null;
            LogRejected(logger, status, code ?? "unexpected");
            return new SmsSendResult(
                Succeeded: false,
                ProviderMessageId: null,
                FailureReason: code is null ? "mutlucell_unexpected_response" : $"mutlucell_{code}",
                IsPermanent: string.Equals(code, MalformedXml, StringComparison.Ordinal));
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogRejected(logger, 0, "unreachable");
            return new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: "mutlucell_unreachable");
        }
    }

    private static bool TryBuildXml(SmsMessage message, MutlucellSmsProviderOptions mutlucell, out byte[] xml)
    {
        var document = new XDocument(
            new XDeclaration("1.0", "UTF-8", null),
            new XElement(
                "smspack",
                new XAttribute("ka", mutlucell.Username),
                new XAttribute("pwd", mutlucell.Password),
                new XAttribute("org", message.Sender),
                new XAttribute("charset", message.Unicode ? "unicode" : "turkish"),
                new XElement(
                    "mesaj",
                    new XElement("metin", message.Body),
                    new XElement("nums", message.PhoneE164.TrimStart('+')))));
        try
        {
            using var stream = new MemoryStream();
            using (var writer = XmlWriter.Create(stream, WriterSettings))
            {
                document.Save(writer);
            }

            xml = stream.ToArray();
            return true;
        }
        catch (ArgumentException)
        {
            xml = [];
            return false;
        }
    }

    /// <summary><c>$34672#13.0</c> → <c>34672</c>; başka biçim null.</summary>
    private static string? TryReadPackageId(string body)
    {
        if (!body.StartsWith('$'))
        {
            return null;
        }

        var end = body.IndexOf('#', StringComparison.Ordinal);
        var id = end < 0 ? body[1..] : body[1..end];
        return id.Length > 0 && long.TryParse(id, NumberStyles.None, CultureInfo.InvariantCulture, out _) ? id : null;
    }

    [LoggerMessage(Level = LogLevel.Warning, Message = "[Mutlucell] gönderim reddedildi: HTTP {Status}, kod {Code}")]
    private static partial void LogRejected(ILogger logger, int status, string code);
}
