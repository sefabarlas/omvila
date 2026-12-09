using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-08 kabul kriterleri 8 (Damgayı düzelt), 9 (kural değişikliği), 10 (geçerlilik işi), 11 (birleştirme ve KVKK),
// 14 (mesaj yok); sözleşme
// manageGetCustomerLoyaltyCard, manageAdjustCustomerLoyaltyCard; sureler-ve-ayarlar.md § Sadakat kartı (ExpireLoyaltyRewards).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class LoyaltyCardTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ProgramPath = "/api/v1/manage/brand/loyalty-program";
    private const string ExpireJob = "Omvila.Modules.Sales.Jobs.ExpireLoyaltyRewards, Omvila.Modules.Sales";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _fon = null!;
    private string _customer = null!;
    private int _requests;

    private string CardPath => $"/api/v1/manage/customers/{_customer}/loyalty-card";

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600000" });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187706", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var staff = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        _fon = (await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Fön",
            durationMinutes = 30,
            price = new { amountMinor = 19000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Never" },
            isOnlineBookable = true,
            staffIds = new[] { staff },
        })).Body.GetProperty("id").GetString()!;
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Card_WithoutProgram_ReturnsNullProgram_OtherBrandCustomerIs404()
    {
        var card = await _api.GetAsync(CardPath, _token);
        card.Status.ShouldBe(200);
        card.Body.GetProperty("program").ValueKind.ShouldBe(JsonValueKind.Null);
        card.Body.GetProperty("remainingToReward").ValueKind.ShouldBe(JsonValueKind.Null);
        card.Body.GetProperty("stampCount").GetInt32().ShouldBe(0);

        var other = await _api.SignupAsync("+905324187707", "Berber Kemal");
        (await _api.GetAsync(CardPath, other)).Status.ShouldBe(404);
        (await AdjustAsync("Add", 1, "Kâğıt kart", other)).Status.ShouldBe(404);
    }

    [Fact]
    public async Task Criterion8_Adjust_AddsStamps_KeepsUserAndReason_NoMessages()
    {
        await SaveProgramAsync(target: 10);
        var outbox = await OutboxCountAsync();

        var added = await AdjustAsync("Add", 3, "  Kâğıt kart  ");

        added.Status.ShouldBe(200, added.Body.ToString());
        added.Body.GetProperty("stampCount").GetInt32().ShouldBe(3);
        added.Body.GetProperty("remainingToReward").GetInt32().ShouldBe(7);
        added.Body.GetProperty("program").GetProperty("rewardServiceName").GetString().ShouldBe("Fön");
        (await _api.ScalarAsync<string>("SELECT kind || '/' || delta || '/' || reason || '/' || (by_user_id IS NOT NULL) FROM sales.loyalty_stamp_entries"))
            .ShouldBe("Adjusted/3/Kâğıt kart/true");
        (await OutboxCountAsync()).ShouldBe(outbox, "düzeltme bildirim üretmez (kriter 14)");

        var removed = await AdjustAsync("Remove", 1, "Yanlış damga");
        removed.Body.GetProperty("stampCount").GetInt32().ShouldBe(2);
    }

    [Fact]
    public async Task Criterion8_Adjust_Validation_ConflictAndPermissions()
    {
        (await AdjustAsync("Add", 1, "Kâğıt kart")).Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition", "kural yok");
        await SaveProgramAsync(target: 10);

        var tooMany = await AdjustAsync("Remove", 1, "Yanlış damga");
        tooMany.Status.ShouldBe(400);
        tooMany.Body.GetProperty("errors").GetProperty("count")[0].GetString().ShouldBe("out_of_range");
        (await AdjustAsync("Add", 11, "Kâğıt kart")).Body.GetProperty("errors").GetProperty("count")[0].GetString().ShouldBe("out_of_range");
        var noReason = await AdjustAsync("Add", 1, "   ");
        noReason.Status.ShouldBe(400);
        noReason.Body.GetProperty("errors").GetProperty("reason")[0].GetString().ShouldBe("required");

        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741906", "Staff", _merkez);
        (await AdjustAsync("Add", 1, "Kâğıt kart", staff)).Status.ShouldBe(403);
        (await _api.GetAsync(CardPath, staff)).Status.ShouldBe(200, "kartı customer.view ile görür");
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", _merkez);
        (await AdjustAsync("Add", 1, "Kâğıt kart", manager)).Status.ShouldBe(200);

        await SaveProgramAsync(target: 10, enabled: false);
        (await AdjustAsync("Add", 1, "Kâğıt kart")).Status.ShouldBe(409);
    }

    [Fact]
    public async Task Criterion8_AddReachingTarget_CreatesReward()
    {
        await SaveProgramAsync(target: 5);
        await AdjustAsync("Add", 4, "Kâğıt kart");

        var card = (await AdjustAsync("Add", 3, "Kâğıt kart")).Body;

        card.GetProperty("stampCount").GetInt32().ShouldBe(2);
        var reward = card.GetProperty("rewards").EnumerateArray().Single();
        reward.GetProperty("serviceName").GetString().ShouldBe("Fön");
        reward.GetProperty("serviceId").GetString().ShouldBe(_fon);
        reward.GetProperty("expiresOn").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    [Fact]
    public async Task Criterion9_LoweringTarget_ConvertsStamps_DisablingHidesCard_ReenablingKeepsEverything()
    {
        await SaveProgramAsync(target: 10);
        await AdjustAsync("Add", 7, "Kâğıt kart");

        await SaveProgramAsync(target: 6);

        var card = (await _api.GetAsync(CardPath, _token)).Body;
        card.GetProperty("stampCount").GetInt32().ShouldBe(1);
        card.GetProperty("rewards").GetArrayLength().ShouldBe(1);

        await SaveProgramAsync(target: 6, enabled: false);
        var hidden = (await _api.GetAsync(CardPath, _token)).Body;
        hidden.GetProperty("program").ValueKind.ShouldBe(JsonValueKind.Null);
        hidden.GetProperty("rewards").GetArrayLength().ShouldBe(0, "kapalıyken hediye önerilmez");

        await SaveProgramAsync(target: 6);
        var back = (await _api.GetAsync(CardPath, _token)).Body;
        back.GetProperty("stampCount").GetInt32().ShouldBe(1);
        back.GetProperty("rewards").GetArrayLength().ShouldBe(1);
    }

    [Fact]
    public async Task Criterion10_Validity_SetsExpiresOn_JobExpiresAfterLastDay()
    {
        await SaveProgramAsync(target: 2, validity: 90);
        var earned = (await AdjustAsync("Add", 2, "Kâğıt kart")).Body.GetProperty("rewards")[0];
        var today = _factory.Clock.GetCurrentInstant().InZone(DateTimeZoneProviders.Tzdb["Europe/Istanbul"]).Date;
        earned.GetProperty("expiresOn").GetString().ShouldBe(today.PlusDays(90).ToString("yyyy-MM-dd", null));

        _factory.Clock.Advance(Duration.FromDays(90));
        await _api.RunJobAsync(ExpireJob);
        (await _api.ScalarAsync<string>("SELECT status FROM sales.loyalty_rewards")).ShouldBe("Available", "son gün dahil");

        _factory.Clock.Advance(Duration.FromDays(1));
        await _api.RunJobAsync(ExpireJob);
        (await _api.ScalarAsync<string>("SELECT status FROM sales.loyalty_rewards")).ShouldBe("Expired");
        await _api.RunJobAsync(ExpireJob);
        (await _api.GetAsync(CardPath, _token)).Body.GetProperty("rewards").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task Criterion11_MergeCombinesStamps_ErasureDeletesLedgerAndRewards()
    {
        await SaveProgramAsync(target: 10);
        await AdjustAsync("Add", 5, "Kâğıt kart");
        var target = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0533 765 43 21" })).Body.GetProperty("id").GetString()!;
        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/loyalty-card/adjustments", new { direction = "Add", count = 7, reason = "Kâğıt kart" }, _token, Key()))
            .Status.ShouldBe(200);

        var merged = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/merge", new { sourceBrandCustomerId = _customer }, _token);
        merged.Status.ShouldBe(200, merged.Body.ToString());

        var card = (await _api.GetAsync($"/api/v1/manage/customers/{target}/loyalty-card", _token)).Body;
        card.GetProperty("stampCount").GetInt32().ShouldBe(2);
        card.GetProperty("rewards").GetArrayLength().ShouldBe(1);

        var erased = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/deletion", new { confirmFullName = "Selin Öztürk" }, _token);
        erased.Status.ShouldBe(200, erased.Body.ToString());
        (await _api.ScalarAsync<long>("SELECT (SELECT count(*) FROM sales.loyalty_stamp_entries) + (SELECT count(*) FROM sales.loyalty_rewards)")).ShouldBe(0);
    }

    private async Task SaveProgramAsync(int target, bool enabled = true, int? validity = null)
    {
        var current = await _api.GetAsync(ProgramPath, _token);
        var saved = await _api.WriteAsync(HttpMethod.Put, ProgramPath, new
        {
            isEnabled = enabled,
            stampTarget = target,
            rewardServiceId = _fon,
            eligibleScope = "AllServices",
            eligibleServiceIds = Array.Empty<string>(),
            rewardValidityDays = validity,
        }, _token, current.ETag);
        saved.Status.ShouldBe(200, saved.Body.ToString());
    }

    private Task<ManageApi.Response> AdjustAsync(string direction, int count, string reason, string? token = null) =>
        _api.SendAsync(HttpMethod.Post, $"{CardPath}/adjustments", new { direction, count, reason }, token ?? _token, Key());

    private Task<long> OutboxCountAsync() =>
        _api.ScalarAsync<long>(
            "SELECT (SELECT count(*) FROM infra.outbox_events) + (SELECT count(*) FROM notifications.notification_outbox) + (SELECT count(*) FROM notifications.in_app_notifications)");

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8001-{Interlocked.Increment(ref _requests):D12}" };
}
