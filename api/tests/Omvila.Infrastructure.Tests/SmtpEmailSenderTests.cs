using Omvila.Infrastructure.Email;

namespace Omvila.Infrastructure.Tests;

// Kural: test-ortami.md § Bilinen sınırlar — test sunucusu gerçek e-posta gönderir; konu "[Test]" ile başlar ki canlı
// e-postayla karışmasın. Canlıda önek boştur ve konu değişmez.
public sealed class SmtpEmailSenderTests
{
    private static readonly EmailMessage Message = new(
        "ekip@example.test", "Yeni işletme kaydı: Kuaför Defne", "metin", "<p>metin</p>", "ops.brand_signed_up");

    [Theory]
    [InlineData("[Test]", "[Test] Yeni işletme kaydı: Kuaför Defne")]
    [InlineData("", "Yeni işletme kaydı: Kuaför Defne")]
    [InlineData("  ", "Yeni işletme kaydı: Kuaför Defne")]
    public void Compose_AddsConfiguredPrefixToSubject(string prefix, string expected)
    {
        var settings = new EmailOptions { FromAddress = "bildirim@example.test", FromName = "OMVILA", SubjectPrefix = prefix };

        using var mail = SmtpEmailSender.Compose(Message, settings);

        mail.Subject.ShouldBe(expected);
        mail.Body.ShouldBe("metin");
        mail.To.ShouldHaveSingleItem().Address.ShouldBe("ekip@example.test");
    }
}
