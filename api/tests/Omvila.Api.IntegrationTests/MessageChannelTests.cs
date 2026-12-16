using System.Text.Json;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-176 (8), T-177 (istemci metinleri açık kanala göre yazılır; müşteri kartında "Son bildirim"; "Bu ay gönderilen"
// kanal kırılımı); sözleşme MessageChannels, OtpChallengeResponse.channel/smsFallback, CustomerSummary.lastNotification.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class MessageChannelTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OwnerPhone = "+905324187716";
    private const string CustomerPhone = "+905321234571";

    public async ValueTask InitializeAsync() => await ManageApi.ResetAsync(db);

    public ValueTask DisposeAsync() => ValueTask.CompletedTask;

    [Theory]
    [InlineData("Fake", "", true, false, "WhatsApp", false)]
    [InlineData("Fake", "Fake", true, true, "WhatsApp", true)]
    [InlineData("", "Fake", false, true, "Sms", false)]
    public async Task OpenChannels_AreReportedToClients(
        string whatsApp, string sms, bool whatsAppEnabled, bool smsEnabled, string codeChannel, bool smsFallback)
    {
        await using var factory = Factory(whatsApp, sms);
        var api = new ManageApi(factory, db);
        var token = await api.SignupAsync(OwnerPhone, "Kuaför Defne");
        factory.Clock.Advance(NodaTime.Duration.FromMinutes(2));

        var session = (await api.GetAsync("/api/v1/manage/session", token)).Body;
        ShouldReport(session, whatsAppEnabled, smsEnabled);
        var slug = session.GetProperty("brand").GetProperty("slug").GetString();
        ShouldReport((await api.SendAsync(HttpMethod.Get, $"/api/v1/public/brands/{slug}", null)).Body, whatsAppEnabled, smsEnabled);

        var challenge = (await api.SendAsync(HttpMethod.Post, "/api/v1/manage/auth/otp/request", new { phone = OwnerPhone, purpose = "Login" })).Body;
        challenge.GetProperty("channel").GetString().ShouldBe(codeChannel);
        challenge.GetProperty("smsFallback").GetBoolean().ShouldBe(smsFallback);
    }

    [Fact]
    public async Task LastNotification_AndMonthlyCounts_FollowTheChannelUsed()
    {
        await using var factory = Factory("Fake", "");
        var api = new ManageApi(factory, db);
        var token = await api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var brandId = (await api.GetAsync("/api/v1/manage/session", token)).Body.GetProperty("brand").GetProperty("id").GetString();
        var created = await api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName = "Ayşe Yılmaz", phone = CustomerPhone }, token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = "0193a8f0-0000-7000-8000-00000000c001" });
        var id = created.Body.GetProperty("id").GetString();
        (await api.GetAsync($"/api/v1/manage/customers/{id}", token)).Body.TryGetProperty("lastNotification", out _).ShouldBeFalse();

        await AddSentAsync(api, brandId, "Sms", "2026-11-24T09:00:00Z", delivered: true);
        await AddSentAsync(api, brandId, "WhatsApp", "2026-11-25T08:00:00Z", delivered: false);

        var last = (await api.GetAsync($"/api/v1/manage/customers/{id}", token)).Body.GetProperty("lastNotification");
        (last.GetProperty("channel").GetString(), last.GetProperty("status").GetString(), last.GetProperty("sentUtc").GetString())
            .ShouldBe(("WhatsApp", "Sent", "2026-11-25T08:00:00Z"));
        await api.ScalarAsync<int>("UPDATE notifications.notification_outbox SET delivered_utc = scheduled_utc WHERE channel_used = 'WhatsApp' AND event_code <> 'otp.code' RETURNING 1");
        (await api.GetAsync($"/api/v1/manage/customers/{id}", token)).Body.GetProperty("lastNotification").GetProperty("status").GetString()
            .ShouldBe("Delivered");

        var month = (await api.GetAsync("/api/v1/manage/brand/sms", token)).Body.GetProperty("sentThisMonth");
        (month.GetProperty("smsCount").GetInt32(), month.GetProperty("whatsAppCount").GetInt32(), month.GetProperty("notificationCount").GetInt32())
            .ShouldBe((1, 1, 2));
    }

    private OmvilaApiFactory Factory(string whatsApp, string sms) => new(db, new Dictionary<string, string?>(StringComparer.Ordinal)
    {
        ["WhatsApp:Provider"] = whatsApp,
        ["Sms:Provider"] = sms,
    });

    private static void ShouldReport(JsonElement body, bool whatsApp, bool sms)
    {
        var channels = body.GetProperty("messageChannels");
        channels.GetProperty("whatsAppEnabled").GetBoolean().ShouldBe(whatsApp);
        channels.GetProperty("smsEnabled").GetBoolean().ShouldBe(sms);
        channels.EnumerateObject().Count().ShouldBe(2, "sözleşmede iki alan var");
    }

    private static Task<int> AddSentAsync(ManageApi api, string? brandId, string channel, string at, bool delivered) =>
        api.ScalarAsync<int>($"""
            INSERT INTO notifications.notification_outbox
                (id, brand_id, event_code, category, recipient_type, recipient_phone, channel_plan, channel_used, payload, scheduled_utc, status,
                 attempt_count, credits_consumed, created_utc, delivered_utc)
            VALUES (gen_random_uuid(), '{brandId}', 'appointment.confirmed', 'Transactional', 'Phone', '{CustomerPhone}',
                ARRAY['{channel}'], '{channel}', '{"{}"}', '{at}', 'Sent', 1, 1, '{at}', {(delivered ? $"'{at}'" : "NULL")})
            RETURNING 1
            """);
}
