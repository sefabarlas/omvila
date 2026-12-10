namespace Omvila.Infrastructure.Sms;

/// <summary>
/// appsettings "Sms:Providers:verimor" (T-03). Değerler depoya girmez; ortamdan gelir:
/// <c>Sms__Providers__verimor__Username</c>, <c>__Password</c> (OİM'deki API parolası, giriş parolası değil) ve
/// <c>__WebhookSecret</c> (OİM → Entegrasyonlar → SMS Webhook → HMAC gizli anahtarı).
/// </summary>
public sealed class VerimorSmsProviderOptions
{
    public const string Section = "Sms:Providers:verimor";

    public string Username { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    public string WebhookSecret { get; set; } = string.Empty;

    internal bool IsValid() =>
        !string.IsNullOrWhiteSpace(Username) && !string.IsNullOrWhiteSpace(Password) && !string.IsNullOrWhiteSpace(WebhookSecret);
}
