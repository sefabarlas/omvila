using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-07-tekrar-randevu.md § Olağan aralık, kabul kriterleri 1, 2, 8 (tamamlamada AppointmentCompleted olayıyla, birleştirmede
// aynı istekte yeniden hesap; KVKK silmesinde UsualVisitIntervalDays, RebookCalledUtc, RebookCalledByUserId boşalır).
// Saat: 2026-11-25 09:00Z (Çarşamba 12:00 İstanbul); kapıdan gelen randevular saatin anında başlar.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class VisitIntervalTests(PostgresFixture db) : IAsyncLifetime
{
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _fon = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Auth:AccessTokenMinutes"] = "200000",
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
            staffIds = new[] { _defne },
        })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Completion_RecomputesInterval_SameDayIsOneVisit()
    {
        var burcu = await CreateCustomerAsync("Burcu Aydın", "+905321112233");

        await VisitAsync(burcu);
        _factory.Clock.Advance(Duration.FromDays(7));
        await VisitAsync(burcu);
        (await IntervalAsync(burcu)).ShouldBeNull("iki ziyaret, tek aralık");

        _factory.Clock.Advance(Duration.FromDays(14));
        await VisitAsync(burcu);
        (await IntervalAsync(burcu)).ShouldBe(11, "aralıklar 7 ve 14: ortanca 10,5 yukarı yuvarlanır");

        _factory.Clock.Advance(Duration.FromHours(2));
        await VisitAsync(burcu);
        (await IntervalAsync(burcu)).ShouldBe(11, "aynı gündeki ikinci randevu tek ziyarettir");
        (await _api.ScalarAsync<int>($"SELECT visit_count FROM customers.brand_customers WHERE id = '{burcu}'")).ShouldBe(4, "sayaç randevu sayar");
    }

    [Fact]
    public async Task Merge_RecomputesFromCombinedHistory_ErasureClearsRebookFields()
    {
        var target = await CreateCustomerAsync("Burcu Aydın", "+905321112233");
        var source = await CreateCustomerAsync("Burcu A.", "+905334445566");
        await VisitAsync(target);
        _factory.Clock.Advance(Duration.FromDays(28));
        await VisitAsync(source);
        _factory.Clock.Advance(Duration.FromDays(28));
        await VisitAsync(target);
        (await IntervalAsync(target)).ShouldBeNull();

        var merged = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/merge", new { sourceBrandCustomerId = source }, _token);

        merged.Status.ShouldBe(200, merged.Body.ToString());
        (await IntervalAsync(target)).ShouldBe(28, "kaynağın randevusu kalan karta taşındı: 3 ziyaret");

        // "Arandı" ucu PR 5'te; KVKK silmesinin alanları boşalttığı burada doğrudan yazılan işaretle sınanır.
        await _api.ScalarAsync<int>($"UPDATE customers.brand_customers SET rebook_called_utc = now(), rebook_called_by_user_id = gen_random_uuid() WHERE id = '{target}' RETURNING 1");
        var erased = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/deletion", new { confirmFullName = "Burcu Aydın" }, _token);

        erased.Status.ShouldBeLessThan(300, erased.Body.ToString());
        (await _api.ScalarAsync<string>(
                $"SELECT coalesce(usual_visit_interval_days::text, '-') || '/' || coalesce(rebook_called_utc::text, '-') || '/' || coalesce(rebook_called_by_user_id::text, '-') FROM customers.brand_customers WHERE id = '{target}'"))
            .ShouldBe("-/-/-");
    }

    /// <summary>Kapıdan gelen randevu (doğrudan Geldi) → nakit tamamla → olayları işle.</summary>
    private async Task VisitAsync(string brandCustomerId)
    {
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId,
            channel = "WalkIn",
            startUtc = NodaTime.Text.InstantPattern.General.Format(_factory.Clock.GetCurrentInstant()),
            items = new[] { new { serviceId = _fon, staffId = _defne } },
        });
        created.Status.ShouldBe(201, created.Body.ToString());
        var id = created.Body.GetProperty("appointment").GetProperty("id").GetString()!;
        var headers = Key();
        headers["If-Match"] = created.ETag!;
        var completed = await _api.SendAsync(
            HttpMethod.Post,
            $"/api/v1/manage/appointments/{id}/complete",
            new { payments = new[] { new { method = "Cash", amount = new { amountMinor = 19000, currency = "TRY" } } } },
            _token,
            headers);
        completed.Status.ShouldBe(200, completed.Body.ToString());
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
    }

    private async Task<int?> IntervalAsync(string brandCustomerId)
    {
        var value = await _api.ScalarAsync<string>(
            $"SELECT coalesce(usual_visit_interval_days::text, '') FROM customers.brand_customers WHERE id = '{brandCustomerId}'");
        return value.Length == 0 ? null : int.Parse(value, System.Globalization.CultureInfo.InvariantCulture);
    }

    private async Task<string> CreateCustomerAsync(string fullName, string phone)
    {
        var created = await PostAsync("/api/v1/manage/customers", new { fullName, phone });
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
