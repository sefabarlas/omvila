using Npgsql;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: yol-haritasi.md B5 (ürün sahibi kararı, 6 Ara 2026), roller-yetkiler.md K*, acik-sorular.md S-07 ve T-162 —
// "Personel kendi randevusunu iptal edebilir" ve "Personel kapora işaretleyebilir" marka düzeyinde, varsayılan kapalı; açıkken
// yalnız kendi kalemi olan randevuda (iptal yalnız Onaylandı'da; kaporada "Kapora geldi" ve "Hatırlat", iade yöneticide).
// Sözleşme manageGetStaffPermissionSettings / manageUpdateStaffPermissionSettings. Saat: 2026-11-25 09:00Z.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class StaffPermissionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string RiskyPhone = "+905321234567";
    private const string OtherPhone = "+905339876543";
    private const string FridayAt1430 = "2026-11-27T11:30:00Z";
    private const string FridayAt1600 = "2026-11-27T13:00:00Z";
    private const string Path = "/api/v1/manage/brand/staff-permissions";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _balyaj = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Auth:AccessTokenMinutes"] = "600",
            ["Auth:PublicBookingTokenMinutes"] = "600",
        });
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
        // Marka varsayılanı RiskyCustomersOnly, eşik 2: bu müşteri kapora öder, diğeri ödemez (randevusu Onaylandı).
        var risky = (await PostAsync("/api/v1/manage/customers", new { fullName = "Ayşe Yılmaz", phone = RiskyPhone })).Body.GetProperty("id").GetString()!;
        await _api.ScalarAsync<int>($"UPDATE customers.brand_customers SET no_show_count = 2 WHERE id = '{risky}' RETURNING 1");
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Settings_DefaultOff_OwnerUpdatesWithIfMatch_ManagerForbidden()
    {
        var current = await _api.GetAsync(Path, _token);
        current.Status.ShouldBe(200, current.Body.ToString());
        current.Body.GetProperty("staffCanCancelOwnAppointments").GetBoolean().ShouldBeFalse();
        current.Body.GetProperty("staffCanMarkDeposit").GetBoolean().ShouldBeFalse();
        current.ETag.ShouldNotBeNull();

        var missing = await _api.WriteAsync(HttpMethod.Put, Path, new { staffCanMarkDeposit = true }, _token, current.ETag);
        missing.Status.ShouldBe(400, missing.Body.ToString());
        missing.Body.GetProperty("errors").GetProperty("staffCanCancelOwnAppointments")[0].GetString().ShouldBe("required");
        (await _api.WriteAsync(HttpMethod.Put, Path, new { staffCanCancelOwnAppointments = true, staffCanMarkDeposit = true }, _token, "W/\"1\""))
            .Status.ShouldBe(412);

        var saved = await _api.WriteAsync(HttpMethod.Put, Path, new { staffCanCancelOwnAppointments = false, staffCanMarkDeposit = true }, _token, current.ETag);
        saved.Status.ShouldBe(200, saved.Body.ToString());
        saved.Body.GetProperty("staffCanMarkDeposit").GetBoolean().ShouldBeTrue();
        saved.Body.GetProperty("staffCanCancelOwnAppointments").GetBoolean().ShouldBeFalse();
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.audit_logs WHERE entity_type = 'StaffPermissionSettings'")).ShouldBe(1);

        var manager = await _api.AddMemberAndSignInAsync(_token, "+905383333333", "BranchManager", _merkez);
        (await _api.GetAsync(Path, manager)).Status.ShouldBe(403, "settings.roles yalnız işletme sahibi");
        (await _api.WriteAsync(HttpMethod.Put, Path, new { staffCanCancelOwnAppointments = true, staffCanMarkDeposit = true }, manager, saved.ETag))
            .Status.ShouldBe(403);
    }

    [Fact]
    public async Task TogglesOff_StaffCannotCancelOrMarkOwnAppointment_SessionLacksBoth()
    {
        var pending = await CreateAsync(RiskyPhone, "Ayşe Yılmaz", FridayAt1430);
        var confirmed = await CreateAsync(OtherPhone, "Selin Öztürk", FridayAt1600);
        var staff = await SignInOwnStaffAsync();

        var permissions = await PermissionsAsync(staff);
        permissions.Contains("appointment.cancel").ShouldBeFalse();
        permissions.Contains("appointment.deposit.mark").ShouldBeFalse();
        (await CancelAsync(confirmed, staff)).Status.ShouldBe(403);
        (await MarkAsync(pending, staff)).Status.ShouldBe(403);
        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{pending}/deposit/remind", null, staff)).Status.ShouldBe(403);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.payments")).ShouldBe(0);
    }

    [Fact]
    public async Task CancelOn_StaffCancelsOwnConfirmed_NotPendingRequest_NotOthers()
    {
        var pending = await CreateAsync(RiskyPhone, "Ayşe Yılmaz", FridayAt1430);
        var confirmed = await CreateAsync(OtherPhone, "Selin Öztürk", FridayAt1600);
        await SetAsync(cancel: true, deposit: false);
        var staff = await SignInOwnStaffAsync();
        var stranger = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);

        var permissions = await PermissionsAsync(staff);
        permissions.Contains("appointment.cancel").ShouldBeTrue();
        permissions.Contains("appointment.deposit.mark").ShouldBeFalse();
        (await CancelAsync(confirmed, stranger)).Status.ShouldBe(404, "başkasının randevusu (K)");
        var pendingCancel = await CancelAsync(pending, staff);
        pendingCancel.Status.ShouldBe(403, "onay bekleyen talebi reddetmek appointment.approve ister");
        (await MarkAsync(pending, staff)).Status.ShouldBe(403, "kapora anahtarı kapalı");

        var cancelled = await CancelAsync(confirmed, staff);
        cancelled.Status.ShouldBe(200, cancelled.Body.ToString());
        cancelled.Body.GetProperty("status").GetString().ShouldBe("Cancelled");
    }

    [Fact]
    public async Task DepositOn_StaffMarksOwnReceived_RefundStaysWithManagers()
    {
        var pending = await CreateAsync(RiskyPhone, "Ayşe Yılmaz", FridayAt1430);
        var confirmed = await CreateAsync(OtherPhone, "Selin Öztürk", FridayAt1600);
        await SetAsync(cancel: false, deposit: true);
        var staff = await SignInOwnStaffAsync();
        var stranger = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);

        (await PermissionsAsync(staff)).Contains("appointment.deposit.mark").ShouldBeTrue();
        (await CancelAsync(confirmed, staff)).Status.ShouldBe(403, "iptal anahtarı kapalı");
        (await MarkAsync(pending, stranger)).Status.ShouldBe(404, "başkasının randevusu (K)");

        var marked = await MarkAsync(pending, staff);
        marked.Status.ShouldBe(200, marked.Body.ToString());
        marked.Body.GetProperty("status").GetString().ShouldBe("Confirmed");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.payments")).ShouldBe(1);

        var refund = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{pending}/deposit/refund", new { note = "İade" }, staff,
            Headers(marked.ETag, Key()));
        refund.Status.ShouldBe(403, refund.Body.ToString());
    }

    // Personel üyeliği Defne'nin personel kartına bağlanır: Balyaj kalemleri onun "kendi" randevularıdır.
    private async Task<string> SignInOwnStaffAsync()
    {
        const string phone = "+905384445566";
        var brandId = (await _api.GetAsync("/api/v1/manage/session", _token)).Body.GetProperty("brand").GetProperty("id").GetGuid();
        await using (var connection = await db.OpenMigratorConnectionAsync(TestContext.Current.CancellationToken))
        {
            await using var command = new NpgsqlCommand($"""
                INSERT INTO identity.users (id, phone_e164, full_name, language_code, is_active, created_utc)
                  VALUES (gen_random_uuid(), '{phone}', 'Defne Kaya', 'tr', true, now());
                INSERT INTO identity.user_memberships (id, user_id, brand_id, role, branch_ids, staff_id, status, created_utc)
                  SELECT gen_random_uuid(), id, '{brandId}', 'Staff', ARRAY['{_merkez}']::uuid[], '{_defne}', 'Active', now()
                  FROM identity.users WHERE phone_e164 = '{phone}';
                """, connection);
            await command.ExecuteNonQueryAsync(TestContext.Current.CancellationToken);
        }

        var login = await _api.SignInAsync(phone);
        return login.Body.GetProperty("accessToken").GetString()!;
    }

    private async Task SetAsync(bool cancel, bool deposit)
    {
        var current = await _api.GetAsync(Path, _token);
        (await _api.WriteAsync(HttpMethod.Put, Path, new { staffCanCancelOwnAppointments = cancel, staffCanMarkDeposit = deposit }, _token, current.ETag))
            .Status.ShouldBe(200);
    }

    private async Task<HashSet<string>> PermissionsAsync(string token) =>
        (await _api.GetAsync("/api/v1/manage/session", token)).Body.GetProperty("permissions").EnumerateArray()
            .Select(p => p.GetString()!).ToHashSet(StringComparer.Ordinal);

    private async Task<ManageApi.Response> CancelAsync(string id, string token)
    {
        var etag = (await _api.GetAsync($"/api/v1/manage/appointments/{id}", _token)).ETag;
        return await _api.WriteAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/cancel", new { reason = "CustomerRequested" }, token, etag);
    }

    private async Task<ManageApi.Response> MarkAsync(string id, string token)
    {
        var etag = (await _api.GetAsync($"/api/v1/manage/appointments/{id}", _token)).ETag;
        return await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/deposit/mark-received", null, token, Headers(etag, Key()));
    }

    private async Task<string> CreateAsync(string phone, string fullName, string startUtc)
    {
        var created = await _api.SendAsync(HttpMethod.Post, $"/api/v1/public/branches/{_merkez}/appointments", new
        {
            items = new[] { new { serviceId = _balyaj, staffId = _defne } },
            sameStaffForAll = true,
            startUtc,
            fullName,
            privacyNoticeAcknowledged = true,
            privacyNoticeVersion = "2026-11-01",
        }, await VerifyAsync(phone), Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private async Task<string> VerifyAsync(string phone)
    {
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

    private static Dictionary<string, string> Headers(string? etag, Dictionary<string, string>? extra = null)
    {
        var headers = new Dictionary<string, string>(extra ?? [], StringComparer.Ordinal);
        if (etag is not null)
        {
            headers["If-Match"] = etag;
        }

        return headers;
    }

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
