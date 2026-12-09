using System.Text.Json;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-08 kabul kriteri 1 (sadakat kartı kuralı: kayıt, doğrulama, yetki); sözleşme manageGetLoyaltyProgram,
// manageUpdateLoyaltyProgram; sureler-ve-ayarlar.md § Sadakat kartı (hedef 2–50, geçerlilik 90/180/365); roller-yetkiler.md
// settings.manage (Owner), loyalty.adjust (Owner, BranchManager).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class LoyaltyProgramTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/manage/brand/loyalty-program";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _fon = null!;
    private string _boya = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var staff = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        _fon = await ServiceAsync(category, "Fön", 19000, staff);
        _boya = await ServiceAsync(category, "Boya", 125000, staff);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Get_WithoutProgram_ReturnsDefaultsWithVersionZero()
    {
        var response = await _api.GetAsync(Path, _token);

        response.Status.ShouldBe(200);
        response.ETag.ShouldBe("W/\"0\"");
        var body = response.Body;
        body.GetProperty("configured").GetBoolean().ShouldBeFalse();
        body.GetProperty("isEnabled").GetBoolean().ShouldBeFalse();
        body.GetProperty("stampTarget").GetInt32().ShouldBe(10);
        body.GetProperty("stampTargetMin").GetInt32().ShouldBe(2);
        body.GetProperty("stampTargetMax").GetInt32().ShouldBe(50);
        body.GetProperty("rewardService").ValueKind.ShouldBe(JsonValueKind.Null);
        body.GetProperty("eligibleScope").GetString().ShouldBe("AllServices");
        body.GetProperty("eligibleServiceIds").GetArrayLength().ShouldBe(0);
        body.GetProperty("rewardValidityDays").ValueKind.ShouldBe(JsonValueKind.Null);
        body.GetProperty("version").GetString().ShouldBe("W/\"0\"");
    }

    [Fact]
    public async Task Criterion1_SaveAndRead_ThenUpdateWithVersion()
    {
        var saved = await _api.WriteAsync(HttpMethod.Put, Path, Body(), _token, "W/\"0\"");

        saved.Status.ShouldBe(200, saved.Body.ToString());
        saved.Body.GetProperty("configured").GetBoolean().ShouldBeTrue();
        saved.Body.GetProperty("isEnabled").GetBoolean().ShouldBeTrue();
        saved.Body.GetProperty("rewardService").GetProperty("id").GetString().ShouldBe(_fon);
        saved.Body.GetProperty("rewardService").GetProperty("name").GetString().ShouldBe("Fön");
        var read = await _api.GetAsync(Path, _token);
        read.ETag.ShouldBe(saved.ETag);
        saved.Body.GetProperty("version").GetString().ShouldBe(saved.ETag);
        read.Body.GetProperty("version").GetString().ShouldBe(read.ETag);
        read.Body.GetProperty("stampTarget").GetInt32().ShouldBe(10);
        read.Body.GetProperty("eligibleScope").GetString().ShouldBe("AllServices");

        var selected = await _api.WriteAsync(
            HttpMethod.Put, Path, Body(target: 8, scope: "SelectedServices", eligible: [_boya], validity: 90), _token, saved.ETag);
        selected.Status.ShouldBe(200, selected.Body.ToString());
        selected.Body.GetProperty("stampTarget").GetInt32().ShouldBe(8);
        selected.Body.GetProperty("eligibleServiceIds")[0].GetString().ShouldBe(_boya);
        selected.Body.GetProperty("rewardValidityDays").GetInt32().ShouldBe(90);

        // Eski sürümle kayıt reddedilir.
        (await _api.WriteAsync(HttpMethod.Put, Path, Body(), _token, saved.ETag)).Status.ShouldBe(412);
        // Kayıt varken W/"0" de eskidir.
        (await _api.WriteAsync(HttpMethod.Put, Path, Body(), _token, "W/\"0\"")).Status.ShouldBe(412);
    }

    [Fact]
    public async Task Criterion1_DisabledWithoutReward_IsAccepted()
    {
        var saved = await _api.WriteAsync(HttpMethod.Put, Path, Body(enabled: false, reward: null), _token, "W/\"0\"");

        saved.Status.ShouldBe(200, saved.Body.ToString());
        saved.Body.GetProperty("isEnabled").GetBoolean().ShouldBeFalse();
        saved.Body.GetProperty("rewardService").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    [Theory]
    [InlineData(1)]
    [InlineData(51)]
    public async Task Criterion1_TargetOutOfRange_Returns400(int target)
    {
        var response = await _api.WriteAsync(HttpMethod.Put, Path, Body(target: target), _token, "W/\"0\"");

        response.Status.ShouldBe(400);
        response.Body.GetProperty("code").GetString().ShouldBe("validation_failed");
        response.Body.GetProperty("errors").GetProperty("stampTarget")[0].GetString().ShouldBe("out_of_range");
    }

    [Fact]
    public async Task Criterion1_InvalidRewardAndSelection_Returns400()
    {
        var missing = await _api.WriteAsync(HttpMethod.Put, Path, Body(reward: null), _token, "W/\"0\"");
        missing.Status.ShouldBe(400);
        missing.Body.GetProperty("errors").GetProperty("rewardServiceId")[0].GetString().ShouldBe("required");

        var foreign = await _api.WriteAsync(HttpMethod.Put, Path, Body(reward: "0193a8f0-0000-7000-8000-0000000000f9"), _token, "W/\"0\"");
        foreign.Status.ShouldBe(400);
        foreign.Body.GetProperty("errors").GetProperty("rewardServiceId")[0].GetString().ShouldBe("out_of_range");

        await _api.ScalarAsync<int>($"UPDATE catalog.services SET is_active = false WHERE id = '{_boya}' RETURNING 1");
        var inactive = await _api.WriteAsync(HttpMethod.Put, Path, Body(reward: _boya), _token, "W/\"0\"");
        inactive.Status.ShouldBe(400);
        inactive.Body.GetProperty("errors").GetProperty("rewardServiceId")[0].GetString().ShouldBe("out_of_range");

        var empty = await _api.WriteAsync(HttpMethod.Put, Path, Body(scope: "SelectedServices", eligible: []), _token, "W/\"0\"");
        empty.Status.ShouldBe(400);
        empty.Body.GetProperty("errors").GetProperty("eligibleServiceIds")[0].GetString().ShouldBe("required");

        var validity = await _api.WriteAsync(HttpMethod.Put, Path, Body(validity: 30), _token, "W/\"0\"");
        validity.Status.ShouldBe(400);
        validity.Body.GetProperty("errors").GetProperty("rewardValidityDays")[0].GetString().ShouldBe("out_of_range");

        (await _api.GetAsync(Path, _token)).Body.GetProperty("configured").GetBoolean().ShouldBeFalse();
    }

    [Theory]
    [InlineData("BranchManager", true)]
    [InlineData("Staff", false)]
    public async Task Criterion1_OtherRoles_AreForbidden_AndAdjustPermissionFollowsRole(string role, bool canAdjust)
    {
        var token = await _api.AddMemberAndSignInAsync(_token, "+905382741905", role, _merkez);

        (await _api.GetAsync(Path, token)).Status.ShouldBe(403);
        var put = await _api.WriteAsync(HttpMethod.Put, Path, Body(), token, "W/\"0\"");
        put.Status.ShouldBe(403);
        put.Body.GetProperty("code").GetString().ShouldBe("forbidden");

        var permissions = (await _api.GetAsync("/api/v1/manage/session", token)).Body.GetProperty("permissions")
            .EnumerateArray().Select(p => p.GetString()).ToList();
        permissions.Contains("loyalty.adjust").ShouldBe(canAdjust);
    }

    private object Body(
        bool enabled = true, int target = 10, string? reward = "fon", string scope = "AllServices", string[]? eligible = null, int? validity = null) =>
        new
        {
            isEnabled = enabled,
            stampTarget = target,
            rewardServiceId = string.Equals(reward, "fon", StringComparison.Ordinal) ? _fon : reward,
            eligibleScope = scope,
            eligibleServiceIds = eligible ?? [],
            rewardValidityDays = validity,
        };

    private async Task<string> ServiceAsync(string category, string name, long priceMinor, string staff) =>
        (await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name,
            durationMinutes = 30,
            price = new { amountMinor = priceMinor, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Never" },
            isOnlineBookable = true,
            staffIds = new[] { staff },
        })).Body.GetProperty("id").GetString()!;

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
