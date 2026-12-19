using Microsoft.Extensions.Configuration;
using System.Collections.Concurrent;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using NodaTime;
using NodaTime.Testing;
using Npgsql;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Identity.Domain;
using Omvila.Modules.Identity.Security;
using Omvila.Modules.Notifications;
using Omvila.SharedKernel;
using Omvila.TestKit;
using Omvila.Modules.Customers;
using Omvila.Modules.Tenancy;

namespace Omvila.Modules.Identity.IntegrationTests;

// Kural: T-167 (ürün sahibi kararı 2026-12-07): platform genelinde saatte en çok GlobalMaxPerHour, 24 saatte GlobalMaxPerDay
// SMS'i giden OTP kodu; dolunca telefon sınırıyla aynı 429 rate_limited + bekleme. SMS'i gitmeyen kod sayılmaz ama bütçe
// dolunca o da aynı yanıtı alır. Uyarı eşiğinde (GlobalAlertPercent) ve sınırda pencere ve düzey başına bir alarm.
// Testte sınırlar küçük: saatte 4 (eşik 2), günde 6 (eşik 3).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OtpBudgetTests(PostgresFixture db) : IAsyncLifetime
{
    private const string AlertType = "%OtpBudgetAlertRaised";

    private readonly CapturingLogger _logs = new();
    private ServiceProvider _services = null!;
    private int _nextPhone;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private FakeClock Clock => (FakeClock)_services.GetRequiredService<IClock>();

    public async ValueTask InitializeAsync()
    {
        await using (var connection = await db.OpenMigratorConnectionAsync(Ct))
        {
            await using var command = new NpgsqlCommand(
                "TRUNCATE identity.otp_challenges, identity.otp_budget_alerts, notifications.notification_outbox; TRUNCATE infra.outbox_events CASCADE",
                connection);
            await command.ExecuteNonQueryAsync(Ct);
        }

        var settings = db.Settings();
        settings["Auth:Otp:GlobalMaxPerHour"] = "4";
        settings["Auth:Otp:GlobalMaxPerDay"] = "6";
        settings["Auth:Otp:GlobalAlertPercent"] = "50";
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(settings).Build();
        _services = db.CreateServices(configure: s => s.AddIdentityModule(configuration).AddNotificationsModule(configuration).AddCustomersModule().AddTenancyModule(configuration).AddSingleton<ILogger<OtpBudget>>(_logs));
    }

    public async ValueTask DisposeAsync() => await _services.DisposeAsync();

    [Fact]
    public async Task HourlyBudget_Full_RejectsNewPhones_UntilOldestCodeLeavesWindow()
    {
        for (var i = 0; i < 4; i++)
        {
            (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue($"istek {i + 1}");
            Clock.Advance(Duration.FromMinutes(1));
        }

        var rejected = await RequestAsync(NewPhone());
        rejected.Error!.Code.ShouldBe(ErrorCodes.RateLimited);
        rejected.Error.Kind.ShouldBe(ErrorKind.TooManyRequests);
        rejected.Error.Meta["retryAfterSeconds"].ShouldBe(3600 - (4 * 60), "en eski kod pencereden çıkınca");
        (await ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox")).ShouldBe(4, "reddedilen istekte SMS yok");

        Clock.Advance(Duration.FromSeconds(3600 - (4 * 60)));
        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task DailyBudget_Full_RejectsEvenWhenHourlyHasRoom()
    {
        for (var i = 0; i < 6; i++)
        {
            (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue($"istek {i + 1}");
            Clock.Advance(Duration.FromMinutes(30)); // saatte en çok 2: saatlik sınır dolmaz
        }

        var rejected = await RequestAsync(NewPhone());
        rejected.Error!.Code.ShouldBe(ErrorCodes.RateLimited);
        rejected.Error.Meta["retryAfterSeconds"].ShouldBe((24 * 3600) - (6 * 30 * 60), "en eski kod 24 saatlik pencereden çıkınca");

        Clock.Advance(Duration.FromSeconds((24 * 3600) - (6 * 30 * 60)));
        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public async Task UndeliveredCodes_DoNotCount_ButAreRejectedTheSameWayWhenBudgetIsFull()
    {
        for (var i = 0; i < 6; i++)
        {
            (await RequestUndeliveredAsync(NewPhone())).IsSuccess.ShouldBeTrue($"SMS'siz istek {i + 1}");
        }

        for (var i = 0; i < 4; i++)
        {
            (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue($"SMS'li istek {i + 1}: SMS'siz kodlar bütçeye sayılmaz");
        }

        var delivered = await RequestAsync(NewPhone());
        var undelivered = await RequestUndeliveredAsync(NewPhone());
        undelivered.Error!.Code.ShouldBe(delivered.Error!.Code, "yanıttan numaranın platform kullanıcısı olup olmadığı anlaşılmaz");
        undelivered.Error.Code.ShouldBe(ErrorCodes.RateLimited);
        undelivered.Error.Meta["retryAfterSeconds"].ShouldBe(delivered.Error.Meta["retryAfterSeconds"]);
    }

    [Fact]
    public async Task Alert_RaisedOnceAtThreshold_AndOnceAtLimit_PerWindow()
    {
        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        (await AlertsAsync()).ShouldBeEmpty("eşiğin altında alarm yok");

        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        (await AlertsAsync()).ShouldBe(["Hour:Alert:2/4"]);

        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        // Saatlik uyarı tekrarlanmaz; günlük eşik 3.
        (await AlertsAsync()).ShouldBe(["Hour:Alert:2/4", "Day:Alert:3/6"], ignoreOrder: true);

        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        (await AlertsAsync()).ShouldBe(["Hour:Alert:2/4", "Day:Alert:3/6", "Hour:Limit:4/4"], ignoreOrder: true);

        (await RequestAsync(NewPhone())).Error!.Code.ShouldBe(ErrorCodes.RateLimited);
        (await RequestUndeliveredAsync(NewPhone())).Error!.Code.ShouldBe(ErrorCodes.RateLimited);
        (await AlertsAsync()).Count.ShouldBe(3, "reddedilen istek alarm yazmaz");

        // Saatlik pencere boşaldı: yeni saatte eşik yeniden aşılınca bir alarm daha; günlük uyarı 24 saat içinde tekrarlanmaz.
        Clock.Advance(Duration.FromMinutes(61));
        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        (await RequestAsync(NewPhone())).IsSuccess.ShouldBeTrue();
        (await AlertsAsync()).ShouldBe(["Hour:Alert:2/4", "Day:Alert:3/6", "Hour:Limit:4/4", "Hour:Alert:2/4", "Day:Limit:6/6"], ignoreOrder: true);

        // Her alarm Critical günlükte; telefon numarası yazılmaz.
        _logs.Critical.Count.ShouldBe(5);
        _logs.Critical.ShouldAllBe(m => !m.Contains("55510", StringComparison.Ordinal));
        _logs.Critical.Count(m => string.Equals(m, "Platform OTP SMS budget Limit reached for window Hour: 4/4 delivered codes", StringComparison.Ordinal))
            .ShouldBe(1);
    }

    private PhoneNumber NewPhone() => PhoneNumber.Parse($"+9055510{Interlocked.Increment(ref _nextPhone):D5}");

    private Task<Result<OtpIssued>> RequestAsync(PhoneNumber phone) =>
        InRequestAsync(service => service.RequestAsync(phone, OtpPurpose.ManageLogin, Ct));

    private Task<Result<OtpIssued>> RequestUndeliveredAsync(PhoneNumber phone) =>
        InRequestAsync(service => service.RequestAsync(phone, OtpPurpose.AdminLogin, deliver: false, Ct));

    // Uç davranışı: başarıda commit, hata sonucunda rollback (TransactionEndpointFilter).
    private async Task<Result<OtpIssued>> InRequestAsync(Func<OtpService, Task<Result<OtpIssued>>> work)
    {
        await using var scope = _services.CreateAsyncScope();
        var session = scope.ServiceProvider.GetRequiredService<IDbSession>();
        await session.BeginAsync(Ct);
        var result = await work(scope.ServiceProvider.GetRequiredService<OtpService>());
        if (result.IsSuccess)
        {
            await session.CommitAsync(Ct);
        }
        else
        {
            await session.RollbackAsync(Ct);
        }

        return result;
    }

    private async Task<List<string>> AlertsAsync()
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(
            $"""
            SELECT concat(payload::jsonb->>'window', ':', payload::jsonb->>'level', ':', payload::jsonb->>'count', '/', payload::jsonb->>'limit')
            FROM infra.outbox_events WHERE type LIKE '{AlertType}' ORDER BY occurred_utc, id
            """,
            connection);
        var alerts = new List<string>();
        await using var reader = await command.ExecuteReaderAsync(Ct);
        while (await reader.ReadAsync(Ct))
        {
            alerts.Add(reader.GetString(0));
        }

        return alerts;
    }

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }

    private sealed class CapturingLogger : ILogger<OtpBudget>
    {
        private readonly ConcurrentQueue<(LogLevel Level, string Message)> _messages = new();

        public IReadOnlyList<string> Critical => [.. _messages.Where(m => m.Level == LogLevel.Critical).Select(m => m.Message)];

        public IDisposable? BeginScope<TState>(TState state)
            where TState : notnull => null;

        public bool IsEnabled(LogLevel logLevel) => true;

        public void Log<TState>(LogLevel logLevel, EventId eventId, TState state, Exception? exception, Func<TState, Exception?, string> formatter) =>
            _messages.Enqueue((logLevel, formatter(state, exception)));
    }
}
