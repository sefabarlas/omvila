using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-08 kabul kriterleri 2–7 (tamamlamada damga, seçili hizmetler, hak doğumu, kasada hediye, uymayan hak, yalnız hediye);
// alan-modeli.md § LoyaltyProgram, LoyaltyStampEntry, LoyaltyReward; sözleşme manageCompleteAppointment (loyaltyRewardRedemption,
// 409 loyalty_reward_unavailable), PaymentMethod.LoyaltyReward. Kapıdan gelen randevu doğrudan Geldi açılır, sonra tamamlanır.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class LoyaltyCompletionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ProgramPath = "/api/v1/manage/brand/loyalty-program";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _fon = null!;
    private string _boya = null!;
    private string _kesim = null!;
    private string _customer = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Auth:AccessTokenMinutes"] = "600000",
        });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var week = new
        {
            days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "00:00", end = "23:59" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _token, hours.ETag)).Status.ShouldBe(200);
        var defne = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/branches/{_merkez}/working-hours", week, _token, defne.ETag)).Status.ShouldBe(200);
        await _api.ScalarAsync<int>($"UPDATE tenancy.staff SET service_commission_percent = 24 WHERE id = '{_defne}' RETURNING 1");
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString()!;
        _fon = await ServiceAsync(category, "Fön", 19000);
        _boya = await ServiceAsync(category, "Boya", 125000);
        _kesim = await ServiceAsync(category, "Saç kesimi", 45000);
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion2_CompletionGivesOneStamp_DisabledProgramGivesNone()
    {
        await SaveProgramAsync(target: 10);

        await CompleteWalkInAsync(_kesim);

        (await BalanceAsync()).ShouldBe(1);
        (await _api.ScalarAsync<string>("SELECT kind || '/' || delta FROM sales.loyalty_stamp_entries")).ShouldBe("Earned/1");

        await SaveProgramAsync(target: 10, enabled: false);
        await CompleteWalkInAsync(_kesim);
        (await BalanceAsync()).ShouldBe(1, "kural kapalıyken damga düşmez");
    }

    [Fact]
    public async Task Criterion3_SelectedServices_OnlyAppointmentsWithSelectedService()
    {
        await SaveProgramAsync(target: 10, scope: "SelectedServices", eligible: [_boya]);

        await CompleteWalkInAsync(_kesim);
        (await BalanceAsync()).ShouldBe(0);

        await CompleteWalkInAsync(_boya, _fon);
        (await BalanceAsync()).ShouldBe(1, "randevu başına bir damga");
    }

    [Fact]
    public async Task Criterion4_ReachingTarget_CreatesRewardForCurrentGiftService()
    {
        await SaveProgramAsync(target: 2, validity: 90);

        await CompleteWalkInAsync(_kesim);
        await CompleteWalkInAsync(_kesim);

        (await BalanceAsync()).ShouldBe(0);
        (await _api.ScalarAsync<string>(
            $"SELECT status || '/' || (service_id = '{_fon}') || '/' || (expires_on IS NOT NULL) FROM sales.loyalty_rewards")).ShouldBe("Available/true/true");
        await CompleteWalkInAsync(_kesim);
        await CompleteWalkInAsync(_kesim);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.loyalty_rewards WHERE status = 'Available'")).ShouldBe(2, "haklar birikir");
    }

    [Fact]
    public async Task Criterion5_RedeemReward_GiftItemZero_NoCommission_StillGivesStamp()
    {
        var reward = await EarnRewardAsync();
        var (id, etag, body) = await WalkInAsync(_boya, _fon);
        var fonItem = ItemId(body, 1);

        var mismatch = await CompleteAsync(id, etag, new { payments = new[] { Card(144000) }, loyaltyRewardRedemption = new { appointmentItemId = fonItem, loyaltyRewardId = reward } });
        mismatch.Status.ShouldBe(409);
        mismatch.Body.GetProperty("code").GetString().ShouldBe("payment_total_mismatch");
        mismatch.Body.GetProperty("meta").GetProperty("expectedAmountMinor").GetInt64().ShouldBe(125000);
        (await RewardStatusAsync(reward)).ShouldBe("Available", "409'da hak kullanılmaz");

        var completed = await CompleteAsync(id, etag, new { payments = new[] { Card(125000) }, loyaltyRewardRedemption = new { appointmentItemId = fonItem, loyaltyRewardId = reward } });

        completed.Status.ShouldBe(200, completed.Body.ToString());
        (await RewardStatusAsync(reward)).ShouldBe("Redeemed");
        (await _api.ScalarAsync<string>($"SELECT redeemed_appointment_item_id::text FROM sales.loyalty_rewards WHERE id = '{reward}'")).ShouldBe(fonItem);
        (await _api.ScalarAsync<string>(
            $"SELECT string_agg(p.method || '/' || p.amount_minor, ',' ORDER BY p.amount_minor) FROM sales.payments p JOIN sales.payment_allocations a ON a.payment_id = p.id WHERE a.target_id = '{id}'"))
            .ShouldBe("LoyaltyReward/0,Card/125000");
        (await _api.ScalarAsync<string>(
            $"SELECT string_agg(appointment_item_id::text || '/' || basis_minor, ',') FROM sales.commission_entries WHERE appointment_item_id IN ('{ItemId(body, 0)}', '{fonItem}')"))
            .ShouldBe($"{ItemId(body, 0)}/125000", "hediye kaleminde prim yok");
        (await BalanceAsync()).ShouldBe(1, "hediye dışı kalem damga verir");

        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}&date={Today()}", _token)).Body;
        var gift = cash.GetProperty("payments").EnumerateArray().Single(p => string.Equals(p.GetProperty("method").GetString(), "LoyaltyReward", StringComparison.Ordinal));
        gift.GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(0);
    }

    [Fact]
    public async Task Criterion6_UnusableReward_Returns409_AndWritesNothing()
    {
        var reward = await EarnRewardAsync();
        var (id, etag, body) = await WalkInAsync(_boya, _fon);

        var wrongService = await CompleteAsync(
            id, etag, new { payments = new[] { Card(19000) }, loyaltyRewardRedemption = new { appointmentItemId = ItemId(body, 0), loyaltyRewardId = reward } });
        wrongService.Status.ShouldBe(409);
        wrongService.Body.GetProperty("code").GetString().ShouldBe("loyalty_reward_unavailable");
        wrongService.Body.GetProperty("meta").GetProperty("loyaltyRewardId").GetString().ShouldBe(reward);

        var unknown = await CompleteAsync(
            id, etag, new { payments = new[] { Card(125000) }, loyaltyRewardRedemption = new { appointmentItemId = ItemId(body, 1), loyaltyRewardId = "0193a8f0-0000-7000-8000-0000000000f9" } });
        unknown.Body.GetProperty("code").GetString().ShouldBe("loyalty_reward_unavailable");

        await SaveProgramAsync(target: 2, enabled: false);
        var disabled = await CompleteAsync(
            id, etag, new { payments = new[] { Card(125000) }, loyaltyRewardRedemption = new { appointmentItemId = ItemId(body, 1), loyaltyRewardId = reward } });
        disabled.Body.GetProperty("code").GetString().ShouldBe("loyalty_reward_unavailable");

        (await RewardStatusAsync(reward)).ShouldBe("Available");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM sales.payment_allocations WHERE target_id = '{id}'")).ShouldBe(0);
        (await _api.GetAsync($"/api/v1/manage/appointments/{id}", _token)).Body.GetProperty("status").GetString().ShouldBe("CheckedIn");
    }

    [Fact]
    public async Task Criterion7_GiftOnlyAppointment_NoPayment_NoStamp()
    {
        var reward = await EarnRewardAsync();
        var (id, etag, body) = await WalkInAsync(_fon);

        var completed = await CompleteAsync(
            id, etag, new { payments = Array.Empty<object>(), loyaltyRewardRedemption = new { appointmentItemId = ItemId(body, 0), loyaltyRewardId = reward } });

        completed.Status.ShouldBe(200, completed.Body.ToString());
        (await RewardStatusAsync(reward)).ShouldBe("Redeemed");
        (await BalanceAsync()).ShouldBe(0, "yalnız hediye kalemiyle tamamlanan randevu damga vermez");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.commission_entries")).ShouldBe(2, "yalnız hakkı kazandıran iki randevunun primi");
    }

    /// <summary>Hedef 2, iki tamamlanan randevu: bir Fön hakkı.</summary>
    private async Task<string> EarnRewardAsync()
    {
        await SaveProgramAsync(target: 2);
        await CompleteWalkInAsync(_kesim);
        await CompleteWalkInAsync(_kesim);
        return await _api.ScalarAsync<string>("SELECT id::text FROM sales.loyalty_rewards WHERE status = 'Available'");
    }

    private async Task SaveProgramAsync(int target, bool enabled = true, string scope = "AllServices", string[]? eligible = null, int? validity = null)
    {
        var current = await _api.GetAsync(ProgramPath, _token);
        var saved = await _api.WriteAsync(HttpMethod.Put, ProgramPath, new
        {
            isEnabled = enabled,
            stampTarget = target,
            rewardServiceId = _fon,
            eligibleScope = scope,
            eligibleServiceIds = eligible ?? [],
            rewardValidityDays = validity,
        }, _token, current.ETag);
        saved.Status.ShouldBe(200, saved.Body.ToString());
    }

    private async Task CompleteWalkInAsync(params string[] services)
    {
        var (id, etag, body) = await WalkInAsync(services);
        var due = body.GetProperty("amountDue").GetProperty("amountMinor").GetInt64();
        var completed = await CompleteAsync(id, etag, new { payments = due > 0 ? new[] { Card(due) } : [] });
        completed.Status.ShouldBe(200, completed.Body.ToString());
    }

    private async Task<(string Id, string ETag, JsonElement Body)> WalkInAsync(params string[] services)
    {
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = _customer,
            channel = "WalkIn",
            startUtc = NodaTime.Text.InstantPattern.General.Format(_factory.Clock.GetCurrentInstant()),
            items = services.Select(s => new { serviceId = s, staffId = _defne }).ToArray(),
        });
        created.Status.ShouldBe(201, created.Body.ToString());
        var body = created.Body.GetProperty("appointment");
        _factory.Clock.Advance(Duration.FromHours(3));
        return (body.GetProperty("id").GetString()!, created.ETag!, body);
    }

    private Task<int> BalanceAsync() =>
        _api.ScalarAsync<int>($"SELECT coalesce(sum(delta), 0)::int FROM sales.loyalty_stamp_entries WHERE brand_customer_id = '{_customer}'");

    private Task<string> RewardStatusAsync(string reward) =>
        _api.ScalarAsync<string>($"SELECT status FROM sales.loyalty_rewards WHERE id = '{reward}'");

    private string Today() =>
        _factory.Clock.GetCurrentInstant().InZone(DateTimeZoneProviders.Tzdb["Europe/Istanbul"]).Date.ToString("yyyy-MM-dd", null);

    private static string ItemId(JsonElement appointment, int index) =>
        appointment.GetProperty("items").EnumerateArray().OrderBy(i => i.GetProperty("startUtc").GetString(), StringComparer.Ordinal).ElementAt(index).GetProperty("id").GetString()!;

    private static object Card(long amountMinor) => new { method = "Card", amount = new { amountMinor, currency = "TRY" } };

    private Task<ManageApi.Response> CompleteAsync(string id, string etag, object body) =>
        _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/complete", body, _token, Headers(etag, Key()));

    private async Task<string> ServiceAsync(string category, string name, long priceMinor) =>
        (await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name,
            durationMinutes = 30,
            price = new { amountMinor = priceMinor, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Never" },
            isOnlineBookable = true,
            staffIds = new[] { _defne },
        })).Body.GetProperty("id").GetString()!;

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };

    private static Dictionary<string, string> Headers(string etag, Dictionary<string, string> extra) =>
        new(extra, StringComparer.Ordinal) { ["If-Match"] = etag };
}
