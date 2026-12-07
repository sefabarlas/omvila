using System.Text.Json.Serialization;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>Alarm düzeyi: uyarı eşiği (OtpGlobalAlertPercent) veya bütçenin dolması.</summary>
// Outbox yükünde metin: sıra değişse de kayıtlı olay okunur.
[JsonConverter(typeof(JsonStringEnumConverter<OtpBudgetLevel>))]
public enum OtpBudgetLevel
{
    /// <summary>Uyarı eşiğine ulaşıldı.</summary>
    Alert,

    /// <summary>Bütçe doldu; yeni kod istekleri 429 alır.</summary>
    Limit,
}
