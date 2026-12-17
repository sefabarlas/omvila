namespace Omvila.Modules.Identity.Security;

/// <summary>
/// appsettings "Auth:Otp" (sureler-ve-ayarlar.md: OtpLength 6, OtpTtlSeconds 180, OtpResendCooldownSeconds 60,
/// OtpMaxAttempts 5, OtpLockoutMinutes 5, OtpMaxPerPhonePerHour 5, OtpGlobalMaxPerHour 300, OtpGlobalMaxPerDay 3000,
/// OtpGlobalAlertPercent 50). HMAC anahtarı kasadan; depoda yok.
/// </summary>
public sealed class OtpOptions
{
    public const string Section = "Auth:Otp";

    public int Length { get; set; }

    public int TtlSeconds { get; set; }

    public int ResendCooldownSeconds { get; set; }

    public int MaxAttempts { get; set; }

    public int LockoutMinutes { get; set; }

    public int MaxPerPhonePerHour { get; set; }

    /// <summary>IP başına saatlik OTP isteği sınırı (ADR-0007: "ayrıca IP başına sınır"; değer belgede yok, A-01).</summary>
    public int MaxPerIpPerHour { get; set; }

    /// <summary>
    /// Platform genelinde son 60 dakikada SMS'i giden en fazla kod (OMVILA'nın ödediği OTP SMS bütçesi; ürün sahibi kararı
    /// 2026-12-07, T-167). Dolunca telefon sınırıyla aynı 429 rate_limited.
    /// </summary>
    public int GlobalMaxPerHour { get; set; }

    /// <summary>Platform genelinde son 24 saatte SMS'i giden en fazla kod (T-167).</summary>
    public int GlobalMaxPerDay { get; set; }

    /// <summary>Saatlik veya günlük bütçenin bu yüzdesine ulaşınca alarm (T-167); bütçe dolunca ayrıca alarm.</summary>
    public int GlobalAlertPercent { get; set; }

    /// <summary>Base64, en az 32 bayt. Development'ta yoksa geçici anahtar üretilir.</summary>
    public string HmacKey { get; set; } = string.Empty;

    /// <summary>
    /// İnceleme girişi (D2, docs/mimari/magaza-yayini.md § 5.1): App Store ve Play incelemecisinin kullandığı numaralar,
    /// virgülle ayrılmış. Bu numaralarda kod <see cref="ReviewCode"/>'dur ve mesaj gitmez; platform girişi hariç. Boşsa kapalı.
    /// Ortam değişkeni Auth__Otp__ReviewPhones; gerçek bir kişiye ait numara yazılmaz.
    /// </summary>
    public string ReviewPhones { get; set; } = string.Empty;

    /// <summary>İnceleme numaralarının sabit kodu (Auth__Otp__ReviewCode, kasadan); <see cref="Length"/> haneli.</summary>
    public string ReviewCode { get; set; } = string.Empty;

    /// <summary>İnceleme numaraları E.164 olarak; ayar geçersizse boş (açılış <see cref="IdentitySecrets.OtpReviewError"/> ile durur).</summary>
    internal IReadOnlySet<string> ReviewPhoneSet()
    {
        var phones = new HashSet<string>(StringComparer.Ordinal);
        foreach (var part in ReviewPhones.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
        {
            if (!Omvila.SharedKernel.PhoneNumber.TryParse(part, out var phone))
            {
                return new HashSet<string>(StringComparer.Ordinal);
            }

            phones.Add(phone.E164);
        }

        return phones;
    }

    internal bool IsValid() =>
        Length is >= 4 and <= 8 && TtlSeconds > 0 && ResendCooldownSeconds > 0 && MaxAttempts > 0 && LockoutMinutes > 0 && MaxPerPhonePerHour > 0 && MaxPerIpPerHour > 0
        && GlobalMaxPerHour > 0 && GlobalMaxPerDay >= GlobalMaxPerHour && GlobalAlertPercent is > 0 and < 100;
}
