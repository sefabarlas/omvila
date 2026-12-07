using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: yol-haritasi.md B4 (ürün sahibi kararı, 6 Ara 2026; acik-sorular.md S-08, T-161) — panelde "Kapora iste": randevu online
// kapora akışıyla aynı davranır (Kapora bekleniyor, tutma = havale süresi, deposit.awaiting SMS'i, süre dolunca iptal); tutar
// salonun veya hizmet ayarının; IBAN yoksa no_iban, telefon yoksa no_phone; kapıda sıra ve tekrarda istenmez.
// Saat: 2026-11-25 09:00Z. Randevu Cuma 14:30 (11:30Z), Balyaj 60 dk 2.800 ₺, hizmet kaporası %30 (840 ₺).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class PanelDepositTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Phone = "+905339876543";
    private const string FridayAt1430 = "2026-11-27T11:30:00Z";
    private const string BankPath = "/api/v1/manage/brand/bank-account";
    private const string ExpireJob = "Omvila.Modules.Scheduling.Jobs.ExpireAppointmentHolds, Omvila.Modules.Scheduling";
    private const string DispatchSmsJob = "Omvila.Modules.Notifications.Jobs.DispatchNotifications, Omvila.Modules.Notifications";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _balyaj = null!;
    private string _customer = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600" });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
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

        var account = new
        {
            accountHolderName = "Defne Kaya",
            bankName = "Ziraat Bankası",
            iban = "TR29 0006 4000 0011 2345 6789 01",
            transferCodePrefix = "OMV",
            transferWindowMinutes = 120,
        };
        (await _api.WriteAsync(HttpMethod.Put, BankPath, account, _token, "W/\"0\"")).Status.ShouldBe(200);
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

        // Gelmeme sayısı 0: marka politikası (RiskyCustomersOnly) online'da kapora istemezdi; salon istediği için yine istenir.
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Derya Şahin", phone = Phone })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task RequestDeposit_WithoutAmount_UsesServiceSetting_DepositPending_Sms_NoStaffApprovalNotice()
    {
        var hold = NodaTime.Text.InstantPattern.General.Format(_factory.Clock.GetCurrentInstant() + Duration.FromMinutes(120));

        var created = await CreateAsync(new { }, notifyCustomer: false);

        created.Status.ShouldBe(201, created.Body.ToString());
        var appointment = created.Body.GetProperty("appointment");
        appointment.GetProperty("status").GetString().ShouldBe("PendingApproval");
        appointment.GetProperty("displayStatus").GetString().ShouldBe("DepositPending");
        appointment.GetProperty("holdExpiresUtc").GetString().ShouldBe(hold);
        var deposit = appointment.GetProperty("deposit");
        deposit.GetProperty("required").GetProperty("amountMinor").GetInt64().ShouldBe(84000);
        deposit.GetProperty("status").GetString().ShouldBe("Awaiting");
        var code = deposit.GetProperty("transferCode").GetString()!;
        (await _api.ScalarAsync<string>("SELECT channel || '/' || hold_reason FROM scheduling.appointments")).ShouldBe("Phone/Deposit");

        await DispatchAsync();
        // "Müşteriye SMS gönder" kapalı olsa da kapora SMS'i gider (T-161); salonun kendi talebi personele onay bildirimi yazmaz.
        (await SentAsync(code)).ShouldBe(
            $"Kuaför Defne: Cum 27 Kas 14:30 için 840 TL kaporayı 2 saat içinde gönderin. IBAN TR290006400000112345678901, Defne Kaya, açıklama {code}");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.in_app_notifications WHERE event_code = 'staff.approval_needed'")).ShouldBe(0);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'")).ShouldBe(0);
    }

    [Fact]
    public async Task RequestDeposit_WithSalonAmount_UsesIt_MarkReceived_Confirms()
    {
        var created = await CreateAsync(new { amount = new { amountMinor = 50000, currency = "TRY" } });

        created.Status.ShouldBe(201, created.Body.ToString());
        var appointment = created.Body.GetProperty("appointment");
        appointment.GetProperty("deposit").GetProperty("required").GetProperty("amountMinor").GetInt64().ShouldBe(50000);

        var id = appointment.GetProperty("id").GetString()!;
        var marked = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/deposit/mark-received", null, _token,
            new Dictionary<string, string>(Key(), StringComparer.Ordinal) { ["If-Match"] = created.ETag! });
        marked.Status.ShouldBe(200, marked.Body.ToString());
        marked.Body.GetProperty("status").GetString().ShouldBe("Confirmed");
    }

    [Fact]
    public async Task RequestDeposit_HoldExpires_CancelledDepositNotReceived_CustomerNotified()
    {
        var created = await CreateAsync(new { });
        created.Status.ShouldBe(201, created.Body.ToString());
        await DispatchAsync();
        _factory.Clock.Advance(Duration.FromMinutes(120));

        await _api.RunJobAsync(ExpireJob);
        await DispatchAsync();

        (await _api.ScalarAsync<string>("SELECT status || '/' || cancellation_reason || '/' || cancelled_by FROM scheduling.appointments"))
            .ShouldBe("Cancelled/DepositNotReceived/System");
        (await _api.ScalarAsync<long>(
            "SELECT count(*) FROM notifications.notification_outbox WHERE event_code = 'deposit.not_received' AND status = 'Sent'")).ShouldBe(1);
    }

    [Fact]
    public async Task RequestDeposit_NoServiceSettingAndNoAmount_IsValidationError()
    {
        await _api.ScalarAsync<int>($"UPDATE catalog.services SET deposit_mode = 'Never' WHERE id = '{_balyaj}' RETURNING 1");

        var created = await CreateAsync(new { });

        created.Status.ShouldBe(400, created.Body.ToString());
        created.Body.GetProperty("errors").GetProperty("deposit.amount")[0].GetString().ShouldBe("required");
    }

    [Theory]
    [InlineData(0L, "out_of_range")]
    [InlineData(280001L, "out_of_range")]
    public async Task RequestDeposit_AmountOutsideRange_IsValidationError(long amountMinor, string expected)
    {
        var created = await CreateAsync(new { amount = new { amountMinor, currency = "TRY" } });

        created.Status.ShouldBe(400, created.Body.ToString());
        created.Body.GetProperty("errors").GetProperty("deposit.amount")[0].GetString().ShouldBe(expected);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments")).ShouldBe(0);
    }

    [Fact]
    public async Task RequestDeposit_NoActiveBankAccount_IsConflict()
    {
        await _api.ScalarAsync<int>("UPDATE tenancy.brand_bank_accounts SET is_active = false RETURNING 1");

        var created = await CreateAsync(new { });

        created.Status.ShouldBe(409, created.Body.ToString());
        created.Body.GetProperty("code").GetString().ShouldBe("deposit_unavailable_no_iban");
    }

    [Fact]
    public async Task RequestDeposit_CustomerWithoutPhone_IsConflict()
    {
        // Kapıda sıradan telefonsuz başlatılan müşteri (T-86 W6) gibi: kartta numara yok.
        await _api.ScalarAsync<int>(
            $"UPDATE customers.customers SET phone_e164 = NULL WHERE id = (SELECT customer_id FROM customers.brand_customers WHERE id = '{_customer}') RETURNING 1");

        var created = await CreateAsync(new { });

        created.Status.ShouldBe(409, created.Body.ToString());
        created.Body.GetProperty("code").GetString().ShouldBe("deposit_unavailable_no_phone");
    }

    [Fact]
    public async Task RequestDeposit_WithRecurrence_IsValidationError()
    {
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = _customer,
            channel = "Phone",
            startUtc = FridayAt1430,
            items = new[] { new { serviceId = _balyaj, staffId = _defne } },
            recurrence = new { frequency = "Weekly", intervalWeeks = 1 },
            deposit = new { },
        });

        created.Status.ShouldBe(400, created.Body.ToString());
        created.Body.GetProperty("errors").GetProperty("deposit")[0].GetString().ShouldBe("invalid_format");
    }

    private Task<ManageApi.Response> CreateAsync(object deposit, bool notifyCustomer = true) =>
        PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = _customer,
            channel = "Phone",
            startUtc = FridayAt1430,
            items = new[] { new { serviceId = _balyaj, staffId = _defne } },
            notifyCustomer,
            deposit,
        });

    private async Task DispatchAsync()
    {
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        await _api.RunJobAsync(DispatchSmsJob);
    }

    private async Task<string> SentAsync(string transferCode) =>
        await _api.ScalarAsync<object>(
            $"SELECT string_agg(body, E'\\n') FROM infra.dev_sms_log WHERE phone_e164 = '{Phone}' AND body LIKE '%{transferCode}'") as string ?? string.Empty;

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
