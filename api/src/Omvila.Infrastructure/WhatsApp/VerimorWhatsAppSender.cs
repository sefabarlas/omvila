using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Verimor WhatsApp adaptörü (T-176): hizmet şablonu <c>POST /v1/messages/utility</c>, doğrulama kodu
/// <c>POST /v1/messages/otp</c>; kimlik <c>X-API-Key</c> başlığında. 202 mesajın kuyruğa alındığını söyler, teslim durumu
/// dönen <c>id</c> ile sorgulanır. 422 (parametre sayısı, numara) kalıcı redtir; 401, 403, 429, 5xx ve ağ hatası
/// yapılandırma düzelince veya bekleyince geçer, yeniden denenir. Telefon, değişkenler, anahtar ve sağlayıcının serbest hata
/// metni günlüğe yazılmaz; metnin başındaki Meta hata kodu (<c>[132000]</c>) yazılır.
/// </summary>
internal sealed partial class VerimorWhatsAppSender(
    IHttpClientFactory httpFactory, IOptions<VerimorWhatsAppProviderOptions> options, ILogger<VerimorWhatsAppSender> logger) : IWhatsAppSender
{
    public const string HttpClientName = "verimor-whatsapp";

    public const string BaseUrl = "https://wapi.verimor.com.tr";

    public const string ApiKeyHeader = "X-API-Key";

    private const string Language = "tr";

    // Desen yalnız hata gövdesine uygulanır; zaman aşımı analizör kuralı (MA0009) için üst sınırdır.
    private const int RegexTimeoutMilliseconds = 1000;

    public async Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(message);
        var payload = new SendRequest(
            message.PhoneE164.TrimStart('+'),
            message.TemplateName,
            Language,
            message.Parameters.Count == 0 ? null : message.Parameters);
        try
        {
            var http = httpFactory.CreateClient(HttpClientName);
            using var request = new HttpRequestMessage(HttpMethod.Post, BaseUrl + (message.IsOneTimeCode ? "/v1/messages/otp" : "/v1/messages/utility"));
            request.Headers.Add(ApiKeyHeader, options.Value.ApiKey);
            request.Content = new ByteArrayContent(JsonSerializer.SerializeToUtf8Bytes(payload));
            request.Content.Headers.ContentType = new MediaTypeHeaderValue("application/json") { CharSet = "utf-8" };
            using var response = await http.SendAsync(request, ct);
            var body = await response.Content.ReadAsStringAsync(ct);
            if (response.IsSuccessStatusCode)
            {
                // Kimliksiz kabul: mesaj gitmiş olabilir, yeniden göndermek çift mesaj olur; yalnız durumu izlenemez.
                return new WhatsAppSendResult(WhatsAppSendStatus.Accepted, MessageId(body));
            }

            var status = (int)response.StatusCode;
            var code = MetaErrorCode().Match(body) is { Success: true } match ? match.Groups["code"].Value : null;
            LogRejected(logger, status, code ?? "-");
            return new WhatsAppSendResult(
                response.StatusCode == HttpStatusCode.UnprocessableEntity ? WhatsAppSendStatus.Rejected : WhatsAppSendStatus.Failed,
                FailureReason: code is null ? $"whatsapp_{status}" : $"whatsapp_{status}_{code}");
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogRejected(logger, 0, "unreachable");
            return new WhatsAppSendResult(WhatsAppSendStatus.Failed, FailureReason: "whatsapp_unreachable");
        }
    }

    private static string? MessageId(string body)
    {
        try
        {
            return JsonSerializer.Deserialize<SendResponse>(body)?.Id;
        }
        catch (JsonException)
        {
            return null;
        }
    }

    [GeneratedRegex(@"\[(?<code>\d{3,8})\]", RegexOptions.ExplicitCapture, RegexTimeoutMilliseconds)]
    private static partial Regex MetaErrorCode();

    [LoggerMessage(Level = LogLevel.Warning, Message = "[Verimor WhatsApp] gönderim reddedildi: HTTP {Status}, kod {Code}")]
    private static partial void LogRejected(ILogger logger, int status, string code);

    private sealed record SendRequest(
        [property: JsonPropertyName("to")] string To,
        [property: JsonPropertyName("template_name")] string TemplateName,
        [property: JsonPropertyName("language")] string Language,
        [property: JsonPropertyName("parameters"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] IReadOnlyList<string>? Parameters);

    private sealed record SendResponse([property: JsonPropertyName("id")] string? Id);
}
