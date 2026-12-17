using System.Globalization;
using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Text.RegularExpressions;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using NodaTime.Text;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Verimor WhatsApp adaptörü (T-176): hizmet şablonu <c>POST /v1/messages/utility</c>, doğrulama kodu
/// <c>POST /v1/messages/otp</c>; kimlik <c>X-API-Key</c> başlığında. 202 mesajın kuyruğa alındığını söyler, teslim durumu
/// dönen <c>id</c> ile <c>GET /v1/messages</c> listesinden okunur (sayfa başına 100 mesaj, yeniden eskiye): mesaj başına istek
/// atılmaz, çünkü IP başına dakikada 60 istek gönderimle ortaktır; her istek <see cref="WhatsAppRequestBudget"/>'ten geçer, bütçe
/// doluysa veya sağlayıcı 429 dönerse gönderim <see cref="WhatsAppSendStatus.Throttled"/> olur. 422 (parametre sayısı, numara) kalıcı
/// redtir; 401, 403, 5xx ve ağ hatası yapılandırma düzelince veya bekleyince geçer, yeniden denenir. Telefon, değişkenler, anahtar ve sağlayıcının serbest hata
/// metni günlüğe yazılmaz; metnin başındaki Meta hata kodu (<c>[132000]</c>) yazılır.
/// </summary>
internal sealed partial class VerimorWhatsAppSender(
    IHttpClientFactory httpFactory,
    IOptions<VerimorWhatsAppProviderOptions> options,
    WhatsAppRequestBudget budget,
    ILogger<VerimorWhatsAppSender> logger) : IWhatsAppSender
{
    /// <summary>Bütçe dolduğu için istek gönderilmedi.</summary>
    public const string ThrottledReason = "whatsapp_throttled";

    public const string HttpClientName = "verimor-whatsapp";

    public const string BaseUrl = "https://wapi.verimor.com.tr";

    public const string ApiKeyHeader = "X-API-Key";

    // Verimor'un önündeki Cloudflare Accept başlığı olmayan isteği HTML "Attention Required" 403'üyle engeller; HttpClient bu başlığı
    // kendiliğinden göndermez (canlı denemede, 17.12.2026).
    private static readonly MediaTypeWithQualityHeaderValue JsonAccept = new("application/json");

    private const string Language = "tr";

    public const int StatusPageSize = 100;

    // Bir sorguda en çok 5 sayfa (500 mesaj): hız sınırının çoğu gönderime kalır. Daha eskiler yeni mesajlar kapandıkça okunur.
    public const int MaxStatusPages = 5;

    // Sağlayıcının saati bizimkinden geri olabilir.
    private static readonly Duration ClockSkew = Duration.FromMinutes(5);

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
        if (!budget.TryTake())
        {
            return new WhatsAppSendResult(WhatsAppSendStatus.Throttled, FailureReason: ThrottledReason);
        }

        try
        {
            var http = httpFactory.CreateClient(HttpClientName);
            using var request = new HttpRequestMessage(HttpMethod.Post, BaseUrl + (message.IsOneTimeCode ? "/v1/messages/otp" : "/v1/messages/utility"));
            request.Headers.Add(ApiKeyHeader, options.Value.ApiKey);
            request.Headers.Accept.Add(JsonAccept);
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
                response.StatusCode switch
                {
                    HttpStatusCode.UnprocessableEntity => WhatsAppSendStatus.Rejected,
                    HttpStatusCode.TooManyRequests => WhatsAppSendStatus.Throttled,
                    _ => WhatsAppSendStatus.Failed,
                },
                FailureReason: code is null ? $"whatsapp_{status}" : $"whatsapp_{status}_{code}");
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogRejected(logger, 0, "unreachable");
            return new WhatsAppSendResult(WhatsAppSendStatus.Failed, FailureReason: "whatsapp_unreachable");
        }
    }

    public async Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(messageIds);
        var wanted = messageIds.ToHashSet(StringComparer.OrdinalIgnoreCase);
        var found = new Dictionary<string, WhatsAppDelivery>(StringComparer.OrdinalIgnoreCase);
        var from = Uri.EscapeDataString(InstantPattern.General.Format(since - ClockSkew));
        for (var page = 0; page < MaxStatusPages && found.Count < wanted.Count; page++)
        {
            var url = string.Create(
                CultureInfo.InvariantCulture, $"{BaseUrl}/v1/messages?since={from}&limit={StatusPageSize}&offset={page * StatusPageSize}");
            if (await StatusPageAsync(url, ct) is not { Data: { } data })
            {
                break;
            }

            foreach (var item in data.Where(item => item.Id is not null && wanted.Contains(item.Id)))
            {
                found[item.Id!] = Delivery(item);
            }

            if (data.Count < StatusPageSize)
            {
                break;
            }
        }

        return found;
    }

    private async Task<StatusPage?> StatusPageAsync(string url, CancellationToken ct)
    {
        // Bütçe doluysa sorgu sonraki tura kalır; gönderim önceliklidir.
        if (!budget.TryTake())
        {
            return null;
        }

        try
        {
            var http = httpFactory.CreateClient(HttpClientName);
            using var request = new HttpRequestMessage(HttpMethod.Get, url);
            request.Headers.Add(ApiKeyHeader, options.Value.ApiKey);
            request.Headers.Accept.Add(JsonAccept);
            using var response = await http.SendAsync(request, ct);
            if (!response.IsSuccessStatusCode)
            {
                LogStatusFailed(logger, (int)response.StatusCode);
                return null;
            }

            return JsonSerializer.Deserialize<StatusPage>(await response.Content.ReadAsStringAsync(ct));
        }
        catch (Exception exception) when (exception is HttpRequestException or JsonException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogStatusFailed(logger, 0);
            return null;
        }
    }

    private static WhatsAppDelivery Delivery(StatusItem item) => item.Status switch
    {
        "delivered" or "read" => new WhatsAppDelivery(
            WhatsAppDeliveryStatus.Delivered, item.DeliveredAt is { } at ? Instant.FromDateTimeOffset(at) : null),
        "failed" => new WhatsAppDelivery(
            WhatsAppDeliveryStatus.Failed,
            FailureReason: MetaErrorCode().Match(item.ErrorMessage ?? string.Empty) is { Success: true } match
                ? $"{WhatsAppDelivery.UndeliveredReason}_{match.Groups["code"].Value}"
                : WhatsAppDelivery.UndeliveredReason),
        _ => new WhatsAppDelivery(WhatsAppDeliveryStatus.Pending),
    };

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

    [LoggerMessage(Level = LogLevel.Warning, Message = "[Verimor WhatsApp] teslim durumu okunamadı: HTTP {Status}")]
    private static partial void LogStatusFailed(ILogger logger, int status);

    private sealed record StatusPage([property: JsonPropertyName("data")] IReadOnlyList<StatusItem>? Data);

    private sealed record StatusItem(
        [property: JsonPropertyName("id")] string? Id,
        [property: JsonPropertyName("status")] string? Status,
        [property: JsonPropertyName("error_message")] string? ErrorMessage,
        [property: JsonPropertyName("delivered_at")] DateTimeOffset? DeliveredAt);

    private sealed record SendRequest(
        [property: JsonPropertyName("to")] string To,
        [property: JsonPropertyName("template_name")] string TemplateName,
        [property: JsonPropertyName("language")] string Language,
        [property: JsonPropertyName("parameters"), JsonIgnore(Condition = JsonIgnoreCondition.WhenWritingNull)] IReadOnlyList<string>? Parameters);

    private sealed record SendResponse([property: JsonPropertyName("id")] string? Id);
}
