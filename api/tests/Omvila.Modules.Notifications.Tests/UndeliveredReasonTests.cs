using Omvila.Modules.Notifications.Domain;

namespace Omvila.Modules.Notifications.Tests;

// Kural: dilim-12 KK6 — iletilemeyen mesaj nedene ve kanala göre sayılır (sözleşme AdminUndeliveredMessageReason).
public sealed class UndeliveredReasonTests
{
    [Theory]
    [InlineData("insufficient_credits", "InsufficientCredits")]
    [InlineData("verimor_insufficient_credits", "ProviderError")]
    [InlineData("verimor_invalid_destination_address", "InvalidNumber")]
    [InlineData("mutlucell_failed", "Undelivered")]
    [InlineData("mutlucell_timeout", "Undelivered")]
    [InlineData("verimor_not_delivered", "Undelivered")]
    [InlineData("whatsapp_undelivered_131026", "Undelivered")]
    [InlineData("mutlucell_23", "ProviderError")]
    [InlineData("whatsapp_unreachable", "ProviderError")]
    [InlineData("provider_error", "ProviderError")]
    [InlineData("render_failed", "Other")]
    [InlineData(null, "Other")]
    public void FailureCode_MapsToOneReason(string? code, string reason) => UndeliveredReason.Classify(code).ShouldBe(reason);

    [Theory]
    [InlineData("Sms", "mutlucell_failed", true, true, false, "Sms")]
    [InlineData(null, "whatsapp_undelivered", false, true, false, "WhatsApp")]
    [InlineData(null, "insufficient_credits", true, true, false, "WhatsApp")]
    [InlineData(null, "insufficient_credits", false, true, false, "Sms")]
    [InlineData(null, "mutlucell_23", true, true, false, "Sms")]
    [InlineData(null, "provider_error", false, false, true, "Email")]
    [InlineData(null, "provider_error", false, false, false, "Push")]
    public void Channel_ComesFromUsedChannel_ThenCode_ThenPlan(
        string? used, string code, bool whatsApp, bool sms, bool email, string channel) =>
        UndeliveredReason.Channel(used, code, whatsApp, sms, email).ShouldBe(channel);
}
