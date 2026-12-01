using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-140 (ürün sahibi kararı 1 Aralık 2026: müşteri kartı "SMS gönder" şablondan seçmeli, serbest metin yok); kontör
// (yetersizse gönderilmez), salt okunur abonelik 403 subscription_read_only (T-118 (8) K5), sessiz saat (bildirimler.md: müşteri
// hatırlatması 08:00'e kayar; kapora kaydırılmaz), kapora hatırlatması manageRemindDeposit ile aynı (V6, randevu başına bir kez),
// izin customer.view + calendar.view (K) / appointment.deposit.mark; sözleşme manageGetCustomerSmsOptions, manageSendCustomerSms.
// Saat: 2026-11-25 09:00Z (12:00 İstanbul). Randevular Cuma 27 Kasım.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class CustomerSmsTests(PostgresFixture db) : IAsyncLifetime
{
    private const string RiskyPhone = "+905321234568";
    private const string PlainPhone = "+905339876544";
    private const string QuietPhone = "+905339876545";
    private const string DispatchSmsJob = "Omvila.Modules.Notifications.Jobs.DispatchNotifications, Omvila.Modules.Notifications";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _brandId = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _balyaj = null!;
    private string _risky = null!;
    private string _plain = null!;
    private string _quiet = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Auth:AccessTokenMinutes"] = "1440",
            ["Auth:PublicBookingTokenMinutes"] = "600",
        });
        _api = new ManageApi(_factory, db);
        await _api.ScalarAsync<long>(
            $"WITH d AS (DELETE FROM infra.dev_sms_log WHERE phone_e164 IN ('{RiskyPhone}', '{PlainPhone}', '{QuietPhone}') RETURNING 1) SELECT count(*) FROM d");
        _token = await _api.SignupAsync("+905324187715", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _brandId = session.GetProperty("brand").GetProperty("id").GetString()!;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;

        var week = new
        {
            days = Enumerable.Range(1, 6).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _token, hours.ETag)).Status.ShouldBe(200);
        var defne = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/branches/{_merkez}/working-hours", week, _token, defne.ETag)).Status.ShouldBe(200);
        (await _api.WriteAsync(HttpMethod.Put, "/api/v1/manage/brand/bank-account", new
        {
            accountHolderName = "Defne Kaya",
            bankName = "Ziraat Bankası",
            iban = "TR29 0006 4000 0011 2345 6789 01",
            transferCodePrefix = "OMV",
            transferWindowMinutes = 120,
        }, _token, "W/\"0\"")).Status.ShouldBe(200);
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        _balyaj = (await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Balyaj",
            durationMinutes = 60,
            price = new { amountMinor = 280000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit", percent = 30 },
            isOnlineBookable = true,
            staffIds = new[] { _defne },
        })).Body.GetProperty("id").GetString()!;

        // Marka varsayılanı RiskyCustomersOnly, eşik 2: Ayşe kapora öder, Derya ve Selin ödemez.
        _risky = (await PostAsync("/api/v1/manage/customers", new { fullName = "Ayşe Yılmaz", phone = RiskyPhone })).Body.GetProperty("id").GetString()!;
        await _api.ScalarAsync<int>($"UPDATE customers.brand_customers SET no_show_count = 2 WHERE id = '{_risky}' RETURNING 1");
        _plain = (await PostAsync("/api/v1/manage/customers", new { fullName = "Derya Şahin", phone = PlainPhone })).Body.GetProperty("id").GetString()!;
        _quiet = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = QuietPhone })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Options_ConfirmedAppointment_ReminderAndLinkAvailable_WithPreview_DepositNot()
    {
        var id = await CreateConfirmedAsync(PlainPhone, "Derya Şahin", "2026-11-27T11:30:00Z");

        var options = await OptionsAsync(_plain, _token);

        options.Status.ShouldBe(200, options.Body.ToString());
        options.Body.GetProperty("creditBalance").GetInt32().ShouldBeGreaterThan(0);
        var templates = options.Body.GetProperty("templates").EnumerateArray().ToList();
        templates.Select(t => t.GetProperty("template").GetString()).ShouldBe(["AppointmentReminder", "AppointmentLink", "DepositReminder"]);
        var reminder = templates[0];
        reminder.GetProperty("available").GetBoolean().ShouldBeTrue();
        reminder.GetProperty("appointmentId").GetString().ShouldBe(id);
        reminder.GetProperty("appointmentStartUtc").GetString().ShouldBe("2026-11-27T11:30:00Z");
        reminder.GetProperty("timeZone").GetString().ShouldBe("Europe/Istanbul");
        reminder.GetProperty("credits").GetInt32().ShouldBe(1);
        reminder.GetProperty("previewText").GetString().ShouldStartWith("Hatırlatma: Cum 27 Kas 14:30'da Kuaför Defne'de randevunuz var. Değişiklik için: ");
        IsNullOrAbsent(reminder, "deferredUntilUtc").ShouldBeTrue();
        templates[1].GetProperty("available").GetBoolean().ShouldBeTrue();
        templates[1].GetProperty("previewText").GetString().ShouldStartWith("Kuaför Defne: Cum 27 Kas 14:30 randevunuzun ayrıntısı, değişiklik ve iptal: ");
        templates[2].GetProperty("available").GetBoolean().ShouldBeFalse();
        templates[2].GetProperty("unavailableReason").GetString().ShouldBe("NoEligibleAppointment");
        IsNullOrAbsent(templates[2], "previewText").ShouldBeTrue();
    }

    [Fact]
    public async Task Send_Reminder_WritesSmsOnly_DeliveredWithPreviewText()
    {
        var id = await CreateConfirmedAsync(PlainPhone, "Derya Şahin", "2026-11-27T11:30:00Z");
        await DispatchAsync();
        var preview = (await OptionsAsync(_plain, _token)).Body.GetProperty("templates")[0].GetProperty("previewText").GetString();

        var sent = await SendAsync(_plain, new { template = "AppointmentReminder" }, _token);

        sent.Status.ShouldBe(200, sent.Body.ToString());
        sent.Body.GetProperty("template").GetString().ShouldBe("AppointmentReminder");
        sent.Body.GetProperty("appointmentId").GetString().ShouldBe(id);
        IsNullOrAbsent(sent.Body, "deferredUntilUtc").ShouldBeTrue();
        await DispatchAsync();
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') || '|' || status || '|' || template_variant FROM notifications.notification_outbox WHERE event_code = 'appointment.reminder' AND template_variant = 'manual'"))
            .ShouldBe("Sms|Sent|manual");
        (await _api.ScalarAsync<string>(
            $"SELECT body FROM infra.dev_sms_log WHERE phone_e164 = '{PlainPhone}' AND body LIKE 'Hatırlatma:%'")).ShouldBe(preview);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.credit_transactions WHERE brand_id = '{_brandId}' AND type = 'Consume'"))
            .ShouldBeGreaterThan(0);
    }

    [Fact]
    public async Task Send_Link_InQuietHours_DeferredToMorning()
    {
        await CreateConfirmedAsync(QuietPhone, "Selin Öztürk", "2026-11-27T11:30:00Z");
        _factory.Clock.Advance(Duration.FromHours(11)); // 20:00Z = 23:00 İstanbul (sessiz saat)

        var options = await OptionsAsync(_quiet, _token);
        options.Body.GetProperty("templates")[1].GetProperty("deferredUntilUtc").GetString().ShouldBe("2026-11-26T05:00:00Z");
        var sent = await SendAsync(_quiet, new { template = "AppointmentLink" }, _token);

        sent.Status.ShouldBe(200, sent.Body.ToString());
        sent.Body.GetProperty("deferredUntilUtc").GetString().ShouldBe("2026-11-26T05:00:00Z");
        (await _api.ScalarAsync<string>(
            "SELECT status || '|' || to_char(scheduled_utc AT TIME ZONE 'UTC', 'YYYY-MM-DD\"T\"HH24:MI') FROM notifications.notification_outbox WHERE event_code = 'appointment.link'"))
            .ShouldBe("Pending|2026-11-26T05:00");
    }

    [Fact]
    public async Task Deposit_PreviewMasksIban_Send_SameAsRemind_OncePerAppointment()
    {
        var created = await CreateAsync(RiskyPhone, "Ayşe Yılmaz", "2026-11-27T11:30:00Z");
        created.Body.GetProperty("displayStatus").GetString().ShouldBe("DepositPending");
        var id = created.Body.GetProperty("id").GetString()!;

        var options = (await OptionsAsync(_risky, _token)).Body.GetProperty("templates").EnumerateArray().ToList();
        options[0].GetProperty("unavailableReason").GetString().ShouldBe("NoEligibleAppointment", "onay bekleyen talep hatırlatılmaz");
        options[1].GetProperty("available").GetBoolean().ShouldBeTrue("bağlantı onay bekleyen talepte de gider");
        var deposit = options[2];
        deposit.GetProperty("available").GetBoolean().ShouldBeTrue();
        deposit.GetProperty("appointmentId").GetString().ShouldBe(id);
        var preview = deposit.GetProperty("previewText").GetString()!;
        preview.ShouldContain("840 TL kaporayı");
        preview.ShouldContain("IBAN TR29 •••• 6789 01");
        preview.ShouldNotContain("TR290006400000112345678901");

        var sent = await SendAsync(_risky, new { template = "DepositReminder", appointmentId = id }, _token);

        sent.Status.ShouldBe(200, sent.Body.ToString());
        var detail = (await _api.GetAsync($"/api/v1/manage/appointments/{id}", _token)).Body;
        detail.GetProperty("deposit").GetProperty("remindedUtc").GetString()
            .ShouldBe(NodaTime.Text.InstantPattern.General.Format(_factory.Clock.GetCurrentInstant()));
        detail.GetProperty("history").EnumerateArray()
            .Count(e => string.Equals(e.GetProperty("kind").GetString(), "DepositReminded", StringComparison.Ordinal)).ShouldBe(1);
        await DispatchAsync();
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM infra.dev_sms_log WHERE phone_e164 = '{RiskyPhone}' AND body LIKE '%IBAN TR290006400000112345678901%'"))
            .ShouldBe(2, "oluşturmadaki ve elle gönderilen kapora SMS'i, tam IBAN'la");

        (await OptionsAsync(_risky, _token)).Body.GetProperty("templates")[2].GetProperty("unavailableReason").GetString()
            .ShouldBe("DepositReminderAlreadySent");
        var again = await SendAsync(_risky, new { template = "DepositReminder" }, _token);
        again.Status.ShouldBe(409);
        again.Body.GetProperty("code").GetString().ShouldBe("deposit_reminder_already_sent");
        var explicitAgain = await SendAsync(_risky, new { template = "DepositReminder", appointmentId = id }, _token);
        explicitAgain.Body.GetProperty("code").GetString().ShouldBe("deposit_reminder_already_sent");
    }

    [Fact]
    public async Task ReadOnlySubscription_OptionsBlocked_SendForbidden_NothingWritten()
    {
        await CreateConfirmedAsync(PlainPhone, "Derya Şahin", "2026-11-27T11:30:00Z");
        await _api.ScalarAsync<int>("UPDATE platform.subscriptions SET status = 'ReadOnly' RETURNING 1");

        var options = (await OptionsAsync(_plain, _token)).Body.GetProperty("templates").EnumerateArray();
        options.Select(t => t.GetProperty("unavailableReason").GetString()).ShouldAllBe(r => r == "SubscriptionReadOnly");
        var refused = await SendAsync(_plain, new { template = "AppointmentReminder" }, _token);

        refused.Status.ShouldBe(403);
        refused.Body.GetProperty("code").GetString().ShouldBe("subscription_read_only");
        (await ManualRowsAsync()).ShouldBe(0);
    }

    [Fact]
    public async Task NoCredits_NoAppointment_SmsOff_InvalidTemplate_AreRejected()
    {
        await CreateConfirmedAsync(PlainPhone, "Derya Şahin", "2026-11-27T11:30:00Z");
        await SetCreditsAsync(0);
        var noCredits = await SendAsync(_plain, new { template = "AppointmentLink" }, _token);
        noCredits.Status.ShouldBe(409, noCredits.Body.ToString());
        noCredits.Body.GetProperty("code").GetString().ShouldBe("insufficient_credits");
        (await OptionsAsync(_plain, _token)).Body.GetProperty("creditBalance").GetInt32().ShouldBe(0);
        await SetCreditsAsync(10);

        var none = await SendAsync(_quiet, new { template = "AppointmentReminder" }, _token);
        none.Status.ShouldBe(409);
        none.Body.GetProperty("code").GetString().ShouldBe("no_eligible_appointment");

        await _api.ScalarAsync<int>($"UPDATE customers.brand_customers SET appointment_sms_enabled = false WHERE id = '{_plain}' RETURNING 1");
        var off = await SendAsync(_plain, new { template = "AppointmentReminder" }, _token);
        off.Status.ShouldBe(409);
        off.Body.GetProperty("code").GetString().ShouldBe("customer_sms_unavailable");
        (await OptionsAsync(_plain, _token)).Body.GetProperty("templates")[0].GetProperty("unavailableReason").GetString().ShouldBe("CustomerSmsUnavailable");

        var invalid = await SendAsync(_plain, new { template = "FreeText" }, _token);
        invalid.Status.ShouldBe(400);
        invalid.Body.GetProperty("errors").GetProperty("template")[0].GetString().ShouldBe("invalid_format");
        (await ManualRowsAsync()).ShouldBe(0);
    }

    [Fact]
    public async Task Staff_DepositNotPermitted_OwnScopeOnly_OtherBrand404()
    {
        var created = await CreateAsync(RiskyPhone, "Ayşe Yılmaz", "2026-11-27T11:30:00Z");
        var id = created.Body.GetProperty("id").GetString()!;
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741915", "Staff", _merkez);

        var staffOptions = (await OptionsAsync(_risky, staff)).Body.GetProperty("templates").EnumerateArray().ToList();
        staffOptions[2].GetProperty("unavailableReason").GetString().ShouldBe("NotPermitted");
        staffOptions[1].GetProperty("unavailableReason").GetString().ShouldBe("NoEligibleAppointment", "personel yalnız kendi randevularını görür");
        (await SendAsync(_risky, new { template = "DepositReminder", appointmentId = id }, staff)).Status.ShouldBe(403);
        (await SendAsync(_risky, new { template = "AppointmentLink", appointmentId = id }, staff)).Status.ShouldBe(404);

        var other = await _api.SignupAsync("+905427771132", "Berber Can");
        (await OptionsAsync(_risky, other)).Status.ShouldBe(404);
        (await SendAsync(_risky, new { template = "AppointmentLink" }, other)).Status.ShouldBe(404);
        (await ManualRowsAsync()).ShouldBe(0);
    }

    private Task<ManageApi.Response> OptionsAsync(string customerId, string token) =>
        _api.GetAsync($"/api/v1/manage/customers/{customerId}/sms", token);

    private Task<ManageApi.Response> SendAsync(string customerId, object body, string token) =>
        _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{customerId}/sms", body, token, Key());

    private Task<long> ManualRowsAsync() =>
        _api.ScalarAsync<long>(
            "SELECT count(*) FROM notifications.notification_outbox WHERE event_code = 'appointment.link' OR (event_code = 'appointment.reminder' AND template_variant = 'manual')");

    private async Task<string> CreateConfirmedAsync(string phone, string fullName, string startUtc)
    {
        var created = await CreateAsync(phone, fullName, startUtc);
        created.Status.ShouldBe(201, created.Body.ToString());
        created.Body.GetProperty("status").GetString().ShouldBe("Confirmed");
        return created.Body.GetProperty("id").GetString()!;
    }

    private async Task SetCreditsAsync(int balance)
    {
        var current = await _api.ScalarAsync<long>($"SELECT coalesce(sum(amount), 0)::bigint FROM notifications.credit_transactions WHERE brand_id = '{_brandId}'");
        await _api.ScalarAsync<int>($"""
            INSERT INTO notifications.credit_transactions (id, brand_id, type, amount, balance_after, reference_type, created_utc)
              VALUES (gen_random_uuid(), '{_brandId}', 'Grant', {balance - current}, {balance}, 'Test', now()) RETURNING amount
            """);
    }

    private async Task DispatchAsync()
    {
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        await _api.RunJobAsync(DispatchSmsJob);
    }

    private async Task<ManageApi.Response> CreateAsync(string phone, string fullName, string startUtc) =>
        await _api.SendAsync(HttpMethod.Post, $"/api/v1/public/branches/{_merkez}/appointments", new
        {
            items = new[] { new { serviceId = _balyaj, staffId = _defne } },
            sameStaffForAll = true,
            startUtc,
            fullName,
            privacyNoticeAcknowledged = true,
            privacyNoticeVersion = "2026-11-01",
        }, await VerifyAsync(phone), Key());

    private async Task<string> VerifyAsync(string phone)
    {
        _factory.Clock.Advance(Duration.FromMinutes(2)); // aynı telefona OTP bekleme süresi
        var requested = await _api.SendAsync(HttpMethod.Post, "/api/v1/public/otp/request", new { phone, branchId = _merkez });
        requested.Status.ShouldBe(200, requested.Body.ToString());
        var code = await _api.ScalarAsync<string>(
            $"SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' AND recipient_phone = '{phone}' ORDER BY created_utc DESC LIMIT 1");
        var verified = await _api.SendAsync(HttpMethod.Post, "/api/v1/public/otp/verify",
            new { otpId = requested.Body.GetProperty("challenge").GetProperty("otpId").GetGuid(), code });
        verified.Status.ShouldBe(200, verified.Body.ToString());
        return verified.Body.GetProperty("bookingToken").GetString()!;
    }

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private static bool IsNullOrAbsent(JsonElement element, string name) =>
        !element.TryGetProperty(name, out var value) || value.ValueKind == JsonValueKind.Null;

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8e00-{Interlocked.Increment(ref _requests):D12}" };
}
