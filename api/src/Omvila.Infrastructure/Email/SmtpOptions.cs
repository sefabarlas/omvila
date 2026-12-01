namespace Omvila.Infrastructure.Email;

/// <summary>
/// SMTP bağlantısı. Test sunucusunda ve üretimde Zoho Mail (T-05): port 587, STARTTLS (<see cref="EnableSsl"/>), kimlik Zoho posta kutusu ve
/// uygulama parolası. Yerelde Mailpit: kimlik yok, TLS yok (port 1025).
/// </summary>
public sealed class SmtpOptions
{
    /// <summary>Doğrudan TLS portu. .NET'in <c>SmtpClient</c>'ı yalnız STARTTLS bilir; bu port bağlantıda takılır.</summary>
    internal const int ImplicitTlsPort = 465;

    public string Host { get; set; } = string.Empty;

    public int Port { get; set; }

    /// <summary>STARTTLS (doğrudan TLS değil).</summary>
    public bool EnableSsl { get; set; }

    public string? UserName { get; set; }

    /// <summary>Ortamdan (<c>Email__Smtp__Password</c>); depoya girmez.</summary>
    public string? Password { get; set; }

    internal bool IsValid() =>
        !string.IsNullOrWhiteSpace(Host)
        && Port is > 0 and < 65536
        && Port != ImplicitTlsPort
        && (string.IsNullOrEmpty(UserName) || !string.IsNullOrEmpty(Password));
}
