using System.Collections.Frozen;
using System.Net.Http.Headers;
using System.Text.Json;
using System.Text.Json.Serialization;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Verimor SMS adaptörü (T-03): <c>POST /v2/send.json</c>, kimlik gövdede (kullanıcı adı + API parolası; sunucu IP'si OİM'de
/// izinli olmalı). Yanıt yalnız kampanya kimliği döner; mesaj kimliğini biz üretiriz (<c>messages[].id</c>, UUID v7) ve teslim
/// raporunda <c>message_custom_id</c> olarak geri gelir. Her deneme yeni kimlik alır: eski denemenin raporu yeni denemeye
/// uygulanmaz. Hata gövdesi düz metin hata kodudur. Alıcıya ait kalıcı hatalar (geçersiz numara, yasaklı içerik, uzun mesaj)
/// <see cref="SmsSendResult.IsPermanent"/>; yapılandırma ve bakiye hataları (401, 403, başlık, kontör), 429, 5xx ve ağ hatası
/// geri çekilmeyle yeniden denenir. Telefon, gövde ve parola günlüğe yazılmaz. v1'de yalnız işlem mesajı gider (is_commercial=false).
/// </summary>
internal sealed partial class VerimorSmsSender(
    IHttpClientFactory httpFactory, IOptions<VerimorSmsProviderOptions> options, IIdGenerator ids, ILogger<VerimorSmsSender> logger) : ISmsSender
{
    public const string HttpClientName = "verimor";

    public const string SendUrl = "https://sms.verimor.com.tr/v2/send.json";

    private const int GsmTurkishDataCoding = 1;

    private const int UnicodeDataCoding = 2;

    private const int MaxErrorCodeLength = 64;

    private static readonly FrozenSet<string> PermanentErrors = FrozenSet.Create(
        StringComparer.Ordinal,
        "INVALID_DESTINATION_ADDRESS",
        "MISSING_DESTINATION_ADDRESS",
        "MESSAGE_TOO_LONG",
        "FORBIDDEN_MESSAGE",
        "MISSING_MESSAGE",
        "INVALID_UTF8");

    public async Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(message);
        var verimor = options.Value;
        var messageId = ids.New().ToString("N");
        var payload = new SendRequest(
            verimor.Username,
            verimor.Password,
            message.Sender,
            message.Unicode ? UnicodeDataCoding : GsmTurkishDataCoding,
            IsCommercial: false,
            [new SendItem(message.Body, message.PhoneE164.TrimStart('+'), messageId)]);
        try
        {
            var http = httpFactory.CreateClient(HttpClientName);
            // Gövde baytla gönderilir (Content-Length belli, UTF-8): sağlayıcı parçalı aktarımı ve başka kodlamayı reddedebilir.
            using var content = new ByteArrayContent(JsonSerializer.SerializeToUtf8Bytes(payload));
            content.Headers.ContentType = new MediaTypeHeaderValue("application/json") { CharSet = "utf-8" };
            using var response = await http.PostAsync(SendUrl, content, ct);
            if (response.IsSuccessStatusCode)
            {
                return new SmsSendResult(Succeeded: true, ProviderMessageId: messageId, FailureReason: null);
            }

            var status = (int)response.StatusCode;
            var code = ErrorCode(await response.Content.ReadAsStringAsync(ct));
            LogRejected(logger, status, code ?? "-");
            return new SmsSendResult(
                Succeeded: false,
                ProviderMessageId: null,
                FailureReason: code is null ? $"verimor_{status}" : $"verimor_{code.ToLowerInvariant()}",
                IsPermanent: code is not null && PermanentErrors.Contains(code));
        }
        catch (Exception exception) when (exception is HttpRequestException or TaskCanceledException && !ct.IsCancellationRequested)
        {
            LogRejected(logger, 0, "unreachable");
            return new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: "verimor_unreachable");
        }
    }

    /// <summary>Hata gövdesi büyük harf hata kodu ise onu döner (ör. INSUFFICIENT_CREDITS); başka metin günlüğe ve kayda girmez.</summary>
    private static string? ErrorCode(string body)
    {
        var code = body.Trim();
        return code.Length is > 0 and <= MaxErrorCodeLength && code.All(c => char.IsAsciiLetterUpper(c) || char.IsAsciiDigit(c) || c == '_')
            ? code
            : null;
    }

    [LoggerMessage(Level = LogLevel.Warning, Message = "[Verimor] gönderim reddedildi: HTTP {Status}, kod {Code}")]
    private static partial void LogRejected(ILogger logger, int status, string code);

    private sealed record SendRequest(
        [property: JsonPropertyName("username")] string Username,
        [property: JsonPropertyName("password")] string Password,
        [property: JsonPropertyName("source_addr")] string SourceAddr,
        [property: JsonPropertyName("datacoding")] int DataCoding,
        [property: JsonPropertyName("is_commercial")] bool IsCommercial,
        [property: JsonPropertyName("messages")] IReadOnlyList<SendItem> Messages);

    private sealed record SendItem(
        [property: JsonPropertyName("msg")] string Msg,
        [property: JsonPropertyName("dest")] string Dest,
        [property: JsonPropertyName("id")] string Id);
}
