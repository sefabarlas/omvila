using System.Text.Json;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-11 kabul kriteri 3, 4, 9, 10, 11, 12, 13 (birleştirme ve KVKK, ürün sat, arşivdeki ürün, iade, stok düşümü, kapsam, bildirim yok); T-175 (5, 7);
// sözleşme manageSellProducts, manageGetProductSale, manageReturnProducts; Kasa satırı (purpose ProductSale, productSummary).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ProductSaleEndpointTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/manage/product-sales";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _shampoo = null!;
    private string _mask = null!;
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
        await _api.ScalarAsync<int>($"UPDATE tenancy.staff SET sale_commission_percent = 5 WHERE id = '{_defne}' RETURNING 1");
        _shampoo = await ProductAsync("Onarıcı şampuan", 42000, 12, saleCommissionPercent: 10);
        _mask = await ProductAsync("Saç maskesi", 38000, 2, saleCommissionPercent: null);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion3_Sell_StockDrops_PaymentsInCash_CommissionPerLine_NoNotification()
    {
        var outbox = await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox");

        var sold = await SellAsync([(_shampoo, 2), (_mask, 1)], [("Cash", 50000), ("Card", 72000)], _defne);

        sold.Status.ShouldBe(201, sold.Body.ToString());
        sold.ETag.ShouldNotBeNull();
        var body = sold.Body;
        body.GetProperty("total").GetProperty("amountMinor").GetInt64().ShouldBe(122000);
        body.GetProperty("status").GetString().ShouldBe("Recorded");
        body.GetProperty("sellerName").GetString().ShouldNotBeNullOrEmpty();
        body.GetProperty("lines").EnumerateArray().Select(l => l.GetProperty("name").GetString()).ShouldBe(["Onarıcı şampuan", "Saç maskesi"]);
        var payments = body.GetProperty("payments").EnumerateArray().ToList();
        payments.Select(p => p.GetProperty("purpose").GetString()).ShouldBe(["ProductSale", "ProductSale"]);
        payments[0].GetProperty("productSummary").GetString().ShouldBe("Onarıcı şampuan ×2, Saç maskesi ×1");
        (await StockAsync(_shampoo)).ShouldBe(10);
        (await StockAsync(_mask)).ShouldBe(1);
        var summary = (await _api.GetAsync($"/api/v1/manage/products?branchId={_merkez}", _token)).Body.GetProperty("summary");
        summary.GetProperty("soldThisMonthQuantity").GetInt32().ShouldBe(3);
        summary.GetProperty("soldThisMonthAmount").GetProperty("amountMinor").GetInt64().ShouldBe(122000);

        (await _api.ScalarAsync<string>(
            "SELECT string_agg(basis_minor || '/' || percent || '/' || amount_minor, ',' ORDER BY basis_minor) FROM sales.commission_entries"))
            .ShouldBe("38000/5.00/1900,84000/10.00/8400", "ürüne özel %10, yoksa personelin %5'i");
        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}", _token)).Body;
        cash.GetProperty("expectedCash").GetProperty("amountMinor").GetInt64().ShouldBe(50000);
        var row = cash.GetProperty("payments").EnumerateArray().First(p => string.Equals(p.GetProperty("method").GetString(), "Cash", StringComparison.Ordinal));
        row.GetProperty("productSaleId").GetString().ShouldBe(Id(body));
        (await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox")).ShouldBe(outbox, "ürün satışı bildirim üretmez");
    }

    [Fact]
    public async Task Criterion3And4_Mismatch409_Archived409_Validation400_NothingWritten()
    {
        var mismatch = await SellAsync([(_shampoo, 1)], [("Cash", 40000)], null);
        mismatch.Status.ShouldBe(409, mismatch.Body.ToString());
        mismatch.Body.GetProperty("code").GetString().ShouldBe("payment_total_mismatch");
        mismatch.Body.GetProperty("meta").GetProperty("expectedAmountMinor").GetInt64().ShouldBe(42000);

        var etag = (await _api.GetAsync($"/api/v1/manage/products/{_mask}?branchId={_merkez}", _token)).ETag;
        (await _api.WriteAsync(HttpMethod.Patch, $"/api/v1/manage/products/{_mask}?branchId={_merkez}", new { isActive = false }, _token, etag)).Status
            .ShouldBe(200);
        var archived = await SellAsync([(_mask, 1)], [("Cash", 38000)], null);
        archived.Status.ShouldBe(409, archived.Body.ToString());
        archived.Body.GetProperty("code").GetString().ShouldBe("product_unavailable");
        archived.Body.GetProperty("meta").GetProperty("productId").GetString().ShouldBe(_mask);

        (await SellAsync([(_shampoo, 0)], [("Cash", 42000)], null)).Body.GetProperty("errors").GetProperty("lines.quantity")[0].GetString()
            .ShouldBe("out_of_range");
        (await SellAsync([(_shampoo, 1), (_shampoo, 1)], [("Cash", 84000)], null)).Status.ShouldBe(400);
        (await SellAsync([(_shampoo, 1)], [], null)).Body.GetProperty("errors").GetProperty("payments")[0].GetString().ShouldBe("required");
        (await SellAsync([(_shampoo, 1)], [("Online", 42000)], null)).Body.GetProperty("errors").GetProperty("payments[0].method")[0].GetString()
            .ShouldBe("invalid_format", "OMVILA ödeme almaz; yöntem yalnız salonun nakit, POS veya havalesi");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.product_sales")).ShouldBe(0);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.payments")).ShouldBe(0);
    }

    [Fact]
    public async Task Criterion9_PartialReturn_Restock_RefundsCashFirst_ReversesCommission_ThenFullReturn()
    {
        var sold = await SellAsync([(_shampoo, 2)], [("Cash", 42000), ("Card", 42000)], _defne);
        var id = Id(sold.Body);
        var line = sold.Body.GetProperty("lines")[0].GetProperty("id").GetString()!;

        var first = await ReturnAsync(id, sold.ETag, line, 1, restock: true, "Alerji yaptı");
        first.Status.ShouldBe(200, first.Body.ToString());
        first.Body.GetProperty("status").GetString().ShouldBe("PartiallyReturned");
        first.Body.GetProperty("returnedAmount").GetProperty("amountMinor").GetInt64().ShouldBe(42000);
        first.Body.GetProperty("lines")[0].GetProperty("returnedQuantity").GetInt32().ShouldBe(1);
        var returned = first.Body.GetProperty("returns").EnumerateArray().ShouldHaveSingleItem();
        returned.GetProperty("reason").GetString().ShouldBe("Alerji yaptı");
        returned.GetProperty("restock").GetBoolean().ShouldBeTrue();
        (await StockAsync(_shampoo)).ShouldBe(11);
        first.Body.GetProperty("payments").EnumerateArray().Select(p => p.GetProperty("status").GetString()).ShouldBe(["Refunded", "Recorded"]);
        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}", _token)).Body;
        cash.GetProperty("expectedCash").GetProperty("amountMinor").GetInt64().ShouldBe(0, "nakit iade o günün beklenen nakdinden düşer");
        (await _api.ScalarAsync<string>(
            "SELECT string_agg(status || '/' || amount_minor, ',' ORDER BY amount_minor) FROM sales.commission_entries"))
            .ShouldBe("Reversed/-4200,Accrued/8400");

        (await ReturnAsync(id, sold.ETag, line, 1, restock: true, "Eski sürüm")).Status.ShouldBe(412);
        (await ReturnAsync(id, first.ETag, line, 2, restock: true, "Fazla")).Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition");
        (await ReturnAsync(id, first.ETag, line, 1, restock: true, " ")).Body.GetProperty("errors").GetProperty("reason")[0].GetString().ShouldBe("required");

        var second = await ReturnAsync(id, first.ETag, line, 1, restock: false, "Kutusu açılmamış");
        second.Status.ShouldBe(200, second.Body.ToString());
        second.Body.GetProperty("status").GetString().ShouldBe("Returned");
        (await StockAsync(_shampoo)).ShouldBe(11, "stoka geri ekle kapalıysa stok değişmez");
        second.Body.GetProperty("payments").EnumerateArray().Select(p => p.GetProperty("status").GetString()).ShouldBe(["Refunded", "Refunded"]);
        var detail = await _api.GetAsync($"{Path}/{id}", _token);
        detail.Status.ShouldBe(200);
        detail.Body.GetProperty("returns").GetArrayLength().ShouldBe(2);
    }

    [Fact]
    public async Task Criterion11_StaffForbidden_ManagerOtherBranch404_OtherBrand404()
    {
        var sold = await SellAsync([(_shampoo, 1)], [("Cash", 42000)], null);
        var id = Id(sold.Body);
        var line = sold.Body.GetProperty("lines")[0].GetProperty("id").GetString()!;
        var kadikoy = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/branches",
            new { name = "Kadıköy", addressLine = "Moda Cad. 1", district = "Kadıköy", city = "İstanbul" }, _token, Key())).Body.GetProperty("id").GetString()!;
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", kadikoy);
        var other = await _api.SignupAsync("+905427771122", "Berber Can");

        (await SellAsync([(_shampoo, 1)], [("Cash", 42000)], null, staff)).Status.ShouldBe(403);
        (await SellAsync([(_shampoo, 1)], [("Cash", 42000)], null, manager)).Status.ShouldBe(404, "kapsam dışı şube");
        (await _api.GetAsync($"{Path}/{id}", manager)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}/{id}", other)).Status.ShouldBe(404);
        (await ReturnAsync(id, sold.ETag, line, 1, restock: true, "Neden", other)).Status.ShouldBe(404);
        (await SellAsync([(_shampoo, 1)], [("Cash", 42000)], null, other)).Status.ShouldBe(404, "başka markanın şubesi ve ürünü");
    }

    [Fact]
    public async Task Criterion12_Merge_MovesSale_Erasure_ClearsCustomerAndReason_SaleAndStockStay()
    {
        var source = Id((await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 765 43 21" }, _token, Key())).Body);
        var target = Id((await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0533 765 43 21" }, _token, Key())).Body);
        var sold = await _api.SendAsync(HttpMethod.Post, Path, new
        {
            branchId = _merkez,
            customerId = source,
            lines = new[] { new { productId = _shampoo, quantity = 2 } },
            payments = new[] { new { method = "Cash", amount = new { amountMinor = 84000L, currency = "TRY" } } },
        }, _token, Key());
        sold.Status.ShouldBe(201, sold.Body.ToString());
        var sale = Id(sold.Body);
        var line = sold.Body.GetProperty("lines")[0].GetProperty("id").GetString();
        var returned = await _api.WriteAsync(HttpMethod.Post, $"{Path}/{sale}/returns",
            new { lines = new[] { new { lineId = line, quantity = 1 } }, restock = true, reason = "Alerji yaptı" }, _token, sold.ETag);
        returned.Status.ShouldBe(200, returned.Body.ToString());

        var merged = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/merge", new { sourceBrandCustomerId = source }, _token);
        merged.Status.ShouldBe(200, merged.Body.ToString());
        (await _api.ScalarAsync<string>($"SELECT brand_customer_id::text FROM sales.product_sales WHERE id = '{sale}'")).ShouldBe(target);

        var erased = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/deletion", new { confirmFullName = "Selin Öztürk" }, _token);
        erased.Status.ShouldBe(200, erased.Body.ToString());
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM sales.product_sales WHERE id = '{sale}' AND brand_customer_id IS NULL AND status = 'PartiallyReturned'"))
            .ShouldBe(1, "satış kalır, müşteri bağı boşalır");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM sales.product_returns WHERE product_sale_id = '{sale}' AND (reason IS NULL OR reason = '')"))
            .ShouldBe(1, "iade gerekçesi serbest metindir (T-169)");
        (await StockAsync(_shampoo)).ShouldBe(11, "stok hareketleri kalır");
    }

    private async Task<string> ProductAsync(string name, long priceMinor, int quantity, decimal? saleCommissionPercent)
    {
        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/products", new
        {
            name,
            price = new { amountMinor = priceMinor, currency = "TRY" },
            saleCommissionPercent,
            initialStock = new { branchId = _merkez, quantity },
        }, _token, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        return Id(created.Body);
    }

    private Task<ManageApi.Response> SellAsync(
        (string Product, int Quantity)[] lines, (string Method, long Amount)[] payments, string? seller, string? token = null) =>
        _api.SendAsync(HttpMethod.Post, Path, new
        {
            branchId = _merkez,
            sellerStaffId = seller,
            lines = lines.Select(l => new { productId = l.Product, quantity = l.Quantity }).ToArray(),
            payments = payments.Select(p => new { method = p.Method, amount = new { amountMinor = p.Amount, currency = "TRY" } }).ToArray(),
        }, token ?? _token, Key());

    private Task<ManageApi.Response> ReturnAsync(string id, string? etag, string line, int quantity, bool restock, string reason, string? token = null) =>
        _api.WriteAsync(HttpMethod.Post, $"{Path}/{id}/returns", new { lines = new[] { new { lineId = line, quantity } }, restock, reason }, token ?? _token, etag);

    private async Task<int> StockAsync(string product) =>
        (await _api.GetAsync($"/api/v1/manage/products/{product}?branchId={_merkez}", _token)).Body.GetProperty("stockQuantity").GetInt32();

    private static string Id(JsonElement body) => body.GetProperty("id").GetString()!;

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
