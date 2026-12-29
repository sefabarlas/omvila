using System.Text.Json;
using System.Text.Json.Nodes;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: alan-modeli.md § Service "Pasifleştirme" (B8, T-193): yeni randevuda görünmez, var olan randevunun saati değişir, seriye yeni
// tarih eklenmez, kullanımdaki hizmet pasifleştirilemez, etkinleştirince ayarlar geri gelir.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ServiceDeactivationTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ProgramPath = "/api/v1/manage/brand/loyalty-program";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _category = null!;
    private string _fon = null!;
    private string _kesim = null!;
    private string _customer = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600000" });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var week = new
        {
            days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _token, hours.ETag)).Status.ShouldBe(200);
        var defne = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/branches/{_merkez}/working-hours", week, _token, defne.ETag)).Status.ShouldBe(200);
        _category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        _fon = await ServiceAsync("Fön", 30);
        _kesim = await ServiceAsync("Saç kesimi", 45);
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Inactive_HiddenFromListsAndBooking_NewAppointmentRejected_ReactivationRestores()
    {
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200);

        (await ServiceNamesAsync("")).ShouldBe(["Fön"]);
        (await ServiceNamesAsync("?includeInactive=true")).ShouldBe(["Fön", "Saç kesimi"], ignoreOrder: true);
        (await BookAsync(_kesim, "2026-12-02T11:30:00Z")).Status.ShouldNotBe(201);

        var restored = await SetActiveAsync(_kesim, active: true);
        restored.Status.ShouldBe(200, restored.Body.ToString());
        restored.Body.GetProperty("price").GetProperty("amountMinor").GetInt64().ShouldBe(45000);
        restored.Body.GetProperty("staffIds")[0].GetString().ShouldBe(_defne);
        (await BookAsync(_kesim, "2026-12-02T11:30:00Z")).Status.ShouldBe(201);
    }

    [Fact]
    public async Task Inactive_ExistingAppointmentStays_AndCanBeRescheduled()
    {
        var booked = await BookAsync(_kesim, "2026-12-02T11:30:00Z");
        booked.Status.ShouldBe(201, booked.Body.ToString());
        var id = booked.Body.GetProperty("appointment").GetProperty("id").GetString();
        (await BookAsync(_fon, "2026-12-02T14:00:00Z")).Status.ShouldBe(201);
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200);

        var moved = await RescheduleAsync(id, "2026-12-02T09:00:00Z", booked.ETag);
        moved.Status.ShouldBe(200, moved.Body.ToString());
        moved.Body.GetProperty("startUtc").GetString().ShouldBe("2026-12-02T09:00:00Z");
        moved.Body.GetProperty("status").GetString().ShouldBe("Confirmed");

        var taken = await RescheduleAsync(id, "2026-12-02T14:00:00Z", moved.ETag);
        taken.Status.ShouldBe(409, "çakışma denetimi pasif hizmette de sürer");
        taken.Body.GetProperty("code").GetString().ShouldBe("slot_taken");
    }

    [Fact]
    public async Task Inactive_RecurringSeries_KeepsAppointments_GetsNoNewDates()
    {
        (await BookAsync(_kesim, "2026-11-26T13:00:00Z", new { frequency = "Weekly", intervalWeeks = 1 })).Status.ShouldBe(201);
        var before = await AppointmentCountAsync();
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200);

        _factory.Clock.Advance(Duration.FromDays(28));
        await _api.RunJobAsync(ManageApi.ExtendRecurringSeriesJob);

        (await AppointmentCountAsync()).ShouldBe(before);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments WHERE status <> 'Confirmed'")).ShouldBe(0);
    }

    [Fact]
    public async Task PackageOnSale_ThenRemainingSessions_BlockDeactivation()
    {
        var package = await PostAsync("/api/v1/manage/packages", PackageBody(isActive: true));
        package.Status.ShouldBe(201, package.Body.ToString());
        var packageId = package.Body.GetProperty("id").GetString();

        var onSale = await SetActiveAsync(_fon, active: false);
        ShouldBeInUse(onSale);
        Meta(onSale, "packageNames").EnumerateArray().Select(n => n.GetString()).ShouldBe(["Fön paketi"]);
        Meta(onSale, "remainingSessions").GetInt32().ShouldBe(0);

        (await PostAsync($"/api/v1/manage/customers/{_customer}/packages",
            new { packageId, branchId = _merkez, soldByStaffId = _defne, paymentMethod = "Card" })).Status.ShouldBe(201);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/packages/{packageId}", PackageBody(isActive: false), _token, package.ETag)).Status.ShouldBe(200);

        var sessions = await SetActiveAsync(_fon, active: false);
        ShouldBeInUse(sessions);
        Meta(sessions, "packageNames").GetArrayLength().ShouldBe(0);
        Meta(sessions, "remainingSessions").GetInt32().ShouldBe(10);
        Meta(sessions, "customerCount").GetInt32().ShouldBe(1);
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200, "pakette olmayan hizmet");

        _factory.Clock.Advance(Duration.FromDays(91));
        (await SetActiveAsync(_fon, active: false)).Status.ShouldBe(200, "paketin süresi doldu; işi beklemez");
    }

    [Fact]
    public async Task LoyaltyReward_BlocksDeactivation_UntilProgramIsClosed_ThenProgramStillSaves()
    {
        (await SaveProgramAsync(enabled: true)).Status.ShouldBe(200);

        var reward = await SetActiveAsync(_fon, active: false);
        ShouldBeInUse(reward);
        Meta(reward, "isLoyaltyReward").GetBoolean().ShouldBeTrue();

        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200, "yalnız damga veren hizmet engel değil");
        (await SaveProgramAsync(enabled: true)).Status.ShouldBe(200, "sonradan pasifleşen damga hizmeti kaydı engellemez");
        (await SaveProgramAsync(enabled: false)).Status.ShouldBe(200);
        (await SetActiveAsync(_fon, active: false)).Status.ShouldBe(200);
        (await SaveProgramAsync(enabled: false)).Status.ShouldBe(200);
        (await SaveProgramAsync(enabled: true)).Status.ShouldBe(400, "hediye hizmeti pasifken kural açılmaz");
    }

    [Fact]
    public async Task StaffSavedWhileInactive_KeepsServiceLink()
    {
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200);

        var staff = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _token);
        staff.Body.GetProperty("services").EnumerateArray().Select(s => s.GetProperty("serviceId").GetString()).ShouldBe([_fon]);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/services", new { items = new[] { new { serviceId = _fon } } }, _token, staff.ETag))
            .Status.ShouldBe(200);

        var restored = await SetActiveAsync(_kesim, active: true);
        restored.Status.ShouldBe(200, restored.Body.ToString());
        restored.Body.GetProperty("staffIds").EnumerateArray().Select(s => s.GetString()).ShouldBe([_defne]);
    }

    [Fact]
    public async Task ServiceOfDeactivatedStaff_CanStillBeDeactivated()
    {
        var mert = (await PostAsync("/api/v1/manage/staff", new
        {
            fullName = "Mert Demir",
            role = "Staff",
            calendarColor = "#B4532A",
            branchIds = new[] { _merkez },
            sendInvite = false,
            services = new[] { new { serviceId = _kesim } },
        })).Body.GetProperty("id").GetString();
        var staff = await _api.GetAsync($"/api/v1/manage/staff/{mert}", _token);
        (await _api.WriteAsync(HttpMethod.Patch, $"/api/v1/manage/staff/{mert}", new { isActive = false }, _token, staff.ETag)).Status.ShouldBe(200);

        var result = await SetActiveAsync(_kesim, active: false);

        result.Status.ShouldBe(200, result.Body.ToString());
        result.Body.GetProperty("isActive").GetBoolean().ShouldBeFalse();
    }

    [Fact]
    public async Task Reactivation_WithTakenName_Returns400()
    {
        (await SetActiveAsync(_kesim, active: false)).Status.ShouldBe(200);
        await ServiceAsync("Saç kesimi", 60);

        var result = await SetActiveAsync(_kesim, active: true);

        result.Status.ShouldBe(400);
        result.Body.GetProperty("errors").GetProperty("name")[0].GetString().ShouldBe("already_exists");
    }

    private static void ShouldBeInUse(ManageApi.Response response)
    {
        response.Status.ShouldBe(409, response.Body.ToString());
        response.Body.GetProperty("code").GetString().ShouldBe("service_in_use");
    }

    private static JsonElement Meta(ManageApi.Response response, string name) => response.Body.GetProperty("meta").GetProperty(name);

    /// <summary>İstemci gibi: güncel gövdeyi okur, yalnız <c>isActive</c>'i değiştirip geri yazar.</summary>
    private async Task<ManageApi.Response> SetActiveAsync(string service, bool active)
    {
        var current = await _api.GetAsync($"/api/v1/manage/services/{service}", _token);
        current.Status.ShouldBe(200, current.Body.ToString());
        var body = JsonNode.Parse(current.Body.GetRawText())!.AsObject();
        body["isActive"] = active;
        return await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/services/{service}", body, _token, current.ETag);
    }

    private async Task<List<string>> ServiceNamesAsync(string query) =>
        [.. (await _api.GetAsync($"/api/v1/manage/services{query}", _token)).Body.GetProperty("items").EnumerateArray().Select(s => s.GetProperty("name").GetString()!)];

    private Task<long> AppointmentCountAsync() => _api.ScalarAsync<long>("SELECT count(*) FROM scheduling.appointments");

    private Task<ManageApi.Response> BookAsync(string service, string startUtc, object? recurrence = null) =>
        PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = _customer,
            channel = "Panel",
            startUtc,
            items = new[] { new { serviceId = service, staffId = _defne } },
            recurrence,
            notifyCustomer = true,
        });

    private Task<ManageApi.Response> RescheduleAsync(string? id, string startUtc, string? etag) =>
        _api.WriteAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/reschedule", new { startUtc }, _token, etag);

    private object PackageBody(bool isActive) => new
    {
        name = "Fön paketi",
        price = new { amountMinor = 150000, currency = "TRY" },
        items = new[] { new { serviceId = _fon, sessionCount = 10 } },
        validityDays = 90,
        isAvailableAllBranches = true,
        isActive,
        isTransferable = false,
    };

    private async Task<ManageApi.Response> SaveProgramAsync(bool enabled) =>
        await _api.WriteAsync(HttpMethod.Put, ProgramPath, new
        {
            isEnabled = enabled,
            stampTarget = 5,
            rewardServiceId = _fon,
            eligibleScope = "SelectedServices",
            eligibleServiceIds = new[] { _kesim },
        }, _token, (await _api.GetAsync(ProgramPath, _token)).ETag);

    private async Task<string> ServiceAsync(string name, int minutes)
    {
        var created = await PostAsync("/api/v1/manage/services", new
        {
            categoryId = _category,
            name,
            durationMinutes = minutes,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Never" },
            isOnlineBookable = true,
            staffIds = new[] { _defne },
        });
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };
}
