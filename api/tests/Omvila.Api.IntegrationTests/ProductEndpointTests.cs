using System.Text.Json;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-11 kabul kriteri 1, 2, 7, 8, 10, 11, 13 (ürün tanımı, stok girişi ve çıkışı, düşük stok, sayım, arşiv, kapsam, bildirim yok);
// roller-yetkiler.md product.manage (Owner), stock.manage (Owner, BranchManager kendi şubesinde), payment.collect (okuma); sözleşme
// manageListProducts, manageCreateProduct, manageGetProduct, manageUpdateProduct, manageRecordStockMovement, manageRecordStockCount.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ProductEndpointTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/manage/products";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _kadikoy = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600000" });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        _merkez = (await _api.GetAsync("/api/v1/manage/session", _token)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _kadikoy = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/branches",
            new { name = "Kadıköy", addressLine = "Moda Cad. 1", district = "Kadıköy", city = "İstanbul" }, _token, Key())).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion1_Create_InitialStockInOneBranch_UniqueNameAndBarcode()
    {
        var created = await CreateAsync("Onarıcı şampuan 250 ml", 42000, _kadikoy, 12, barcode: "8690000000011");
        created.Status.ShouldBe(201, created.Body.ToString());
        created.ETag.ShouldNotBeNull();
        var body = created.Body;
        body.GetProperty("name").GetString().ShouldBe("Onarıcı şampuan 250 ml");
        body.GetProperty("price").GetProperty("amountMinor").GetInt64().ShouldBe(42000);
        body.GetProperty("lowStockThreshold").GetInt32().ShouldBe(3);
        body.GetProperty("branchId").GetString().ShouldBe(_kadikoy);
        body.GetProperty("stockQuantity").GetInt32().ShouldBe(12);
        body.GetProperty("stockStatus").GetString().ShouldBe("InStock");
        var movement = body.GetProperty("movements").EnumerateArray().ShouldHaveSingleItem();
        movement.GetProperty("kind").GetString().ShouldBe("Received");
        movement.GetProperty("delta").GetInt32().ShouldBe(12);
        var id = Id(body);
        (await DetailAsync(id, _merkez)).GetProperty("stockQuantity").GetInt32().ShouldBe(0, "diğer şubede stok 0");

        var sameName = await CreateAsync(" onarıcı ŞAMPUAN 250 ml", 42000, null, 0);
        sameName.Status.ShouldBe(400, sameName.Body.ToString());
        sameName.Body.GetProperty("errors").GetProperty("name")[0].GetString().ShouldBe("already_exists");
        var sameBarcode = await CreateAsync("Saç maskesi", 38000, null, 0, barcode: "8690000000011");
        sameBarcode.Body.GetProperty("errors").GetProperty("barcode")[0].GetString().ShouldBe("already_exists");
        (await CreateAsync("Saç maskesi", 0, null, 0)).Body.GetProperty("errors").GetProperty("price")[0].GetString().ShouldBe("out_of_range");
        (await CreateAsync("Saç maskesi", 38000, _kadikoy, 10000)).Body.GetProperty("errors").GetProperty("initialStock.quantity")[0].GetString()
            .ShouldBe("out_of_range");
        (await _api.ScalarAsync<long>(
                $"SELECT count(*) FROM sales.products WHERE brand_id = (SELECT brand_id FROM sales.products WHERE id = '{Guid.Parse(id)}')"))
            .ShouldBe(1, "bu markada tek ürün");
    }

    [Fact]
    public async Task Criterion2_StockMovements_ManagerOwnBranch_StaffForbidden()
    {
        var id = Id((await CreateAsync("Onarıcı şampuan 250 ml", 42000, _kadikoy, 12)).Body);
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", _kadikoy);
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _kadikoy);

        var received = await MoveAsync(id, _kadikoy, "Received", 6, manager);
        received.Status.ShouldBe(200, received.Body.ToString());
        received.Body.GetProperty("stockQuantity").GetInt32().ShouldBe(18);
        var consumed = await MoveAsync(id, _kadikoy, "Consumed", 1, manager, "Salonda kullanıldı");
        consumed.Body.GetProperty("stockQuantity").GetInt32().ShouldBe(17);
        consumed.Body.GetProperty("movements")[0].GetProperty("kind").GetString().ShouldBe("Consumed");
        consumed.Body.GetProperty("movements")[0].GetProperty("delta").GetInt32().ShouldBe(-1);
        consumed.Body.GetProperty("movements")[0].GetProperty("note").GetString().ShouldBe("Salonda kullanıldı");

        (await MoveAsync(id, _merkez, "Received", 1, manager)).Status.ShouldBe(404, "kapsam dışı şube");
        (await MoveAsync(id, _kadikoy, "Received", 1, staff)).Status.ShouldBe(403);
        (await MoveAsync(id, _kadikoy, "Received", 0, manager)).Status.ShouldBe(400);
        (await MoveAsync(id, _kadikoy, "Received", 10000, manager)).Status.ShouldBe(400);
        (await MoveAsync(id, _kadikoy, "Sold", 1, manager)).Body.GetProperty("errors").GetProperty("kind")[0].GetString().ShouldBe("invalid_format");
        (await CreateAsync("Saç maskesi", 38000, _kadikoy, 1, token: manager)).Status.ShouldBe(403, "ürün tanımı yalnız işletme sahibi");
        (await _api.GetAsync($"{Path}?branchId={_kadikoy}", staff)).Status.ShouldBe(403);
        (await _api.GetAsync($"{Path}?branchId={_kadikoy}", manager)).Status.ShouldBe(200);
        (await _api.GetAsync($"{Path}?branchId={_merkez}", manager)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}/{id}?branchId={_merkez}", manager)).Status.ShouldBe(404);
    }

    [Fact]
    public async Task Criterion6And7_LowAndOutFilters_SummaryExcludesArchived_NoNotification()
    {
        var outbox = await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox");
        var shampoo = Id((await CreateAsync("Onarıcı şampuan 250 ml", 42000, _merkez, 12)).Body);
        var mask = Id((await CreateAsync("Saç maskesi", 38000, _merkez, 2)).Body);
        var serum = Id((await CreateAsync("Uç serumu", 29000, _merkez, 0)).Body);
        var oil = Id((await CreateAsync("Argan yağı", 31000, _merkez, 1)).Body);
        (await MoveAsync(serum, _merkez, "Damaged", 1, _token)).Body.GetProperty("stockQuantity").GetInt32().ShouldBe(-1, "stok eksiye düşebilir");
        (await PatchAsync(oil, new { isActive = false })).Status.ShouldBe(200);

        Names(await ListAsync("All")).ShouldBe(["Onarıcı şampuan 250 ml", "Saç maskesi", "Uç serumu"], "ada göre sıralı, arşiv yok");
        Names(await ListAsync("Low")).ShouldBe(["Saç maskesi"]);
        Names(await ListAsync("Out")).ShouldBe(["Uç serumu"]);
        Names(await ListAsync("Archived")).ShouldBe(["Argan yağı"]);
        Names(await ListAsync("All", "şamp")).ShouldBe(["Onarıcı şampuan 250 ml"]);
        var serumRow = (await ListAsync("Out")).GetProperty("items")[0];
        serumRow.GetProperty("stockQuantity").GetInt32().ShouldBe(-1);
        serumRow.GetProperty("stockStatus").GetString().ShouldBe("Out");

        var summary = (await ListAsync("Archived")).GetProperty("summary");
        summary.GetProperty("activeCount").GetInt32().ShouldBe(3);
        summary.GetProperty("stockQuantity").GetInt32().ShouldBe(14, "eksi stok 0 sayılır, arşiv sayılmaz");
        summary.GetProperty("lowStockCount").GetInt32().ShouldBe(1);
        summary.GetProperty("outOfStockCount").GetInt32().ShouldBe(1);
        IsNull(summary, "lastCountedUtc").ShouldBeTrue();
        (await _api.GetAsync($"{Path}?branchId={_merkez}&filter=low", _token)).Status.ShouldBe(400);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox")).ShouldBe(outbox, "stok bildirim üretmez");
        shampoo.ShouldNotBeNull();
        mask.ShouldNotBeNull();
    }

    [Fact]
    public async Task Criterion8_Count_OnlyDifferenceWritten_UnsentUnchanged_LastCountInSummary()
    {
        var shampoo = Id((await CreateAsync("Onarıcı şampuan 250 ml", 42000, _merkez, 15)).Body);
        var mask = Id((await CreateAsync("Saç maskesi", 38000, _merkez, 4)).Body);
        var serum = Id((await CreateAsync("Uç serumu", 29000, _merkez, 7)).Body);

        var counted = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/stock-counts", new
        {
            branchId = _merkez,
            note = "Ay sonu",
            lines = new object[] { new { productId = shampoo, countedQuantity = 14 }, new { productId = mask, countedQuantity = 4 } },
        }, _token, Key());
        counted.Status.ShouldBe(201, counted.Body.ToString());
        var lines = counted.Body.GetProperty("lines").EnumerateArray().ToList();
        lines.Select(l => l.GetProperty("delta").GetInt32()).ShouldBe([-1, 0]);
        lines[0].GetProperty("expectedQuantity").GetInt32().ShouldBe(15);
        lines[0].GetProperty("productName").GetString().ShouldBe("Onarıcı şampuan 250 ml");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.product_stock_movements WHERE kind = 'Counted'")).ShouldBe(1);
        (await DetailAsync(shampoo, _merkez)).GetProperty("stockQuantity").GetInt32().ShouldBe(14);
        (await DetailAsync(serum, _merkez)).GetProperty("stockQuantity").GetInt32().ShouldBe(7, "gönderilmeyen ürün değişmez");
        (await ListAsync("All")).GetProperty("summary").GetProperty("lastCountedUtc").GetString().ShouldNotBeNull();

        var duplicate = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/stock-counts", new
        {
            branchId = _merkez,
            lines = new object[] { new { productId = shampoo, countedQuantity = 1 }, new { productId = shampoo, countedQuantity = 2 } },
        }, _token, Key());
        duplicate.Status.ShouldBe(400, duplicate.Body.ToString());
        (await PatchAsync(serum, new { isActive = false })).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/stock-counts", new
        {
            branchId = _merkez,
            lines = new object[] { new { productId = serum, countedQuantity = 1 } },
        }, _token, Key())).Status.ShouldBe(404, "arşivdeki ürün sayılmaz");
    }

    [Fact]
    public async Task Criterion10_UpdateAndArchive_IfMatch_NullClears_RestoreChecksName()
    {
        var created = await CreateAsync("Onarıcı şampuan 250 ml", 42000, _merkez, 3, barcode: "8690000000011");
        var id = Id(created.Body);
        var patched = await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}",
            new { price = new { amountMinor = 45000, currency = "TRY" }, barcode = (string?)null, saleCommissionPercent = 10 }, _token, created.ETag);
        patched.Status.ShouldBe(200, patched.Body.ToString());
        patched.Body.GetProperty("price").GetProperty("amountMinor").GetInt64().ShouldBe(45000);
        IsNull(patched.Body, "barcode").ShouldBeTrue();
        patched.Body.GetProperty("saleCommissionPercent").GetDecimal().ShouldBe(10m);
        patched.Body.GetProperty("stockQuantity").GetInt32().ShouldBe(3);
        (await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}", new { name = "Yeni ad" }, _token, created.ETag)).Status
            .ShouldBe(412);

        var archived = await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}", new { isActive = false }, _token, patched.ETag);
        archived.Body.GetProperty("isActive").GetBoolean().ShouldBeFalse();
        (await CreateAsync("Onarıcı şampuan 250 ml", 42000, null, 0)).Status.ShouldBe(201, "ad yalnız aktif ürünlerde benzersiz");
        var restore = await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}", new { isActive = true }, _token, archived.ETag);
        restore.Status.ShouldBe(400, restore.Body.ToString());
        restore.Body.GetProperty("errors").GetProperty("name")[0].GetString().ShouldBe("already_exists");

        var manager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", _merkez);
        (await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}", new { name = "Yeni ad" }, manager, archived.ETag)).Status.ShouldBe(403);
    }

    [Fact]
    public async Task Criterion11_OtherBrand_Is404_AndRlsHidesRows()
    {
        var id = Id((await CreateAsync("Onarıcı şampuan 250 ml", 42000, _merkez, 3)).Body);
        var other = await _api.SignupAsync("+905427771122", "Berber Can");
        var otherBranch = (await _api.GetAsync("/api/v1/manage/session", other)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;

        (await _api.GetAsync($"{Path}/{id}?branchId={otherBranch}", other)).Status.ShouldBe(404);
        (await MoveAsync(id, otherBranch, "Received", 1, other)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}?branchId={_merkez}", other)).Status.ShouldBe(404);
        Names(await ListAsync("All", token: other, branchId: otherBranch)).ShouldBeEmpty();
    }

    private Task<ManageApi.Response> CreateAsync(string name, long priceMinor, string? branchId, int quantity, string? barcode = null, string? token = null) =>
        _api.SendAsync(HttpMethod.Post, Path, new
        {
            name,
            barcode,
            price = new { amountMinor = priceMinor, currency = "TRY" },
            initialStock = branchId is null ? null : new { branchId, quantity },
        }, token ?? _token, Key());

    private Task<ManageApi.Response> MoveAsync(string id, string branchId, string kind, int quantity, string token, string? note = null) =>
        _api.SendAsync(HttpMethod.Post, $"{Path}/{id}/stock-movements", new { branchId, kind, quantity, note }, token, Key());

    private async Task<ManageApi.Response> PatchAsync(string id, object body)
    {
        var etag = (await _api.GetAsync($"{Path}/{id}?branchId={_merkez}", _token)).ETag;
        return await _api.WriteAsync(HttpMethod.Patch, $"{Path}/{id}?branchId={_merkez}", body, _token, etag);
    }

    private async Task<JsonElement> DetailAsync(string id, string branchId)
    {
        var detail = await _api.GetAsync($"{Path}/{id}?branchId={branchId}", _token);
        detail.Status.ShouldBe(200, detail.Body.ToString());
        return detail.Body;
    }

    private async Task<JsonElement> ListAsync(string filter, string? q = null, string? token = null, string? branchId = null)
    {
        var list = await _api.GetAsync($"{Path}?branchId={branchId ?? _merkez}&filter={filter}{(q is null ? string.Empty : $"&q={Uri.EscapeDataString(q)}")}", token ?? _token);
        list.Status.ShouldBe(200, list.Body.ToString());
        return list.Body;
    }

    private static List<string> Names(JsonElement page) =>
        [.. page.GetProperty("items").EnumerateArray().Select(i => i.GetProperty("name").GetString()!)];

    // Boş isteğe bağlı alan yanıta yazılmaz (api AGENTS.md § Uç eşleme).
    private static bool IsNull(JsonElement body, string name) =>
        !body.TryGetProperty(name, out var value) || value.ValueKind == JsonValueKind.Null;

    private static string Id(JsonElement body) => body.GetProperty("id").GetString()!;

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
