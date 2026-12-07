using System.Text.Json.Serialization;

namespace Omvila.Modules.Identity.Contracts;

/// <summary>Platform geneli OTP SMS bütçesinin penceresi (sureler-ve-ayarlar.md OtpGlobalMaxPerHour / OtpGlobalMaxPerDay; T-167).</summary>
// Outbox yükünde metin: sıra değişse de kayıtlı olay okunur.
[JsonConverter(typeof(JsonStringEnumConverter<OtpBudgetWindow>))]
public enum OtpBudgetWindow
{
    /// <summary>Son 60 dakika.</summary>
    Hour,

    /// <summary>Son 24 saat.</summary>
    Day,
}
