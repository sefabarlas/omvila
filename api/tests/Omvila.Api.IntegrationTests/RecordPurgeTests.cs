using Npgsql;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: guvenlik-kvkk.md § Saklama; kisisel-veri-envanteri.md § 7 E1, E2, E4; sureler-ve-ayarlar.md § KVKK ve saklama
// (OutboxRetentionDays, NotificationInboxRetentionDays, ExpiredCredentialRetentionDays, InactiveDeviceRetentionDays,
// LaunchNotificationRetentionYears, ProcessedEventRetentionDays, DevSmsLogRetentionDays, WalkInTicketRetentionDays,
// JobRunRetentionDays); T-169.
// Saat 2026-11-25 09:00 UTC.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class RecordPurgeTests(PostgresFixture db) : IAsyncLifetime
{
    private const string PurgeJob = "Omvila.Infrastructure.Retention.PurgeExpiredRecords, Omvila.Infrastructure";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private Guid _brandId;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        await ExecAsync("TRUNCATE scheduling.walk_in_tickets, infra.dev_sms_log, infra.processed_events;");
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        _merkez = (await _api.GetAsync("/api/v1/manage/session", _token)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _brandId = await _api.ScalarAsync<Guid>("SELECT id FROM tenancy.brands LIMIT 1");
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Purge_ClearsSentNotificationBodiesAfter180Days_KeepsCountersAndPendingRows()
    {
        await ExecAsync($"""
            INSERT INTO notifications.notification_outbox (id, brand_id, event_code, category, recipient_type, recipient_phone, channel_plan, channel_used, payload, rendered_body, scheduled_utc, status, attempt_count, credits_consumed, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-000000000001', '{_brandId}', 'appointment.reminder', 'Transactional', 'Phone', '+905550002118', '{"{Sms}"}', 'Sms', '{"{\"ad\": \"Derya\"}"}', 'Derya Hanım, yarın 10:00', '2026-05-01T09:00:00Z', 'Sent', 1, 1, '2026-05-01T08:00:00Z'),
                   ('0193a8f0-0000-7000-8000-000000000002', '{_brandId}', 'appointment.reminder', 'Transactional', 'Phone', '+905550002118', '{"{Sms}"}', NULL, '{"{\"ad\": \"Derya\"}"}', NULL, '2026-05-01T09:00:00Z', 'Pending', 0, 0, '2026-05-01T08:00:00Z'),
                   ('0193a8f0-0000-7000-8000-000000000003', '{_brandId}', 'appointment.reminder', 'Transactional', 'Phone', '+905550002118', '{"{Sms}"}', 'Sms', '{"{\"ad\": \"Derya\"}"}', 'Derya Hanım, yarın 10:00', '2026-11-01T09:00:00Z', 'Sent', 1, 1, '2026-11-01T08:00:00Z');
            """);

        await _api.RunJobAsync(PurgeJob);

        (await _api.ScalarAsync<string>("SELECT concat_ws('/', coalesce(recipient_phone, '-'), payload::text, coalesce(rendered_body, '-'), status, credits_consumed) FROM notifications.notification_outbox WHERE id = '0193a8f0-0000-7000-8000-000000000001'"))
            .ShouldBe("-/{}/-/Sent/1", "telefon, değerler ve metin silinir; durum ve kontör kalır");
        (await _api.ScalarAsync<bool>("SELECT recipient_phone IS NOT NULL FROM notifications.notification_outbox WHERE id = '0193a8f0-0000-7000-8000-000000000002'"))
            .ShouldBeTrue("bekleyen satıra dokunulmaz");
        (await _api.ScalarAsync<bool>("SELECT rendered_body IS NOT NULL FROM notifications.notification_outbox WHERE id = '0193a8f0-0000-7000-8000-000000000003'"))
            .ShouldBeTrue("180 gün dolmadı");
    }

    [Fact]
    public async Task Purge_DeletesExpiredCredentials_InboxNotifications_InactiveDevices_LaunchConsents_ProcessedEvents_DevSms()
    {
        var card = await CreateCustomerAsync("Derya Şahin", "+905550002118");
        var customerId = await _api.ScalarAsync<Guid>($"SELECT customer_id FROM customers.brand_customers WHERE id = '{card}'");
        var userId = await _api.ScalarAsync<Guid>("SELECT id FROM identity.users LIMIT 1");
        await ExecAsync($"""
            INSERT INTO identity.otp_challenges (id, phone_e164, purpose, code_hash, created_utc, expires_utc, attempt_count, delivered)
            VALUES ('0193a8f0-0000-7000-8000-0000000000a1', '+905550002118', 'PublicBooking', 'x', '2026-10-01T00:00:00Z', '2026-10-01T00:05:00Z', 0, true),
                   ('0193a8f0-0000-7000-8000-0000000000a2', '+905550002118', 'PublicBooking', 'x', '2026-11-20T00:00:00Z', '2026-11-20T00:05:00Z', 0, true);
            INSERT INTO identity.refresh_tokens (id, user_id, audience, family_id, token_hash, client_type, remember_device, created_utc, expires_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000b1', '{userId}', 'manage', '0193a8f0-0000-7000-8000-0000000000b1', 'old', 'Web', false, '2026-09-01T00:00:00Z', '2026-10-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-0000000000b2', '{userId}', 'manage', '0193a8f0-0000-7000-8000-0000000000b2', 'recent', 'Web', false, '2026-11-01T00:00:00Z', '2026-11-20T00:00:00Z');
            INSERT INTO identity.trusted_devices (id, phone_e164, token_hash, verified_otp_id, created_utc, expires_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000d1', '+905550002118', 'old', '0193a8f0-0000-7000-8000-0000000000a1', '2026-08-01T00:00:00Z', '2026-10-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-0000000000d2', '+905550002118', 'recent', '0193a8f0-0000-7000-8000-0000000000a2', '2026-11-20T00:00:00Z', '2026-12-20T00:00:00Z');
            INSERT INTO notifications.in_app_notifications (id, brand_id, user_id, event_code, title, body, target_type, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000e1', '{_brandId}', '{userId}', 'staff.appointment_requested', 'Yeni talep', 'Derya Şahin', 'Appointment', '2026-05-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-0000000000e2', '{_brandId}', '{userId}', 'staff.appointment_requested', 'Yeni talep', 'Derya Şahin', 'Appointment', '2026-11-01T00:00:00Z');
            INSERT INTO notifications.customer_notifications (id, customer_id, brand_id, event_code, title, body, target_type, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-0000000000f1', '{customerId}', '{_brandId}', 'appointment.reminder', 'Hatırlatma', 'Yarın 10:00', 'Appointment', '2026-05-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-0000000000f2', '{customerId}', '{_brandId}', 'appointment.reminder', 'Hatırlatma', 'Yarın 10:00', 'Appointment', '2026-11-01T00:00:00Z');
            INSERT INTO notifications.devices (id, brand_id, owner_type, owner_id, app, platform, push_token, app_version, is_active, last_seen_utc, created_utc)
            VALUES ('0193a8f0-0000-7000-8000-000000000101', NULL, 'Customer', '{customerId}', 'Customer', 'Android', 'pasif-eski', '1.0.0', false, '2026-10-01T00:00:00Z', '2026-01-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-000000000102', NULL, 'Customer', '{customerId}', 'Customer', 'Android', 'pasif-yeni', '1.0.0', false, '2026-11-20T00:00:00Z', '2026-01-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-000000000103', NULL, 'Customer', '{customerId}', 'Customer', 'Android', 'aktif-eski', '1.0.0', true, '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z');
            INSERT INTO platform.launch_notifications (id, email, consented_utc, consent_version, consent_ip)
            VALUES ('0193a8f0-0000-7000-8000-000000000111', 'eski@ornek.com', '2023-11-01T00:00:00Z', '2026-12-03', '10.0.0.1'),
                   ('0193a8f0-0000-7000-8000-000000000112', 'yeni@ornek.com', '2024-01-01T00:00:00Z', '2026-12-03', '10.0.0.1');
            INSERT INTO infra.outbox_events (id, type, payload, occurred_utc, available_utc, attempts, processed_utc)
            VALUES ('0193a8f0-0000-7000-8000-000000000121', 'Test', '{"{}"}', '2026-10-01T00:00:00Z', '2026-10-01T00:00:00Z', 0, '2026-10-01T00:00:01Z'),
                   ('0193a8f0-0000-7000-8000-000000000122', 'Test', '{"{}"}', '2026-11-20T00:00:00Z', '2026-11-20T00:00:00Z', 0, '2026-11-20T00:00:01Z');
            INSERT INTO infra.processed_events (event_id, handler, processed_utc)
            VALUES ('0193a8f0-0000-7000-8000-000000000121', 'Test', '2026-10-01T00:00:01Z'),
                   ('0193a8f0-0000-7000-8000-000000000122', 'Test', '2026-11-20T00:00:01Z');
            INSERT INTO infra.dev_sms_log (id, phone_e164, sender, body, sent_utc)
            VALUES ('0193a8f0-0000-7000-8000-000000000131', '+905550002118', 'OMVILA', 'Kod 123456', '2026-10-01T00:00:00Z'),
                   ('0193a8f0-0000-7000-8000-000000000132', '+905550002118', 'OMVILA', 'Kod 654321', '2026-11-20T00:00:00Z');
            """);

        await _api.RunJobAsync(PurgeJob);

        (await IdsAsync("identity.otp_challenges", "phone_e164 = '+905550002118'")).ShouldBe("0193a8f0-0000-7000-8000-0000000000a2", "süre dolumundan 30 gün sonra");
        (await IdsAsync("identity.refresh_tokens", "token_hash IN ('old', 'recent')")).ShouldBe("0193a8f0-0000-7000-8000-0000000000b2");
        (await IdsAsync("identity.trusted_devices", "true")).ShouldBe("0193a8f0-0000-7000-8000-0000000000d2");
        (await IdsAsync("notifications.in_app_notifications", "true")).ShouldBe("0193a8f0-0000-7000-8000-0000000000e2", "180 gün");
        (await IdsAsync("notifications.customer_notifications", "true")).ShouldBe("0193a8f0-0000-7000-8000-0000000000f2", "180 gün");
        (await IdsAsync("notifications.devices", "true")).ShouldBe("0193a8f0-0000-7000-8000-000000000102,0193a8f0-0000-7000-8000-000000000103", "yalnız 30 günü geçen pasif cihaz silinir");
        (await IdsAsync("platform.launch_notifications", "true")).ShouldBe("0193a8f0-0000-7000-8000-000000000112", "onaydan 3 yıl");
        (await IdsAsync("infra.outbox_events", "type = 'Test'")).ShouldBe("0193a8f0-0000-7000-8000-000000000122", "işlenmiş olay 30 gün");
        (await _api.ScalarAsync<string>("SELECT string_agg(event_id::text, ',') FROM infra.processed_events WHERE handler = 'Test'")).ShouldBe("0193a8f0-0000-7000-8000-000000000122");
        (await IdsAsync("infra.dev_sms_log", "true")).ShouldBe("0193a8f0-0000-7000-8000-000000000132", "sahte SMS günlüğü 30 gün");
    }

    [Fact]
    public async Task Purge_DeletesJobRunsOlderThan7Days()
    {
        await ExecAsync("""
            INSERT INTO infra.job_runs (id, job_key, started_utc, finished_utc, status)
            VALUES ('0193a8f0-0000-7000-8000-000000000151', 'TestJob', '2026-11-17T08:00:00Z', '2026-11-17T08:00:01Z', 'Succeeded'),
                   ('0193a8f0-0000-7000-8000-000000000152', 'TestJob', '2026-11-19T08:00:00Z', '2026-11-19T08:00:01Z', 'Failed');
            """);

        await _api.RunJobAsync(PurgeJob);

        (await IdsAsync("infra.job_runs", "job_key = 'TestJob'")).ShouldBe("0193a8f0-0000-7000-8000-000000000152", "iş çalışma kaydı 7 gün");
    }

    [Fact]
    public async Task Purge_ClearsRowsOfExpiredImportPreview()
    {
        await ExecAsync($"""
            INSERT INTO customers.customer_imports (id, brand_id, file_name, total_rows, to_create, to_merge, invalid_rows, mapped_columns, errors, rows, status, send_info_sms, created_utc, expires_utc, created, merged)
            VALUES ('0193a8f0-0000-7000-8000-000000000141', '{_brandId}', 'musteriler.csv', 1, 1, 0, 0, 'fullName,phone', '[]', '[{"{\"fullName\": \"Derya Şahin\"}"}]', 'Previewed', false, '2026-11-24T08:00:00Z', '2026-11-24T09:00:00Z', 0, 0),
                   ('0193a8f0-0000-7000-8000-000000000142', '{_brandId}', 'musteriler.csv', 1, 1, 0, 0, 'fullName,phone', '[]', '[{"{\"fullName\": \"Derya Şahin\"}"}]', 'Previewed', false, '2026-11-25T08:30:00Z', '2026-11-25T09:30:00Z', 0, 0);
            """);

        await _api.RunJobAsync(PurgeJob);

        (await _api.ScalarAsync<string>("SELECT string_agg(id::text || ':' || (rows IS NULL)::text, ',' ORDER BY id) FROM customers.customer_imports"))
            .ShouldBe("0193a8f0-0000-7000-8000-000000000141:true,0193a8f0-0000-7000-8000-000000000142:false", "süresi dolan önizlemenin satırları silinir, özet kalır");
    }

    [Fact]
    public async Task Purge_DeletesUnlinkedWalkInTicketsAfter30Days_KeepsLinkedOnes()
    {
        var card = await CreateCustomerAsync("Derya Şahin", "+905550002118");
        var unlinked = await AddTicketAsync("Ece Koç", "+905550003318");
        var linked = await AddTicketAsync("Derya Şahin", "+905550002118");
        var recent = await AddTicketAsync("Selin Öztürk", null);
        await ExecAsync($"""
            UPDATE scheduling.walk_in_tickets SET queue_date = '2026-10-20', status = 'Left' WHERE id IN ('{unlinked}', '{linked}');
            UPDATE scheduling.walk_in_tickets SET brand_customer_id = '{card}' WHERE id = '{linked}';
            UPDATE scheduling.walk_in_tickets SET queue_date = '2026-10-30', brand_customer_id = NULL, status = 'Left' WHERE id = '{recent}';
            """);

        await _api.RunJobAsync(PurgeJob);

        (await _api.ScalarAsync<string>("SELECT string_agg(customer_name, ',' ORDER BY customer_name) FROM scheduling.walk_in_tickets"))
            .ShouldBe("Derya Şahin,Selin Öztürk", "karta bağlı olmayan bilet sıra gününden 30 gün sonra silinir; karta bağlı bilet kartla anonimleşir");
    }

    private async Task<string> AddTicketAsync(string fullName, string? phone)
    {
        var ticket = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/walk-in-tickets", new { branchId = _merkez, fullName, phone }, _token, Key());
        ticket.Status.ShouldBe(201, ticket.Body.ToString());
        return ticket.Body.GetProperty("id").GetString()!;
    }

    private async Task<string> CreateCustomerAsync(string fullName, string phone)
    {
        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName, phone }, _token, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private Task<string> IdsAsync(string table, string where) =>
        _api.ScalarAsync<string>($"SELECT coalesce(string_agg(id::text, ',' ORDER BY id), '') FROM {table} WHERE {where}");

    private async Task ExecAsync(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(TestContext.Current.CancellationToken);
        await using var command = new NpgsqlCommand(sql, connection);
        await command.ExecuteNonQueryAsync(TestContext.Current.CancellationToken);
    }

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };
}
