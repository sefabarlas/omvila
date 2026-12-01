using Omvila.Infrastructure.Email;

namespace Omvila.Infrastructure.Tests;

// Kural: e-posta sağlayıcısı SMTP (T-05; üretimde Zoho 587 + STARTTLS). .NET SmtpClient doğrudan TLS'i (465) bilmez; açılışta reddedilir.
public sealed class EmailOptionsTests
{
    [Fact]
    public void IsValid_ZohoStartTls_IsAccepted()
    {
        Smtp(o =>
        {
            o.Host = "smtppro.zoho.eu";
            o.Port = 587;
            o.EnableSsl = true;
            o.UserName = "bildirim@omvila.com.tr";
            o.Password = "uygulama-parolasi";
        }).IsValid().ShouldBeTrue();
    }

    [Fact]
    public void IsValid_MailpitWithoutCredentials_IsAccepted()
    {
        Smtp(o =>
        {
            o.Host = "mailpit";
            o.Port = 1025;
        }).IsValid().ShouldBeTrue();
    }

    [Fact]
    public void IsValid_ImplicitTlsPort_IsRejected()
    {
        Smtp(o =>
        {
            o.Host = "smtppro.zoho.eu";
            o.Port = 465;
            o.EnableSsl = true;
            o.UserName = "bildirim@omvila.com.tr";
            o.Password = "uygulama-parolasi";
        }).IsValid().ShouldBeFalse();
    }

    [Fact]
    public void IsValid_UserNameWithoutPassword_IsRejected()
    {
        Smtp(o =>
        {
            o.Host = "smtppro.zoho.eu";
            o.Port = 587;
            o.EnableSsl = true;
            o.UserName = "bildirim@omvila.com.tr";
        }).IsValid().ShouldBeFalse();
    }

    [Theory]
    [InlineData("", 587)]
    [InlineData("smtppro.zoho.eu", 0)]
    [InlineData("smtppro.zoho.eu", 65536)]
    public void IsValid_MissingHostOrBadPort_IsRejected(string host, int port)
    {
        Smtp(o =>
        {
            o.Host = host;
            o.Port = port;
        }).IsValid().ShouldBeFalse();
    }

    [Fact]
    public void IsValid_DisabledProvider_IgnoresSmtp()
    {
        new EmailOptions { Provider = string.Empty, Smtp = { Port = 465 } }.IsValid().ShouldBeTrue();
    }

    private static EmailOptions Smtp(Action<SmtpOptions> configure)
    {
        var options = new EmailOptions
        {
            Provider = EmailOptions.SmtpProvider,
            FromAddress = "bildirim@omvila.com.tr",
            FromName = "OMVILA",
            PanelBaseUrl = "https://salon.omvila.com/",
        };
        configure(options.Smtp);
        return options;
    }
}
