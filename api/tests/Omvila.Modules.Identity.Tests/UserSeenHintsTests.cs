using NodaTime;
using Omvila.Modules.Identity.Domain;

namespace Omvila.Modules.Identity.Tests;

// Kural: sözleşme manageMarkHintSeen (T-184): kapatılan ipucu kullanıcıda bir kez tutulur; tekrar işaret değişiklik yapmaz
public sealed class UserSeenHintsTests
{
    private static User NewUser() =>
        User.Create(Guid.Parse("0193a8f0-0000-7000-8000-000000000001"), "+905382741906", "Mert Demir", Instant.FromUtc(2026, 12, 20, 9, 0));

    [Fact]
    public void NewUser_HasNoSeenHints() => NewUser().SeenHints.ShouldBeEmpty();

    [Fact]
    public void MarkHintSeen_AddsOnce()
    {
        var user = NewUser();

        user.MarkHintSeen(HintKey.CalendarSwipe).ShouldBeTrue();
        user.MarkHintSeen(HintKey.CalendarSwipe).ShouldBeFalse("ikinci işaret değişiklik yapmaz");
        user.MarkHintSeen(HintKey.Waitlist).ShouldBeTrue();

        user.SeenHints.ShouldBe(["CalendarSwipe", "Waitlist"]);
    }

    [Fact]
    public void Anonymize_ClearsSeenHints()
    {
        var user = NewUser();
        user.MarkHintSeen(HintKey.Checkout);

        user.Anonymize();

        user.SeenHints.ShouldBeEmpty();
    }
}
