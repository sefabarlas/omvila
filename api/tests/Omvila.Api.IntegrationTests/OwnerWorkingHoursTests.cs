using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-01 § Alan kuralları ("İşletme saatleriyle aynı"), musaitlik.md § 2 adım 2 (personel saati ∩ şube saati).
// Kayıt şubeyi ve sahip personelini saatsiz kurar; şube saatleri ilk kez kaydedilince saati olmayan sahibe kopyalanır.
// Yoksa tek başına çalışan salonun takvimi hep dolu, rezervasyon sayfasında boş saat yoktur (canlı hata, 2026-12-17).
// Saat: 2026-11-25 09:00Z (Çarşamba 12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OwnerWorkingHoursTests(PostgresFixture db) : IAsyncLifetime
{
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _owner = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _owner = session.GetProperty("membership").GetProperty("staffId").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task NewSignup_FirstBranchHours_CopiedToOwner_SoBookingPageHasSlots()
    {
        await SetBranchHoursAsync(Week("09:00", "19:00", 1, 2, 3, 4, 5, 6));

        (await OwnerDaysAsync()).ShouldBe(["1 09:00-19:00", "2 09:00-19:00", "3 09:00-19:00", "4 09:00-19:00", "5 09:00-19:00", "6 09:00-19:00"]);

        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        var service = await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Saç kesimi",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { _owner },
        });
        service.Status.ShouldBe(201, service.Body.ToString());
        var items = new[] { new { serviceId = service.Body.GetProperty("id").GetString()!, staffId = (string?)_owner } };
        var slots = await _api.SendAsync(HttpMethod.Post, $"/api/v1/public/branches/{_merkez}/availability/slots", new { items, date = "2026-11-26" });

        slots.Status.ShouldBe(200, slots.Body.ToString());
        slots.Body.GetProperty("slots").GetArrayLength().ShouldBeGreaterThan(0, "sahibin perşembe saatleri şubeden gelir");
    }

    [Fact]
    public async Task LaterBranchHoursChange_DoesNotOverwriteOwnerHours()
    {
        await SetBranchHoursAsync(Week("09:00", "19:00", 1, 2, 3, 4, 5, 6));
        var owner = await _api.GetAsync($"/api/v1/manage/staff/{_owner}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_owner}/branches/{_merkez}/working-hours",
            Week("10:00", "16:00", 2, 4), _token, owner.ETag)).Status.ShouldBe(200);

        await SetBranchHoursAsync(Week("08:00", "20:00", 1, 2, 3, 4, 5, 6, 7));

        (await OwnerDaysAsync()).ShouldBe(["2 10:00-16:00", "4 10:00-16:00"], "kopya yalnız ilk kayıtta; bağ tutulmaz");
    }

    [Fact]
    public async Task FirstBranchHours_DoNotOverwriteOwnerHoursAlreadySet()
    {
        var owner = await _api.GetAsync($"/api/v1/manage/staff/{_owner}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_owner}/branches/{_merkez}/working-hours",
            Week("10:00", "16:00", 3), _token, owner.ETag)).Status.ShouldBe(200);

        await SetBranchHoursAsync(Week("09:00", "19:00", 1, 2, 3, 4, 5, 6));

        (await OwnerDaysAsync()).ShouldBe(["3 10:00-16:00"]);
    }

    private async Task<string[]> OwnerDaysAsync()
    {
        var owner = await _api.GetAsync($"/api/v1/manage/staff/{_owner}", _token);
        owner.Status.ShouldBe(200, owner.Body.ToString());
        var hours = owner.Body.GetProperty("workingHours").EnumerateArray()
            .Single(h => string.Equals(h.GetProperty("branchId").GetString(), _merkez, StringComparison.Ordinal));
        return [.. hours.GetProperty("hours").GetProperty("days").EnumerateArray().SelectMany(d => d.GetProperty("intervals").EnumerateArray()
            .Select(i => $"{d.GetProperty("dayOfWeek").GetInt32()} {i.GetProperty("start").GetString()}-{i.GetProperty("end").GetString()}"))];
    }

    private async Task SetBranchHoursAsync(object week)
    {
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _token);
        var saved = await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _token, hours.ETag);
        saved.Status.ShouldBe(200, saved.Body.ToString());
    }

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token,
        new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" });

    private static object Week(string start, string end, params int[] days) => new
    {
        days = days.Select(d => new { dayOfWeek = d, intervals = new[] { new { start, end } } }).ToArray(),
    };
}
