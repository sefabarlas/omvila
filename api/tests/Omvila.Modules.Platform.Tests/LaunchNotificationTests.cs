using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Tests;

// Kural: sözleşme publicCreateLaunchNotification (adres kırpılır ve küçük harfe çevrilir; email required / invalid_format / too_long 160;
// consentVersion isteğe bağlı, verilirse YYYY-AA-GG biçiminde geçerli bir tarih), T-153.
public sealed class LaunchNotificationTests
{
    [Theory]
    [InlineData("  Defne@Ornek.COM ", "defne@ornek.com")]
    [InlineData(null, "")]
    [InlineData("   ", "")]
    public void Normalize_TrimsAndLowercases(string? input, string expected) =>
        LaunchNotification.Normalize(input).ShouldBe(expected);

    [Theory]
    [InlineData("defne@ornek.com", null)]
    [InlineData("", "required")]
    [InlineData("defne", "invalid_format")]
    [InlineData("defne@ornek", "invalid_format")]
    [InlineData("defne kaya@ornek.com", "invalid_format")]
    public void ValidateEmail_ReturnsFieldCode(string email, string? expected) =>
        LaunchNotification.ValidateEmail(email).ShouldBe(expected);

    [Fact]
    public void ValidateEmail_LongerThan160_IsTooLong()
    {
        var local = new string('a', 161 - "@ornek.com".Length);
        LaunchNotification.ValidateEmail(local + "@ornek.com").ShouldBe("too_long");
        LaunchNotification.ValidateEmail(local[1..] + "@ornek.com").ShouldBeNull();
    }

    [Theory]
    [InlineData(null, null)]
    [InlineData("2026-12-03", null)]
    [InlineData("", "invalid_format")]
    [InlineData("2026-13-01", "invalid_format")]
    [InlineData("03.12.2026", "invalid_format")]
    [InlineData("2026-12-03x", "invalid_format")]
    public void ValidateConsentVersion_ReturnsFieldCode(string? version, string? expected) =>
        LaunchNotification.ValidateConsentVersion(version).ShouldBe(expected);
}
