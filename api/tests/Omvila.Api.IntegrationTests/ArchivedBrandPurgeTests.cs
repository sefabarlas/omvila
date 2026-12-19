using Npgsql;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: kisisel-veri-envanteri.md § 7 E5, § 8 "Arşivlenmiş marka verisi"; veri işleme eki varsayım 5 (arşivden sonra en geç
// 90 gün içinde salonun müşteri ve personel verisi silinir veya anonimleşir; ürün sahibi onayı 2026-12-19: anonimleştirme,
// personel dahil; 2026-12-19 ikinci karar: işletme iletişim bilgileri, adres, görseller ve kapora hesabı silinir, fatura
// alanları (unvan, vergi) kalır; başka markada üyeliği ve platform rolü olmayan kullanıcının hesabı anonimleşir); sureler-ve-ayarlar.md ArchivedBrandDeletionDays; guvenlik-kvkk.md § Anonimleştirme. OMVILA'nın kendi abonelik
// ve fatura kayıtları (VUK) ile rıza kayıtları (H-03) dokunulmaz.
// Saat 2026-11-25 09:00 UTC.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ArchivedBrandPurgeTests(PostgresFixture db) : IAsyncLifetime
{
    private const string PurgeJob = "Omvila.Modules.Platform.Jobs.PurgeArchivedBrandData, Omvila.Modules.Platform";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private Brand _defne = null!;
    private Brand _kaan = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        await ExecAsync("TRUNCATE scheduling.walk_in_tickets;");
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _defne = await SetUpBrandAsync("+905324187705", "Kuaför Defne", "+905383333301", "Derya Şahin", "+905550002118");
        _kaan = await SetUpBrandAsync("+905330000001", "Berber Kaan", "+905383333302", "Selin Öztürk", "+905550004418");
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Purge_AnonymizesCustomersAndStaffOfBrandArchived90DaysAgo_LeavesOtherBrandsAndOwnRecords()
    {
        await ArchiveAsync(_defne, daysAgo: 91);

        await _api.RunJobAsync(PurgeJob);

        var d = _defne.Id;
        (await _api.ScalarAsync<string>($"SELECT string_agg(display_name || '/' || coalesce(notes, '-') || '/' || (anonymized_utc IS NOT NULL), ',') FROM customers.brand_customers WHERE brand_id = '{d}'"))
            .ShouldBe("Silinmiş müşteri/-/true", "kart KVKK silmesiyle aynı yoldan anonimleşir");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM customers.brand_customers b JOIN customers.customers c ON c.id = b.customer_id WHERE b.brand_id = '{d}' AND c.phone_e164 = '+905550002118'"))
            .ShouldBe(0L, "gerçek kişiyle bağ kopar");
        (await _api.ScalarAsync<string>($"SELECT coalesce(string_agg(customer_name, ','), '') FROM scheduling.walk_in_tickets WHERE brand_id = '{d}'"))
            .ShouldBe("Silinmiş müşteri", "karta bağlı bilet anonimleşir, karta bağlı olmayan bilet silinir");
        (await _api.ScalarAsync<string>($"SELECT string_agg(full_name || '/' || coalesce(title, '-') || '/' || coalesce(bio, '-') || '/' || is_active, ',' ORDER BY full_name) FROM tenancy.staff WHERE brand_id = '{d}'"))
            .ShouldBe("Silinmiş personel/-/-/false,Silinmiş personel/-/-/false", "sahip dahil personel anonimleşir");
        (await _api.ScalarAsync<bool>($"SELECT bool_and(note IS NULL) FROM tenancy.time_offs WHERE brand_id = '{d}'")).ShouldBeTrue("izin notu boşalır");
        (await _api.ScalarAsync<string>($"SELECT string_agg(DISTINCT status, ',') FROM identity.user_memberships WHERE brand_id = '{d}'")).ShouldBe("Disabled");
        (await _api.ScalarAsync<string>($"SELECT string_agg(coalesce(recipient_phone, '-') || '/' || payload::text || '/' || coalesce(rendered_body, '-') || '/' || status, ',' ORDER BY status) FROM notifications.notification_outbox WHERE brand_id = '{d}'"))
            .ShouldBe("-/{}/-/Cancelled,-/{}/-/Sent", "bekleyen bildirim iptal olur; telefon, değerler ve metin silinir, satır ve sayaç kalır");
        (await _api.ScalarAsync<long>($"SELECT (SELECT count(*) FROM notifications.in_app_notifications WHERE brand_id = '{d}') + (SELECT count(*) FROM notifications.customer_notifications WHERE brand_id = '{d}')"))
            .ShouldBe(0L, "panel ve uygulama bildirimleri silinir");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM customers.consent_records WHERE brand_id = '{d}'")).ShouldBe(_defne.Consents, "rıza kaydı silinmez (H-03)");
        (await _api.ScalarAsync<string>($"SELECT concat_ws('/', coalesce(phone, '-'), coalesce(email, '-'), coalesce(instagram, '-'), coalesce(website, '-'), coalesce(logo_url, '-'), coalesce(short_description, '-'), gallery::text, legal_name, tax_office, tax_number) FROM tenancy.brands WHERE id = '{d}'"))
            .ShouldBe("-/-/-/-/-/-/[]/Defne Kaya Güzellik/Kadıköy/1234567890", "iletişim, görseller silinir; fatura alanları VUK süresince kalır");
        (await _api.ScalarAsync<string>($"SELECT string_agg(concat_ws('/', address_line, district, city, coalesce(postal_code, '-'), coalesce(phone, '-'), coalesce(email, '-'), coalesce(latitude::text, '-')), ',') FROM tenancy.branches WHERE brand_id = '{d}'"))
            .ShouldBe("///-/-/-/-");
        (await _api.ScalarAsync<bool>($"SELECT pre_appointment_note IS NULL FROM tenancy.booking_page_settings WHERE brand_id = '{d}'")).ShouldBeTrue();
        (await _api.ScalarAsync<string>($"SELECT string_agg(left(coalesce(u.phone_e164, '-'), 4) || '/' || coalesce(u.full_name, '-'), ',' ORDER BY u.full_name NULLS FIRST) FROM identity.users u JOIN identity.user_memberships m ON m.user_id = u.id WHERE m.brand_id = '{d}'"))
            .ShouldBe("+000/-,+000/-", "sahibin ve personelin giriş hesabı anonimleşir (v1'de kullanıcı tek markaya üyedir)");
        (await _api.ScalarAsync<string>($"SELECT status FROM platform.subscriptions WHERE brand_id = '{d}'")).ShouldBe("Cancelled", "OMVILA'nın abonelik kaydı kalır");
        (await _api.ScalarAsync<bool>($"SELECT brand_data_erased_utc = '{_factory.Clock.GetCurrentInstant()}' FROM platform.subscriptions WHERE brand_id = '{d}'")).ShouldBeTrue();
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM platform.audit_logs WHERE brand_id = '{d}' AND action = 'Anonymize' AND actor_type = 'System' AND entity_type = 'Brand'"))
            .ShouldBe(1L);

        await AssertUntouchedAsync(_kaan, "Selin Öztürk");
    }

    [Fact]
    public async Task Purge_WaitsUntilArchivedBrandDeletionDays()
    {
        await ArchiveAsync(_defne, daysAgo: 89);

        await _api.RunJobAsync(PurgeJob);

        await AssertUntouchedAsync(_defne, "Derya Şahin");
        (await _api.ScalarAsync<bool>($"SELECT brand_data_erased_utc IS NULL FROM platform.subscriptions WHERE brand_id = '{_defne.Id}'")).ShouldBeTrue();
    }

    [Fact]
    public async Task Purge_RunsOncePerBrand()
    {
        await ArchiveAsync(_defne, daysAgo: 91);
        await _api.RunJobAsync(PurgeJob);
        var first = _factory.Clock.GetCurrentInstant();
        _factory.Clock.Advance(NodaTime.Duration.FromDays(1));

        await _api.RunJobAsync(PurgeJob);

        (await _api.ScalarAsync<long>($"SELECT count(*) FROM platform.audit_logs WHERE brand_id = '{_defne.Id}' AND entity_type = 'Brand' AND action = 'Anonymize'")).ShouldBe(1L);
        (await _api.ScalarAsync<bool>($"SELECT brand_data_erased_utc = '{first}' FROM platform.subscriptions WHERE brand_id = '{_defne.Id}'")).ShouldBeTrue("ilk silme anı kalır");
    }

    private async Task AssertUntouchedAsync(Brand brand, string customerName)
    {
        var b = brand.Id;
        (await _api.ScalarAsync<string>($"SELECT string_agg(coalesce(display_name, '-') || '/' || coalesce(notes, '-'), ',') FROM customers.brand_customers WHERE brand_id = '{b}'"))
            .ShouldBe($"{customerName}/Uzun saç", "karta dokunulmaz");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM scheduling.walk_in_tickets WHERE brand_id = '{b}'")).ShouldBe(2L);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM tenancy.staff WHERE brand_id = '{b}' AND full_name = 'Silinmiş personel'")).ShouldBe(0L);
        (await _api.ScalarAsync<bool>($"SELECT bool_and(note IS NOT NULL) FROM tenancy.time_offs WHERE brand_id = '{b}'")).ShouldBeTrue();
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.notification_outbox WHERE brand_id = '{b}' AND recipient_phone IS NOT NULL")).ShouldBe(2L);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.in_app_notifications WHERE brand_id = '{b}'")).ShouldBe(1L);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.customer_notifications WHERE brand_id = '{b}'")).ShouldBe(1L);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM identity.user_memberships WHERE brand_id = '{b}' AND status = 'Disabled'")).ShouldBe(0L);
        (await _api.ScalarAsync<string>($"SELECT concat_ws('/', phone, email, legal_name) FROM tenancy.brands WHERE id = '{b}'")).ShouldBe("+902161234567/salon@example.com/Defne Kaya Güzellik");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM tenancy.branches WHERE brand_id = '{b}' AND phone IS NOT NULL")).ShouldBe(1L);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM identity.users u JOIN identity.user_memberships m ON m.user_id = u.id WHERE m.brand_id = '{b}' AND u.phone_e164 LIKE '+000%'")).ShouldBe(0L);
    }

    private async Task<Brand> SetUpBrandAsync(string ownerPhone, string businessName, string staffPhone, string customerName, string customerPhone)
    {
        var token = await _api.SignupAsync(ownerPhone, businessName);
        var session = (await _api.GetAsync("/api/v1/manage/session", token)).Body;
        var brandId = Guid.Parse(session.GetProperty("brand").GetProperty("id").GetString()!);
        var branch = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var ownerStaff = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var staff = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/manage/staff",
            new { fullName = "Deniz Kara", phone = staffPhone, role = "Staff", calendarColor = "#2F5D8A", branchIds = new[] { branch }, sendInvite = false },
            token, Key());
        staff.Status.ShouldBe(201, staff.Body.ToString());

        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName = customerName, phone = customerPhone, notes = "Uzun saç" }, token, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        var card = created.Body.GetProperty("id").GetString()!;
        var customerId = await _api.ScalarAsync<Guid>($"SELECT customer_id FROM customers.brand_customers WHERE id = '{card}'");
        await AddTicketAsync(token, branch, "Kapıdan Gelen", "+905550009918");
        var linked = await AddTicketAsync(token, branch, customerName, customerPhone);
        await ExecAsync($"UPDATE scheduling.walk_in_tickets SET brand_customer_id = '{card}' WHERE id = '{linked}';");

        var userId = await _api.ScalarAsync<Guid>($"SELECT user_id FROM identity.user_memberships WHERE brand_id = '{brandId}' AND role = 'Owner'");
        await ExecAsync($"""
            UPDATE tenancy.staff SET title = 'Kuaför', bio = 'Kadıköy''de 10 yıl' WHERE brand_id = '{brandId}';
            UPDATE tenancy.brands SET phone = '+902161234567', email = 'salon@example.com', instagram = 'kuafordefne', website = 'https://example.com',
                logo_url = 'https://api.example.com/api/v1/public/brand-logos/logo.png', short_description = 'Kadıköy''de saç bakımı',
                legal_name = 'Defne Kaya Güzellik', tax_office = 'Kadıköy', tax_number = '1234567890' WHERE id = '{brandId}';
            UPDATE tenancy.branches SET phone = '+902161234567', email = 'sube@example.com', postal_code = '34710', latitude = 40.99, longitude = 29.02 WHERE brand_id = '{brandId}';
            UPDATE tenancy.booking_page_settings SET pre_appointment_note = 'Randevudan 5 dakika önce gelin' WHERE brand_id = '{brandId}';
            INSERT INTO tenancy.time_offs (id, brand_id, staff_id, type, start_utc, end_utc, is_all_day, note, created_utc)
            VALUES (gen_random_uuid(), '{brandId}', '{ownerStaff}', 'Sick', '2026-08-01T06:00:00Z', '2026-08-01T15:00:00Z', true, 'Doktor raporu', '2026-07-30T08:00:00Z');
            INSERT INTO notifications.notification_outbox (id, brand_id, event_code, category, recipient_type, recipient_phone, channel_plan, channel_used, payload, rendered_body, scheduled_utc, status, attempt_count, credits_consumed, created_utc)
            VALUES (gen_random_uuid(), '{brandId}', 'appointment.reminder', 'Transactional', 'Phone', '{customerPhone}', '{"{Sms}"}', 'Sms', '{"{\"ad\": \"Derya\"}"}', 'Derya Hanım, yarın 10:00', '2026-08-01T09:00:00Z', 'Sent', 1, 1, '2026-08-01T08:00:00Z'),
                   (gen_random_uuid(), '{brandId}', 'appointment.reminder', 'Transactional', 'Phone', '{customerPhone}', '{"{Sms}"}', NULL, '{"{\"ad\": \"Derya\"}"}', NULL, '2027-03-01T09:00:00Z', 'Pending', 0, 0, '2026-08-01T08:00:00Z');
            INSERT INTO notifications.in_app_notifications (id, brand_id, user_id, event_code, title, body, target_type, created_utc)
            VALUES (gen_random_uuid(), '{brandId}', '{userId}', 'staff.appointment_requested', 'Yeni talep', '{customerName}', 'Appointment', '2026-08-01T00:00:00Z');
            INSERT INTO notifications.customer_notifications (id, customer_id, brand_id, event_code, title, body, target_type, created_utc)
            VALUES (gen_random_uuid(), '{customerId}', '{brandId}', 'appointment.reminder', 'Hatırlatma', 'Yarın 10:00', 'Appointment', '2026-08-01T00:00:00Z');
            """);
        var consents = await _api.ScalarAsync<long>($"SELECT count(*) FROM customers.consent_records WHERE brand_id = '{brandId}'");
        return new Brand(brandId, consents);
    }

    // AdvanceSubscriptionStatuses'ın arşiv adımının bıraktığı durum (SubscriptionTests): abonelik Cancelled, marka Archived.
    private Task ArchiveAsync(Brand brand, int daysAgo) => ExecAsync($"""
        UPDATE platform.subscriptions SET status = 'Cancelled', cancelled_on = DATE '2026-11-25' - {daysAgo + 30},
            brand_archived_utc = TIMESTAMPTZ '2026-11-25T09:00:00Z' - INTERVAL '{daysAgo} days' WHERE brand_id = '{brand.Id}';
        UPDATE tenancy.brands SET status = 'Archived' WHERE id = '{brand.Id}';
        """);

    private async Task<string> AddTicketAsync(string token, string branch, string fullName, string? phone)
    {
        var ticket = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/walk-in-tickets", new { branchId = branch, fullName, phone }, token, Key());
        ticket.Status.ShouldBe(201, ticket.Body.ToString());
        return ticket.Body.GetProperty("id").GetString()!;
    }

    private async Task ExecAsync(string sql)
    {
        await using var connection = await db.OpenMigratorConnectionAsync(TestContext.Current.CancellationToken);
        await using var command = new NpgsqlCommand(sql, connection);
        await command.ExecuteNonQueryAsync(TestContext.Current.CancellationToken);
    }

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };

    private sealed record Brand(Guid Id, long Consents);
}
