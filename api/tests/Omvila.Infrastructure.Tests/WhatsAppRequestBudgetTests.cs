using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.WhatsApp;

namespace Omvila.Infrastructure.Tests;

// Kural: Verimor WhatsApp API'si IP başına dakikada 60 istek kabul eder (gönderim ve teslim sorgusu ortak; T-177). Bütçe kayan bir
// dakikalık pencerede MaxRequestsPerMinute'tan fazlasına izin vermez; pencereden çıkan istek yer açar.
public sealed class WhatsAppRequestBudgetTests
{
    [Fact]
    public void AllowsUpToTheLimit_WithinOneMinute()
    {
        var clock = new SettableClock(Instant.FromUtc(2026, 12, 17, 9, 0));
        var budget = Budget(clock, limit: 3);

        Enumerable.Range(0, 3).Select(_ => budget.TryTake()).ShouldAllBe(taken => taken);
        budget.TryTake().ShouldBeFalse();

        clock.Now += Duration.FromSeconds(59);
        budget.TryTake().ShouldBeFalse();
    }

    [Fact]
    public void FreesASlot_OnceTheOldestRequestLeavesTheWindow()
    {
        var clock = new SettableClock(Instant.FromUtc(2026, 12, 17, 9, 0));
        var budget = Budget(clock, limit: 2);
        budget.TryTake().ShouldBeTrue();
        clock.Now += Duration.FromSeconds(30);
        budget.TryTake().ShouldBeTrue();
        budget.TryTake().ShouldBeFalse();

        clock.Now += Duration.FromSeconds(30);

        budget.TryTake().ShouldBeTrue("ilk istek pencereden çıktı");
        budget.TryTake().ShouldBeFalse("ikinci istek hâlâ pencerede");
    }

    [Fact]
    public void DefaultLimit_LeavesRoomBelowTheProviderLimit()
    {
        new VerimorWhatsAppProviderOptions().MaxRequestsPerMinute.ShouldBeLessThan(60);
    }

    internal static WhatsAppRequestBudget Budget(IClock clock, int limit) =>
        new(clock, Options.Create(new VerimorWhatsAppProviderOptions { ApiKey = "k", MaxRequestsPerMinute = limit }));

    internal sealed class SettableClock(Instant now) : IClock
    {
        public Instant Now { get; set; } = now;

        public Instant GetCurrentInstant() => Now;
    }
}
