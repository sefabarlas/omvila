using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;
using Serilog.Events;

namespace Omvila.Api.IntegrationTests;

// Kural: T-167 (ürün sahibi kararı 2026-12-07): platform geneli OTP SMS bütçesi dolunca kod isteği 429 rate_limited + meta.retryAfterSeconds;
// uyarı eşiğinde ve sınırda Platform:OpsAlertEmail doluysa OMVILA ekibine e-posta, pencere ve düzey başına bir kez; her alarm
// Critical günlükte, telefon yazılmadan (Host'un Serilog çıktısı SerilogCapture ile). Adres boşsa yalnız günlük. Testte saatlik
// sınır 4 (eşik 2), günlük 100.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OtpBudgetAlertTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OpsAddress = "ops@example.com";
    private const string RequestPath = "/api/v1/manage/auth/otp/request";

    private readonly SerilogCapture _logs = new();
    private OmvilaApiFactory? _factory;
    private int _nextPhone;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(
            "TRUNCATE identity.otp_challenges, identity.otp_budget_alerts, notifications.notification_outbox; TRUNCATE infra.outbox_events CASCADE",
            connection);
        await command.ExecuteNonQueryAsync(Ct);
    }

    public async ValueTask DisposeAsync()
    {
        if (_factory is not null)
        {
            await _factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task BudgetFull_Returns429WithRetryAfter_AndOpsGetsOneEmailAtThresholdAndOneAtLimit()
    {
        var api = Start(OpsAddress);
        for (var i = 0; i < 4; i++)
        {
            (await RequestAsync(api)).Status.ShouldBe(202, $"istek {i + 1}");
            _factory!.Clock.Advance(NodaTime.Duration.FromMinutes(1));
        }

        var rejected = await RequestAsync(api);
        rejected.Status.ShouldBe(429);
        rejected.Body.GetProperty("code").GetString().ShouldBe("rate_limited");
        rejected.Body.GetProperty("meta").GetProperty("retryAfterSeconds").GetInt32().ShouldBe(3600 - (4 * 60), "telefon sınırıyla aynı biçim");

        await api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        await api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mails = OpsEmails();
        mails.Count.ShouldBe(2);
        mails.ShouldAllBe(m => m.To == OpsAddress);
        mails[0].Subject.ShouldBe("Doğrulama kodu SMS bütçesi uyarı eşiğinde: son 1 saat 2 / 4");
        mails[1].Subject.ShouldBe("Doğrulama kodu SMS bütçesi doldu: son 1 saat 4 / 4");
        mails[1].TextBody.ShouldContain("yeni kod istekleri 429 ile reddediliyor");
        mails[1].TextBody.ShouldNotContain("0555");
        mails[1].TextBody.ShouldNotContain("+90555");

        _logs.Events.Count(e => e.Level == LogEventLevel.Fatal && e.MessageTemplate.Text.StartsWith("Platform OTP SMS budget", StringComparison.Ordinal))
            .ShouldBe(2, "eşik ve sınır birer Critical günlük");
        _logs.ShouldNotContainAny("+90555100", "0555 100", "555100");
    }

    [Fact]
    public async Task NoOpsAddress_NoEmail()
    {
        var api = Start(string.Empty);
        for (var i = 0; i < 2; i++)
        {
            (await RequestAsync(api)).Status.ShouldBe(202);
        }

        await api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        OpsEmails().ShouldBeEmpty();
        _logs.Events.ShouldContain(e => e.Level == LogEventLevel.Fatal, "adres boşken alarm yalnız günlükte");
        (await api.ScalarAsync<long>("SELECT count(*) FROM infra.outbox_events WHERE type LIKE '%OtpBudgetAlertRaised' AND processed_utc IS NOT NULL"))
            .ShouldBe(1);
    }

    private ManageApi Start(string opsAddress)
    {
        _factory = new OmvilaApiFactory(
            db,
            new Dictionary<string, string?>(StringComparer.Ordinal)
            {
                ["Auth:Otp:GlobalMaxPerHour"] = "4",
                ["Auth:Otp:GlobalMaxPerDay"] = "100",
                ["Auth:Otp:GlobalAlertPercent"] = "50",
                ["Platform:OpsAlertEmail"] = opsAddress,
            },
            _logs);
        return new ManageApi(_factory, db);
    }

    private Task<ManageApi.Response> RequestAsync(ManageApi api) =>
        api.SendAsync(HttpMethod.Post, RequestPath, new { phone = $"0555 100 {Interlocked.Increment(ref _nextPhone):D2} 00", purpose = "Login" });

    private List<EmailMessage> OpsEmails() =>
        [.. _factory!.Services.GetRequiredService<FakeEmailSender>().Sent.Where(e => string.Equals(e.EventCode, "ops.otp_budget", StringComparison.Ordinal))];
}
