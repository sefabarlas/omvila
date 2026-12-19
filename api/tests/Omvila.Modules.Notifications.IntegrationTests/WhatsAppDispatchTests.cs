using System.Collections.Concurrent;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using NodaTime.Testing;
using Npgsql;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Jobs;
using Omvila.TestKit;
using Omvila.Modules.Customers;
using Omvila.Modules.Tenancy;

namespace Omvila.Modules.Notifications.IntegrationTests;

// Kural: bildirimler.md § Kanal planı (WhatsApp, sonra SMS), § Kontör (WhatsApp 1 kontör, doğrulama kodu OMVILA'dan); T-177
// (canlıya SMS kapalı çıkılır: WhatsApp hatası yeniden denenir, yalnız SMS'i olan mesaj gönderilmez).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class WhatsAppDispatchTests(PostgresFixture db) : IAsyncLifetime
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
    public async Task EventWithTemplate_GoesByWhatsApp_AndCostsOneCredit()
    {
        await using var services = Services();
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|1|");
        (await ScalarAsync<string>("SELECT sender FROM infra.dev_sms_log")).ShouldBe("WhatsApp");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(9);
    }

    [Fact]
    public async Task OtpCode_GoesByWhatsApp_WithSmsOff_AndIsRedactedAndFree()
    {
        await using var services = Services(smsOn: false);
        await EnqueueAsync(services, Otp());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|0|");
        (await ScalarAsync<string>("SELECT (payload->>'kod') || rendered_body FROM notifications.notification_outbox")).ShouldNotContain("482193");
        (await ScalarAsync<string>("SELECT body FROM infra.dev_sms_log")).ShouldContain("482193");
        (await ScalarAsync<long>("SELECT count(*) FROM notifications.credit_transactions")).ShouldBe(0);
    }

    // Kural: canli-ortam.md § WhatsApp'ı açma — deneme sırasında WhatsApp yalnız izin listesindeki numaraya gider, diğerleri
    // aynı çalışmada SMS alır ve WhatsApp kontörü düşmez (T-177).
    [Fact]
    public async Task DuringATrial_OnlyAllowedRecipientsGetWhatsApp_OthersGetSms()
    {
        await using var services = Services(allowed: "+905550000002");
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|Sms|Sent|1|");
        (await ScalarAsync<long>("SELECT count(*) FROM infra.dev_sms_log WHERE sender = 'WhatsApp'")).ShouldBe(0);

        await EnqueueAsync(services, Reminder() with { PhoneE164 = "+905550000002" });
        await DispatchAsync(services);

        (await ScalarAsync<long>("SELECT count(*) FROM infra.dev_sms_log WHERE sender = 'WhatsApp'")).ShouldBe(1);
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(8);
    }

    [Fact]
    public async Task EventWithoutTemplate_GoesBySms_WhenSmsIsOn()
    {
        await using var services = Services();
        await GrantAsync(services, 10);
        await EnqueueAsync(services, WalkIn());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("Sms|Sms|Sent|1|");
    }

    [Fact]
    public async Task EventWithoutTemplate_IsSkipped_WhenSmsIsOff()
    {
        await using var services = Services(smsOn: false);
        await GrantAsync(services, 10);
        await EnqueueAsync(services, WalkIn());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("Sms|-|Skipped|0|sms_disabled");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(10);
    }

    [Theory]
    [InlineData(WhatsAppSendStatus.Rejected)]
    [InlineData(WhatsAppSendStatus.Failed)]
    public async Task WhatsAppError_FallsBackToSmsInTheSameRun_WhenSmsIsOn(WhatsAppSendStatus status)
    {
        await using var services = Services(sender: new StubWhatsAppSender(status));
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|Sms|Sent|1|");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(9, "yalnız giden mesaj kontör düşer");
    }

    [Fact]
    public async Task TransientWhatsAppError_IsRetriedWithBackoff_WhenSmsIsOff()
    {
        var sender = new StubWhatsAppSender(WhatsAppSendStatus.Failed);
        await using var services = Services(smsOn: false, sender);
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);
        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Pending|0|whatsapp_test");

        sender.Status = WhatsAppSendStatus.Accepted;
        ((FakeClock)services.GetRequiredService<IClock>()).Advance(Duration.FromSeconds(30));
        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|1|");
        sender.Sent.Count.ShouldBe(2);
    }

    // Kural: Verimor'un dakikalık istek sınırı (T-177). Sınıra takılan mesaj SMS'e düşmez ve deneme sayılmaz: bir dakika sonra
    // WhatsApp'tan yeniden denenir. Kontör yalnız giden mesajda düşer.
    [Fact]
    public async Task ThrottledWhatsApp_IsPostponedOneMinute_NotSentBySms()
    {
        var sender = new StubWhatsAppSender(WhatsAppSendStatus.Throttled);
        await using var services = Services(sender: sender);
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Pending|0|");
        (await ScalarAsync<int>("SELECT attempt_count FROM notifications.notification_outbox")).ShouldBe(0);
        (await ScalarAsync<long>("SELECT count(*) FROM infra.dev_sms_log")).ShouldBe(0);

        sender.Status = WhatsAppSendStatus.Accepted;
        var clock = (FakeClock)services.GetRequiredService<IClock>();
        clock.Advance(Duration.FromSeconds(59));
        await DispatchAsync(services);
        sender.Sent.Count.ShouldBe(1, "bir dakika dolmadan yeniden denenmez");

        clock.Advance(Duration.FromSeconds(1));
        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|1|");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(9);
    }

    // Kural: doğrulama kodu beklemez (süresi 3 dakika): sınıra takılırsa SMS açıksa aynı çalışmada SMS'ten gider.
    [Fact]
    public async Task ThrottledOtpCode_GoesBySmsAtOnce_WhenSmsIsOn()
    {
        await using var services = Services(sender: new StubWhatsAppSender(WhatsAppSendStatus.Throttled));
        await EnqueueAsync(services, Otp());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|Sms|Sent|0|");
    }

    [Fact]
    public async Task ThrottledOtpCode_WaitsForWhatsApp_WhenSmsIsOff()
    {
        await using var services = Services(smsOn: false, new StubWhatsAppSender(WhatsAppSendStatus.Throttled));
        await EnqueueAsync(services, Otp());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Pending|0|");
    }

    [Fact]
    public async Task RejectedWhatsApp_FailsPermanently_WhenSmsIsOff()
    {
        await using var services = Services(smsOn: false, new StubWhatsAppSender(WhatsAppSendStatus.Rejected));
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Failed|0|whatsapp_test");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(10);
    }

    [Fact]
    public async Task ZeroCredits_SkipsWhatsApp_AndDoesNotCallTheProvider()
    {
        var sender = new StubWhatsAppSender(WhatsAppSendStatus.Accepted);
        await using var services = Services(sender: sender);
        await EnqueueAsync(services, Reminder());

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Skipped|0|insufficient_credits");
        sender.Sent.ShouldBeEmpty();
    }

    [Fact]
    public async Task Delivered_IsRecordedWithTheProviderTime()
    {
        await using var services = Services(sender: new StubWhatsAppSender(WhatsAppSendStatus.Accepted)
        {
            Delivery = new WhatsAppDelivery(WhatsAppDeliveryStatus.Delivered, Instant.FromUtc(2026, 11, 20, 9, 0, 5)),
        });
        await SendReminderAsync(services);

        await PollAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|1|");
        (await ScalarAsync<string>("SELECT to_char(delivered_utc AT TIME ZONE 'UTC', 'YYYY-MM-DD HH24:MI:SS') FROM notifications.notification_outbox"))
            .ShouldBe("2026-11-20 09:00:05");
    }

    [Fact]
    public async Task Undelivered_FallsBackToSms_AndRefundsTheCredit_WhenSmsIsOn()
    {
        await using var services = Services(sender: Undelivered());
        await SendReminderAsync(services);

        await PollAsync(services);
        (await OutboxAsync()).ShouldBe("Sms|-|Pending|0|whatsapp_undelivered");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(10);

        await DispatchAsync(services);

        (await OutboxAsync()).ShouldBe("Sms|Sms|Sent|1|");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(9);
    }

    [Fact]
    public async Task Undelivered_Fails_AndRefundsOnce_WhenSmsIsOff()
    {
        await using var services = Services(smsOn: false, Undelivered());
        await SendReminderAsync(services);

        await PollAsync(services);
        await PollAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Failed|0|whatsapp_undelivered");
        (await ScalarAsync<long>("SELECT sum(amount) FROM notifications.credit_transactions")).ShouldBe(10);
    }

    [Fact]
    public async Task UndeliveredOtpCode_IsNotResentBySms()
    {
        await using var services = Services(sender: Undelivered());
        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);

        await PollAsync(services);

        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|-|Failed|0|whatsapp_undelivered");
    }

    // Kural: bildirimler.md § Kanal planı — önceki kodu WhatsApp'tan teslim edilemeyen kişinin sonraki kodu SMS açıkken
    // doğrudan SMS'ten gider (T-176 (10), T-177; OtpSmsAfterUndeliveredWhatsAppHours).
    [Fact]
    public async Task NextOtpCode_GoesBySms_AfterThePreviousOneWasUndeliveredByWhatsApp()
    {
        var sender = Undelivered();
        await using var services = Services(sender: sender);
        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);
        await PollAsync(services);

        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);

        sender.Sent.Count.ShouldBe(1);
        (await LatestOutboxAsync()).ShouldBe("WhatsApp,Sms|Sms|Sent|0|");
        (await ScalarAsync<string>("SELECT sender FROM infra.dev_sms_log")).ShouldBe("OMVILA");
    }

    [Fact]
    public async Task NextOtpCode_TriesWhatsAppAgain_OnceTheWindowHasPassed()
    {
        var sender = Undelivered();
        await using var services = Services(sender: sender);
        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);
        await PollAsync(services);
        ((FakeClock)services.GetRequiredService<IClock>()).Advance(
            Duration.FromHours(Omvila.SharedKernel.PlatformDefaults.OtpSmsAfterUndeliveredWhatsAppHours) + Duration.FromMinutes(1));

        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);

        sender.Sent.Count.ShouldBe(2);
        (await LatestOutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|0|");
    }

    [Fact]
    public async Task NextOtpCode_StaysOnWhatsApp_WhenSmsIsOff()
    {
        var sender = Undelivered();
        await using var services = Services(smsOn: false, sender: sender);
        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);
        await PollAsync(services);

        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);

        sender.Sent.Count.ShouldBe(2);
        (await LatestOutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|0|");
    }

    [Fact]
    public async Task OtpCodeToAnotherPhone_IsNotAffected_ByAnUndeliveredCode()
    {
        var sender = Undelivered();
        await using var services = Services(sender: sender);
        await EnqueueAsync(services, Otp());
        await DispatchAsync(services);
        await PollAsync(services);

        await EnqueueAsync(services, Otp() with { PhoneE164 = "+905550000002" });
        await DispatchAsync(services);

        sender.Sent.Count.ShouldBe(2);
        (await LatestOutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|0|");
    }

    [Fact]
    public async Task PendingDelivery_IsAskedAgain_OnlyWithinTheWindow()
    {
        var sender = new StubWhatsAppSender(WhatsAppSendStatus.Accepted) { Delivery = new WhatsAppDelivery(WhatsAppDeliveryStatus.Pending) };
        await using var services = Services(sender: sender);
        await SendReminderAsync(services);

        await PollAsync(services);
        await PollAsync(services);
        sender.StatusCalls.ShouldBe(2);

        ((FakeClock)services.GetRequiredService<IClock>()).Advance(Duration.FromHours(25));
        await PollAsync(services);

        sender.StatusCalls.ShouldBe(2);
        (await OutboxAsync()).ShouldBe("WhatsApp,Sms|WhatsApp|Sent|1|");
    }

    private static StubWhatsAppSender Undelivered() => new(WhatsAppSendStatus.Accepted)
    {
        Delivery = new WhatsAppDelivery(WhatsAppDeliveryStatus.Failed, FailureReason: "whatsapp_undelivered"),
    };

    private static async Task SendReminderAsync(IServiceProvider services)
    {
        await GrantAsync(services, 10);
        await EnqueueAsync(services, Reminder());
        await DispatchAsync(services);
    }

    private static async Task PollAsync(IServiceProvider services) =>
        (await services.GetRequiredService<JobRunner>().RunOnceAsync(typeof(PollWhatsAppDeliveries), Ct)).ShouldBe(JobOutcome.Succeeded);

    private static SmsNotification Reminder() => new(
        NotificationEvents.AppointmentReminder,
        Phone,
        new Dictionary<string, string>(StringComparer.Ordinal) { ["saat"] = "14:30", ["salon"] = "Kuaför Defne", ["bağlantı"] = "omvila.com/r/AbCdEfGh12" },
        BrandA,
        NotificationReference.ForAppointment(Guid.Parse("0193a8f0-0000-7000-8000-0000000000a1")),
        Variant: "same_day");

    private static SmsNotification WalkIn() => new(
        NotificationEvents.WalkInAlmostTurn, Phone, new Dictionary<string, string>(StringComparer.Ordinal) { ["salon"] = "Kuaför Defne" }, BrandA);

    private static SmsNotification Otp() => new(
        NotificationEvents.OtpCode, Phone, new Dictionary<string, string>(StringComparer.Ordinal) { ["kod"] = "482193" });

    private ServiceProvider Services(bool smsOn = true, StubWhatsAppSender? sender = null, string allowed = "")
    {
        var settings = db.Settings();
        var configuration = new ConfigurationBuilder().AddInMemoryCollection(settings).Build();
        return db.CreateServices(configure: services =>
        {
            services.AddNotificationsModule(configuration).AddCustomersModule().AddTenancyModule(configuration);
            services.Configure<WhatsAppOptions>(o =>
            {
                o.Provider = WhatsAppOptions.FakeProvider;
                o.AllowedRecipients = allowed;
            });
            if (!smsOn)
            {
                services.Configure<Omvila.Infrastructure.Sms.SmsOptions>(o => o.Provider = string.Empty);
            }

            if (sender is not null)
            {
                services.AddScoped<IWhatsAppSender>(_ => sender);
            }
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

    private static Task GrantAsync(IServiceProvider services, int credits) =>
        InBrandAsync(services, sp => sp.GetRequiredService<ICreditLedger>().GrantAsync(BrandA, credits, "Test", null, Ct));

    private static Task EnqueueAsync(IServiceProvider services, SmsNotification notification) =>
        InBrandAsync(services, sp => sp.GetRequiredService<INotificationOutbox>().EnqueueSmsAsync(notification, Ct));

    private static async Task DispatchAsync(IServiceProvider services) =>
        (await services.GetRequiredService<JobRunner>().RunOnceAsync(typeof(DispatchNotifications), Ct)).ShouldBe(JobOutcome.Succeeded);

    /// <summary>plan|kullanılan kanal|durum|kontör|hata.</summary>
    private Task<string> OutboxAsync() => ScalarAsync<string>("""
        SELECT array_to_string(channel_plan, ',') || '|' || coalesce(channel_used, '-') || '|' || status || '|' || credits_consumed || '|' || coalesce(failure_reason, '')
        FROM notifications.notification_outbox
        """);

    /// <summary>Son yazılan satır: plan|kullanılan kanal|durum|kontör|hata.</summary>
    private Task<string> LatestOutboxAsync() => ScalarAsync<string>("""
        SELECT array_to_string(channel_plan, ',') || '|' || coalesce(channel_used, '-') || '|' || status || '|' || credits_consumed || '|' || coalesce(failure_reason, '')
        FROM notifications.notification_outbox ORDER BY id DESC LIMIT 1
        """);

    private async Task<T> ScalarAsync<T>(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(Ct);
        await using var command = new NpgsqlCommand(sql, connection);
        return (T)(await command.ExecuteScalarAsync(Ct))!;
    }

    private sealed class StubWhatsAppSender(WhatsAppSendStatus status) : IWhatsAppSender
    {
        public WhatsAppSendStatus Status { get; set; } = status;

        public ConcurrentQueue<WhatsAppMessage> Sent { get; } = new();

        public WhatsAppDelivery? Delivery { get; init; }

        public int StatusCalls { get; private set; }

        public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
            IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct)
        {
            StatusCalls++;
            return Task.FromResult<IReadOnlyDictionary<string, WhatsAppDelivery>>(Delivery is null
                ? new Dictionary<string, WhatsAppDelivery>(StringComparer.Ordinal)
                : messageIds.ToDictionary(id => id, _ => Delivery, StringComparer.Ordinal));
        }

        public Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
        {
            Sent.Enqueue(message);
            return Task.FromResult(Status == WhatsAppSendStatus.Accepted
                ? new WhatsAppSendResult(Status, "stub-1")
                : new WhatsAppSendResult(Status, FailureReason: "whatsapp_test"));
        }
    }
}
