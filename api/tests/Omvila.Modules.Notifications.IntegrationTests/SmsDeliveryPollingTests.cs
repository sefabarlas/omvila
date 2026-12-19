using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using NodaTime.Testing;
using Npgsql;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Sms;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Jobs;
using Omvila.TestKit;
using Omvila.Modules.Customers;
using Omvila.Modules.Tenancy;

namespace Omvila.Modules.Notifications.IntegrationTests;

// Kural: T-03 Mutlucell teslim raporu sorguyla (web kancası yok). PollSmsDeliveries teslim durumu bilinmeyen SMS'ler için
// SmsStatusWindowHours (48) boyunca sorar; açık mesaj yoksa sağlayıcıya gitmez. Sonuç web kancası raporuyla aynı yoldan:
// teslim edildi → delivered_utc; teslim edilemedi → kontör iadesi ve yeniden deneme (dilim-03 kriter 10). Açık olmayan paketin
// raporu yok sayılır.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class SmsDeliveryPollingTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Phone = "+905550000001";
    private static readonly Guid BrandA = Guid.Parse("0193a8f0-0000-7000-8000-00000000000a");

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand("""
            TRUNCATE notifications.notification_outbox, notifications.credit_transactions, notifications.brand_sms_senders,
              infra.dev_sms_log, infra.job_runs, infra.outbox_events CASCADE
            """, connection);
        await command.ExecuteNonQueryAsync(Ct);
    }

    public ValueTask DisposeAsync() => ValueTask.CompletedTask;

    [Fact]
    public async Task DeliveredReport_MarksDelivered()
    {
        var poller = new StubPoller();
        await using var services = Services(poller);
        var id = await SendReminderAsync(services);
        poller.Reports = [new SmsDeliveryReport(id, Delivered: true, FailureReason: null)];

        await PollAsync(services);

        poller.Calls.ShouldBe(1);
        (await OutboxAsync()).ShouldBe("Sent|1|delivered|");
    }

    [Fact]
    public async Task UndeliveredReport_RefundsCredit_AndRetries()
    {
        var poller = new StubPoller();
        await using var services = Services(poller);
        var id = await SendReminderAsync(services);
        poller.Reports = [new SmsDeliveryReport(id, Delivered: false, FailureReason: "mutlucell_failed")];

        await PollAsync(services);

        (await OutboxAsync()).ShouldBe("Pending|0|-|mutlucell_failed");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(10);
    }

    [Fact]
    public async Task ReportForAnotherPackage_IsIgnored()
    {
        var poller = new StubPoller { Reports = [new SmsDeliveryReport("999", Delivered: false, FailureReason: "mutlucell_failed")] };
        await using var services = Services(poller);
        await SendReminderAsync(services);

        await PollAsync(services);

        (await OutboxAsync()).ShouldBe("Sent|1|-|");
    }

    [Fact]
    public async Task NoOpenSms_DoesNotQueryProvider()
    {
        var poller = new StubPoller();
        await using var services = Services(poller);

        await PollAsync(services);

        poller.Calls.ShouldBe(0);
    }

    [Fact]
    public async Task AfterWindow_SmsIsNoLongerPolled()
    {
        var poller = new StubPoller();
        await using var services = Services(poller);
        var id = await SendReminderAsync(services);
        poller.Reports = [new SmsDeliveryReport(id, Delivered: true, FailureReason: null)];

        ((FakeClock)services.GetRequiredService<IClock>()).Advance(Duration.FromHours(49));
        await PollAsync(services);

        poller.Calls.ShouldBe(0);
        (await OutboxAsync()).ShouldBe("Sent|1|-|");
    }

    [Fact]
    public async Task FailedQuery_LeavesRowsForNextRun()
    {
        var poller = new StubPoller { Reports = null };
        await using var services = Services(poller);
        await SendReminderAsync(services);

        await PollAsync(services);

        poller.Calls.ShouldBe(1);
        (await OutboxAsync()).ShouldBe("Sent|1|-|");
    }

    private async Task<string> SendReminderAsync(IServiceProvider services)
    {
        await InBrandAsync(services, sp => sp.GetRequiredService<ICreditLedger>().GrantAsync(BrandA, 10, "Test", null, Ct));
        await InBrandAsync(services, sp => sp.GetRequiredService<INotificationOutbox>().EnqueueSmsAsync(Reminder(), Ct));
        (await services.GetRequiredService<JobRunner>().RunOnceAsync(typeof(DispatchNotifications), Ct)).ShouldBe(JobOutcome.Succeeded);
        return await ScalarAsync<string>("SELECT provider_message_id FROM notifications.notification_outbox");
    }

    private static async Task PollAsync(IServiceProvider services) =>
        (await services.GetRequiredService<JobRunner>().RunOnceAsync(typeof(PollSmsDeliveries), Ct)).ShouldBe(JobOutcome.Succeeded);

    private static SmsNotification Reminder() => new(
        NotificationEvents.AppointmentReminder,
        Phone,
        new Dictionary<string, string>(StringComparer.Ordinal) { ["saat"] = "14:30", ["salon"] = "Kuaför Defne", ["bağlantı"] = "omvila.com/r/AbCdEfGh12" },
        BrandA,
        NotificationReference.ForAppointment(Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1")),
        Variant: "same_day");

    private ServiceProvider Services(StubPoller poller)
    {
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(db.Settings()).Build();
        return db.CreateServices(configure: services =>
        {
            services.AddNotificationsModule(configuration).AddCustomersModule().AddTenancyModule(configuration);
            services.Configure<WhatsAppOptions>(o => o.Provider = string.Empty);
            services.AddSingleton<ISmsDeliveryReportPoller>(poller);
        });
    }

    private static async Task InBrandAsync(IServiceProvider services, Func<IServiceProvider, Task> action)
    {
        await using var scope = services.CreateAsyncScope();
        var session = scope.ServiceProvider.GetRequiredService<IDbSession>();
        await session.SetTenantAsync(TenantScope.ForBrand(BrandA), Ct);
        await session.BeginAsync(Ct);
        await action(scope.ServiceProvider);
        await session.CommitAsync(Ct);
    }

    /// <summary>durum|kontör|teslim|hata.</summary>
    private Task<string> OutboxAsync() => ScalarAsync<string>("""
        SELECT status || '|' || credits_consumed || '|' || CASE WHEN delivered_utc IS NULL THEN '-' ELSE 'delivered' END || '|' || coalesce(failure_reason, '')
        FROM notifications.notification_outbox
        """);

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }

    private sealed class StubPoller : ISmsDeliveryReportPoller
    {
        public IReadOnlyList<SmsDeliveryReport>? Reports { get; set; } = [];

        public int Calls { get; private set; }

        public Task<IReadOnlyList<SmsDeliveryReport>?> GetSettledReportsAsync(Instant from, Instant to, CancellationToken ct)
        {
            Calls++;
            return Task.FromResult(Reports);
        }
    }
}
