using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Tests;

// Kural: sözleşme publicCreateLaunchNotification (adres kırpılır ve küçük harfe çevrilir; email required / invalid_format / too_long 160), T-153.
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
}
