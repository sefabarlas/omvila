using System.Collections.Frozen;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.Options;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Verimor SMS Webhook teslim raporu (T-03). İmza: <c>X-Verimor-Signature: sha256=&lt;hex&gt;</c> = HMAC-SHA256(gizli, ham gövde),
/// sabit zamanlı karşılaştırılır; gizli boşsa her istek reddedilir. Gövde en çok 100 kayıtlı JSON dizisidir. Yalnız
/// <c>type=outbound</c> ve bizim verdiğimiz <c>message_custom_id</c>'li kayıtlar okunur; gelen SMS (<c>inbound</c>), ara
/// durumlar (SENDING, WAITING, SENT) ve tanınmayan durumlar atlanır. DELIVERED teslim edildi; diğer son durumlar teslim
/// edilemedi (neden <c>verimor_&lt;durum&gt;</c>). Sağlayıcı zaman damgası imzalamaz; tekrar oynatma, her denemenin yeni mesaj
/// kimliği almasıyla ve raporun yalnız teslim edilmemiş Sent satıra uygulanmasıyla etkisizdir (a3 madde 18).
/// </summary>
public sealed class VerimorSmsDeliveryReportVerifier(IOptions<VerimorSmsProviderOptions> options) : ISmsDeliveryReportVerifier
{
    /// <summary>Webhook yolundaki sağlayıcı kodu.</summary>
    public const string ProviderCode = "verimor";

    public const string SignatureHeader = "X-Verimor-Signature";

    private const string SignaturePrefix = "sha256=";

    private const int Sha256HexLength = 64;

    private const string Delivered = "DELIVERED";

    private static readonly FrozenSet<string> FinalFailures = FrozenSet.Create(
        StringComparer.Ordinal,
        "NOT_DELIVERED",
        "EXPIRED",
        "REJECTED",
        "DOUBLE_SEND_ERROR",
        "BLACKLISTED_DESTINATION_ADDRESS",
        "NOT_ALLOWED_BY_IYS",
        "INVALID_DESTINATION_ADDRESS",
        "MISSING_TARIFF",
        "ROUTE_NOT_AVAILABLE",
        "NETWORK_NOTCOVERED",
        "SEND_ERROR",
        "INTERNATIONAL_DENIED",
        "FORBIDDEN_MESSAGE");

    public SmsDeliveryReportVerification Verify(IHeaderDictionary headers, ReadOnlySpan<byte> body)
    {
        ArgumentNullException.ThrowIfNull(headers);
        var secret = options.Value.WebhookSecret;
        if (string.IsNullOrEmpty(secret) || !TryReadSignature(headers, out var signature))
        {
            return SmsDeliveryReportVerification.Unauthorized;
        }

        var expected = HMACSHA256.HashData(Encoding.UTF8.GetBytes(secret), body);
        if (!CryptographicOperations.FixedTimeEquals(expected, signature))
        {
            return SmsDeliveryReportVerification.Unauthorized;
        }

        try
        {
            using var document = JsonDocument.Parse(body.ToArray());
            return Parse(document.RootElement);
        }
        catch (JsonException)
        {
            return SmsDeliveryReportVerification.Malformed;
        }
    }

    /// <summary>İmza başlığının değeri (testler için).</summary>
    /// <param name="secret">Gizli.</param>
    /// <param name="body">Ham gövde.</param>
    public static string Sign(string secret, ReadOnlySpan<byte> body)
    {
        ArgumentNullException.ThrowIfNull(secret);
        return SignaturePrefix + Convert.ToHexStringLower(HMACSHA256.HashData(Encoding.UTF8.GetBytes(secret), body));
    }

    private static SmsDeliveryReportVerification Parse(JsonElement root)
    {
        if (root.ValueKind != JsonValueKind.Array)
        {
            return SmsDeliveryReportVerification.Malformed;
        }

        var reports = new List<SmsDeliveryReport>();
        foreach (var item in root.EnumerateArray())
        {
            if (item.ValueKind != JsonValueKind.Object)
            {
                return SmsDeliveryReportVerification.Malformed;
            }

            if (!string.Equals(ReadString(item, "type"), "outbound", StringComparison.Ordinal)
                || ReadString(item, "message_custom_id") is not { Length: > 0 } messageId
                || ReadString(item, "status") is not { } status)
            {
                continue;
            }

            if (string.Equals(status, Delivered, StringComparison.Ordinal))
            {
                reports.Add(new SmsDeliveryReport(messageId, Delivered: true, null));
            }
            else if (FinalFailures.Contains(status))
            {
                reports.Add(new SmsDeliveryReport(messageId, Delivered: false, $"verimor_{status.ToLowerInvariant()}"));
            }
        }

        return SmsDeliveryReportVerification.Valid(reports);
    }

    private static string? ReadString(JsonElement item, string name) =>
        item.TryGetProperty(name, out var value) && value.ValueKind == JsonValueKind.String ? value.GetString() : null;

    private static bool TryReadSignature(IHeaderDictionary headers, out byte[] signature)
    {
        signature = [];
        var value = headers[SignatureHeader].ToString();
        if (!value.StartsWith(SignaturePrefix, StringComparison.Ordinal))
        {
            return false;
        }

        var hex = value[SignaturePrefix.Length..];
        if (hex.Length != Sha256HexLength || !hex.All(char.IsAsciiHexDigit))
        {
            return false;
        }

        signature = Convert.FromHexString(hex);
        return true;
    }
}
