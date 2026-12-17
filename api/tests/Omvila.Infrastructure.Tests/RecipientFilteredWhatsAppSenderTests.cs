using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Sms;
using Omvila.Infrastructure.WhatsApp;

namespace Omvila.Infrastructure.Tests;

// Kural: canli-ortam.md § WhatsApp'ı açma (T-177 denemesi) — izin listesi doluysa WhatsApp yalnız o numaralara gider,
// diğerleri için kanal kapalı sayılır (gönderim işi SMS'e geçer); ekran metinleri SMS açıksa SMS'i anlatır.
public sealed class RecipientFilteredWhatsAppSenderTests
{
    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    [Fact]
    public async Task AllowedRecipient_GoesToTheProvider_OthersAreDisabled()
    {
        var inner = new Recorder();
        var sender = new RecipientFilteredWhatsAppSender(inner, WhatsAppOptions.ParseRecipients(" +905551112233 , +905554445566"));

        (await sender.SendAsync(Message("+905551112233"), Ct)).Status.ShouldBe(WhatsAppSendStatus.Accepted);
        (await sender.SendAsync(Message("+905550000001"), Ct)).Status.ShouldBe(WhatsAppSendStatus.Disabled);
        (await sender.SendAsync(Message("+905554445566"), Ct)).Status.ShouldBe(WhatsAppSendStatus.Accepted);

        inner.Sent.ShouldBe(["+905551112233", "+905554445566"]);
    }

    [Fact]
    public void ParseRecipients_IgnoresBlanks()
    {
        WhatsAppOptions.ParseRecipients(" , ").ShouldBeEmpty();
        new WhatsAppOptions { Provider = WhatsAppOptions.VerimorProvider, AllowedRecipients = " " }.RestrictsRecipients.ShouldBeFalse();
    }

    [Theory]
    [InlineData("", "Mutlucell", true)]
    [InlineData("+905551112233", "Mutlucell", false)]
    [InlineData("+905551112233", "", true)]
    public void MessageChannels_DescribeSms_DuringATrialWithSmsOn(string allowed, string sms, bool whatsAppShown)
    {
        var channels = new MessageChannels(
            Options.Create(new WhatsAppOptions { Provider = WhatsAppOptions.VerimorProvider, AllowedRecipients = allowed }),
            Options.Create(new SmsOptions { Provider = sms }));

        channels.WhatsAppEnabled.ShouldBe(whatsAppShown);
    }

    private static WhatsAppMessage Message(string phone) => new(phone, "randevu_hatirlatma", ["Kuaför Defne"], "Randevu hatırlatması.");

    private sealed class Recorder : IWhatsAppSender
    {
        public List<string> Sent { get; } = [];

        public Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
        {
            Sent.Add(message.PhoneE164);
            return Task.FromResult(new WhatsAppSendResult(WhatsAppSendStatus.Accepted, "id" + Sent.Count));
        }

        public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
            IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct) =>
            Task.FromResult<IReadOnlyDictionary<string, WhatsAppDelivery>>(new Dictionary<string, WhatsAppDelivery>(StringComparer.Ordinal));
    }
}
