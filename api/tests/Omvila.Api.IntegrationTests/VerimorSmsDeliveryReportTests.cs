using System.Net;
using System.Net.Http.Headers;
using System.Text;
using Npgsql;
using Omvila.Infrastructure.Sms;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-03 Verimor adaptörü, sözleşme webhookSmsDeliveryReport, a3 madde 18 — Sms:Provider=Verimor iken yalnız
// /webhooks/sms/verimor açıktır (sahte sağlayıcının yolu 404); imzalı dizi raporu message_custom_id ile satırı bulur;
// aynı raporun tekrarı ikinci kez iade yapmaz ve satırı değiştirmez.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class VerimorSmsDeliveryReportTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/webhooks/sms/verimor";
    private const string Secret = "test_only_verimor_webhook_secret";
    private const string ProviderId = "0193a8f0000070008000000000000af1";
    private static readonly Guid Brand = Guid.Parse("0193a8f0-0000-7000-8000-00000000000a");
    private OmvilaApiFactory _factory = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Sms:Provider"] = SmsOptions.VerimorProvider,
            ["Sms:Providers:verimor:Username"] = "test-user",
            ["Sms:Providers:verimor:Password"] = "test-password",
            ["Sms:Providers:verimor:WebhookSecret"] = Secret,
        });
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Delivered_RecordsDelivery()
    {
        await SeedSentMessageAsync();

        var response = await PostAsync(Path, Report("DELIVERED"), sign: true);

        response.StatusCode.ShouldBe(HttpStatusCode.NoContent);
        (await StateAsync()).ShouldBe("Sent:1:true");
    }

    [Fact]
    public async Task NotDelivered_RefundsOnce_AndReplayChangesNothing()
    {
        await SeedSentMessageAsync();
        var body = Report("NOT_DELIVERED");

        (await PostAsync(Path, body, sign: true)).StatusCode.ShouldBe(HttpStatusCode.NoContent);
        (await PostAsync(Path, body, sign: true)).StatusCode.ShouldBe(HttpStatusCode.NoContent);

        (await StateAsync()).ShouldBe("Pending:1:false");
        (await ScalarAsync<long>("SELECT count(*) FROM notifications.credit_transactions WHERE type = 'Refund'")).ShouldBe(1);
    }

    [Fact]
    public async Task UnsignedReport_Is401_AndTouchesNothing()
    {
        await SeedSentMessageAsync();

        var response = await PostAsync(Path, Report("DELIVERED"), sign: false);

        response.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
        (await StateAsync()).ShouldBe("Sent:1:false");
    }

    [Fact]
    public async Task FakeProviderPath_Is404()
    {
        var body = Report("DELIVERED");

        var response = await PostAsync("/api/v1/webhooks/sms/fake", body, sign: true);

        response.StatusCode.ShouldBe(HttpStatusCode.NotFound);
    }

    private static byte[] Report(string status) => Encoding.UTF8.GetBytes($$"""
        [{"type":"outbound","campaign_id":98765432,"message_id":"123","message_custom_id":"{{ProviderId}}","dest":"90555000****","status":"{{status}}","gsm_error":"0"}]
        """);

    private async Task<HttpResponseMessage> PostAsync(string path, byte[] body, bool sign)
    {
        using var client = _factory.CreateClient();
        using var request = new HttpRequestMessage(HttpMethod.Post, path) { Content = new ByteArrayContent(body) };
        request.Content.Headers.ContentType = new MediaTypeHeaderValue("application/json");
        if (sign)
        {
            request.Headers.Add(VerimorSmsDeliveryReportVerifier.SignatureHeader, VerimorSmsDeliveryReportVerifier.Sign(Secret, body));
        }

        return await client.SendAsync(request, Ct);
    }

    // Gönderilmiş (Sent) mesaj ve defter: 10 hediye − 1 düşüm = 9.
    private async Task SeedSentMessageAsync()
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand("""
            INSERT INTO notifications.notification_outbox
              (id, brand_id, event_code, category, recipient_type, recipient_phone, channel_plan, channel_used, payload, rendered_body,
               scheduled_utc, status, attempt_count, credits_consumed, provider_message_id, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000e2', @brand, 'appointment.reminder', 'Transactional', 'Phone', '+905550000001',
               '{Sms}', 'Sms', '{}', 'metin', @now, 'Sent', 1, 1, @provider, @now);
            INSERT INTO notifications.credit_transactions (id, brand_id, type, amount, balance_after, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000c3', @brand, 'Grant', 10, 10, @now),
                   ('0193a8f0-0000-7000-8000-0000000000c4', @brand, 'Consume', -1, 9, @now);
            """, connection);
        command.Parameters.AddWithValue("brand", Brand);
        command.Parameters.AddWithValue("now", _factory.Clock.GetCurrentInstant().ToDateTimeUtc());
        command.Parameters.AddWithValue("provider", ProviderId);
        await command.ExecuteNonQueryAsync(Ct);
    }

    private Task<string> StateAsync() =>
        ScalarAsync<string>("SELECT status || ':' || attempt_count || ':' || (delivered_utc IS NOT NULL) FROM notifications.notification_outbox");

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }
}
