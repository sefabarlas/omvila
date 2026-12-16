namespace Omvila.Infrastructure.Sms;

/// <summary>
/// appsettings "Sms:Providers:mutlucell" (T-03). Değerler depoya girmez; ortamdan gelir:
/// <c>Sms__Providers__mutlucell__Username</c> ve <c>__Password</c> (oluşturulmuşsa e-postayla gelen API anahtarı, giriş parolası değil).
/// Teslim raporu web kancası yok: gizli anahtar istenmez.
/// </summary>
public sealed class MutlucellSmsProviderOptions
{
    public const string Section = "Sms:Providers:mutlucell";

    public string Username { get; set; } = string.Empty;

    public string Password { get; set; } = string.Empty;

    internal bool IsValid() => !string.IsNullOrWhiteSpace(Username) && !string.IsNullOrWhiteSpace(Password);
}
