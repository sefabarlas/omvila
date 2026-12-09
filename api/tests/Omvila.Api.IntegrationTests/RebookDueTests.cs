using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-07-tekrar-randevu.md kabul kriterleri 3–7 ve 11; sözleşme manageListRebookDueCustomers, manageMarkCustomerCalled;
// sureler-ve-ayarlar.md § Tekrar randevu (RebookOverdueFactor 1,5; RebookCalledSnoozeDays 14); roller-yetkiler.md customer.phone.view
// (Personel 403; şube yöneticisi yalnız son ziyareti kendi şubesinde olan müşteriler).
// Saat: 2026-11-25 09:00Z (Çarşamba). Ziyaretler kapıdan gelen ve tamamlanan randevulardır; olağan aralık testte doğrudan yazılır
// (hesabı VisitIntervalTests sınar).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class RebookDueTests(PostgresFixture db) : IAsyncLifetime
{
    private const string List = "/api/v1/manage/customers/rebook-due";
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
    public async Task Criteria3_6_11_OverdueOnly_SortedByRatio_Paged_NoMessages()
    {
        var (burcu, merve, seda) = await SeedAsync();
        var outbox = await OutboxCountAsync();

        var all = await _api.GetAsync(List, _token);

        all.Status.ShouldBe(200, all.Body.ToString());
        all.Body.GetProperty("total").GetInt32().ShouldBe(2, "Merve 42 gün (oran tam 1,5) listede değil");
        Ids(all.Body).ShouldBe([seda, burcu], "33/20 = 1,65 > 43/28 = 1,54");
        all.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);
        var first = all.Body.GetProperty("items")[1];
        first.GetProperty("fullName").GetString().ShouldBe("Burcu Aydın");
        first.GetProperty("phone").GetString().ShouldBe("+905321112233");
        first.GetProperty("visitCount").GetInt32().ShouldBe(1);
        first.GetProperty("lastVisitOn").GetString().ShouldBe("2026-11-25");
        first.GetProperty("usualIntervalDays").GetInt32().ShouldBe(28);
        first.GetProperty("overdueDays").GetInt32().ShouldBe(15);
        first.GetProperty("lastServiceNames").EnumerateArray().Select(e => e.GetString()).ShouldBe(["Fön"]);
        first.GetProperty("lastStaffNames").EnumerateArray().Select(e => e.GetString()).ShouldBe(["Defne Kaya"]);
        all.Body.GetProperty("items")[0].GetProperty("overdueDays").GetInt32().ShouldBe(13);

        var page1 = await _api.GetAsync($"{List}?limit=1", _token);
        Ids(page1.Body).ShouldBe([seda]);
        page1.Body.GetProperty("total").GetInt32().ShouldBe(2);
        var page2 = await _api.GetAsync($"{List}?limit=1&cursor={page1.Body.GetProperty("nextCursor").GetString()}", _token);
        Ids(page2.Body).ShouldBe([burcu]);
        page2.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);
        (await _api.GetAsync($"{List}?limit=0", _token)).Status.ShouldBe(400);
        (await _api.GetAsync($"{List}?cursor=bozuk!", _token)).Status.ShouldBe(400);

        (await CallAsync(merve, _token)).Status.ShouldBe(204);
        (await OutboxCountAsync()).ShouldBe(outbox, "liste ve Arandı bildirim üretmez");
    }

    [Fact]
    public async Task Criterion4_UpcomingAppointment_HidesUntilCancelled()
    {
        var (burcu, _, seda) = await SeedAsync();
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = burcu,
            channel = "Phone",
            startUtc = "2027-01-08T09:00:00Z",
            items = new[] { new { serviceId = _fon, staffId = _defne } },
        });
        created.Status.ShouldBe(201, created.Body.ToString());

        Ids((await _api.GetAsync(List, _token)).Body).ShouldBe([seda], "yarın onaylı randevusu var");

        var id = created.Body.GetProperty("appointment").GetProperty("id").GetString()!;
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/cancel", new { reason = "Other" }, _token, created.ETag)).Status.ShouldBe(200);

        Ids((await _api.GetAsync(List, _token)).Body).ShouldBe([seda, burcu], "iptalden sonra yeniden listede");
    }

    [Fact]
    public async Task Criterion5_Called_HiddenFor14Days_UnlistedIs204_OtherBrandIs404()
    {
        var (burcu, merve, seda) = await SeedAsync();

        (await CallAsync(burcu, _token)).Status.ShouldBe(204);

        Ids((await _api.GetAsync(List, _token)).Body).ShouldBe([seda]);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM customers.brand_customers WHERE id = '{burcu}' AND rebook_called_utc IS NOT NULL AND rebook_called_by_user_id IS NOT NULL"))
            .ShouldBe(1);

        _factory.Clock.Advance(Duration.FromDays(14) - Duration.FromMinutes(1));
        (await _api.GetAsync(List, _token)).Body.GetProperty("total").GetInt32().ShouldBe(2, "Seda ve Merve (artık gecikti); Burcu hâlâ işaretli");
        _factory.Clock.Advance(Duration.FromMinutes(1));
        Ids((await _api.GetAsync(List, _token)).Body).ShouldContain(burcu, StringComparer.Ordinal, "14 gün dolunca yeniden görünür");

        var fresh = await CreateCustomerAsync("Oya Tekin", "+905353307241");
        (await CallAsync(fresh, _token)).Status.ShouldBe(204, "listede olmayan müşteriye de süre başlar");
        var other = await _api.SignupAsync("+905427771122", "Berber Can");
        (await CallAsync(merve, other)).Status.ShouldBe(404, "başka markanın müşterisi");
        (await CallAsync(Guid.Empty.ToString(), _token)).Status.ShouldBe(404);
    }

    [Fact]
    public async Task Criterion7_StaffIs403_BranchManagerSeesOwnBranchOnly()
    {
        var (burcu, _, seda) = await SeedAsync();
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);
        var kadikoy = (await PostAsync("/api/v1/manage/branches", new { name = "Kadıköy", addressLine = "Moda Cad. 1", district = "Kadıköy", city = "İstanbul" }))
            .Body.GetProperty("id").GetString()!;
        var otherManager = await _api.AddMemberAndSignInAsync(_token, "+905382741906", "BranchManager", kadikoy);
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", _merkez);

        (await _api.GetAsync(List, staff)).Status.ShouldBe(403);
        (await CallAsync(burcu, staff)).Status.ShouldBe(403);

        var others = await _api.GetAsync(List, otherManager);
        others.Status.ShouldBe(200, others.Body.ToString());
        others.Body.GetProperty("total").GetInt32().ShouldBe(0, "son ziyaretler Merkez'de");
        (await CallAsync(burcu, otherManager)).Status.ShouldBe(404);

        Ids((await _api.GetAsync(List, manager)).Body).ShouldBe([seda, burcu]);
        (await CallAsync(burcu, manager)).Status.ShouldBe(204);
    }

    /// <summary>
    /// Burcu (25 Kas), Merve (26 Kas), Seda (5 Ara) birer ziyaret; aralık 28, 28, 20. Saat 7 Oca 2027'ye ilerler: geçen gün 43, 42, 33.
    /// </summary>
    private async Task<(string Burcu, string Merve, string Seda)> SeedAsync()
    {
        var burcu = await CreateCustomerAsync("Burcu Aydın", "+905321112233");
        var merve = await CreateCustomerAsync("Merve Doğan", "+905334700586");
        var seda = await CreateCustomerAsync("Seda Yıldız", "+905322841963");
        await VisitAsync(burcu);
        _factory.Clock.Advance(Duration.FromDays(1));
        await VisitAsync(merve);
        _factory.Clock.Advance(Duration.FromDays(9));
        await VisitAsync(seda);
        await _api.ScalarAsync<int>($"""
            UPDATE customers.brand_customers SET usual_visit_interval_days = CASE id WHEN '{seda}' THEN 20 ELSE 28 END
            WHERE id IN ('{burcu}', '{merve}', '{seda}') RETURNING 1
            """);
        _factory.Clock.Advance(Duration.FromDays(33));
        return (burcu, merve, seda);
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

    private Task<ManageApi.Response> CallAsync(string brandCustomerId, string token) =>
        _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{brandCustomerId}/rebook-call", new { }, token);

    private Task<long> OutboxCountAsync() => _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox");

    private async Task<string> CreateCustomerAsync(string fullName, string phone)
    {
        var created = await PostAsync("/api/v1/manage/customers", new { fullName, phone });
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private static List<string> Ids(JsonElement body) =>
        [.. body.GetProperty("items").EnumerateArray().Select(i => i.GetProperty("id").GetString()!)];

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
