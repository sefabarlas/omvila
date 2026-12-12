using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-11 kabul kriteri 5 ("Tamamla ve ödeme al"da ürün), 4 (arşivdeki ürün), 9 (randevuya bağlı satışın iadesi); sözleşme
// manageCompleteAppointment (productLines, productSellerStaffId: ödeme önce ürün satışına, kalanı randevuya; hediye çeki ürünü ödemez).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ProductCompletionTests(PostgresFixture db) : IAsyncLifetime
{
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _boya = null!;
    private string _shampoo = null!;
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
            days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "00:00", end = "23:59" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _token, hours.ETag)).Status.ShouldBe(200);
        var defne = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/branches/{_merkez}/working-hours", week, _token, defne.ETag)).Status.ShouldBe(200);
        await _api.ScalarAsync<int>($"UPDATE tenancy.staff SET service_commission_percent = 24, sale_commission_percent = 5 WHERE id = '{_defne}' RETURNING 1");
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Renk" })).Body.GetProperty("id").GetString()!;
        _boya = (await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Boya",
            durationMinutes = 30,
            price = Amount(125000),
            priceDisplay = "Fixed",
            deposit = new { mode = "Never" },
            isOnlineBookable = true,
            staffIds = new[] { _defne },
        })).Body.GetProperty("id").GetString()!;
        _shampoo = await ProductAsync("Onarıcı şampuan", 42000, 5);
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion5_ProductAddedToTotal_PaymentSplitProductFirst_StockAndCommissions()
    {
        var (id, etag) = await WalkInAsync();

        var short1 = await CompleteAsync(id, etag, new { payments = new[] { Card(125000) }, productLines = new[] { Line(_shampoo, 1) } });
        short1.Status.ShouldBe(409, short1.Body.ToString());
        short1.Body.GetProperty("meta").GetProperty("expectedAmountMinor").GetInt64().ShouldBe(167000, "alınacak tutara ürün eklenir");

        var completed = await CompleteAsync(id, etag, new { payments = new[] { Cash(30000), Card(137000) }, productLines = new[] { Line(_shampoo, 1) } });

        completed.Status.ShouldBe(200, completed.Body.ToString());
        (await StockAsync()).ShouldBe(4);
        (await _api.ScalarAsync<string>(
            "SELECT string_agg(p.method || ':' || a.target_type || '/' || a.amount_minor, ',' ORDER BY p.method, a.target_type) FROM sales.payments p JOIN sales.payment_allocations a ON a.payment_id = p.id"))
            .ShouldBe("Card:Appointment/125000,Card:ProductSale/12000,Cash:ProductSale/30000", "ödeme önce ürün satışına, kalanı randevuya");
        (await _api.ScalarAsync<string>(
            "SELECT string_agg(type || '/' || basis_minor || '/' || amount_minor, ',' ORDER BY type) FROM sales.commission_entries"))
            .ShouldBe("Sale/42000/2100,Service/125000/30000", "hizmet primi tabanı ürün hariç; ürün primi ilk kalemin personeline");
        (await _api.ScalarAsync<string>($"SELECT appointment_id::text FROM sales.product_sales")).ShouldBe(id);
        var appointmentPayments = (await _api.GetAsync($"/api/v1/manage/appointments/{id}", _token)).Body.GetProperty("payments");
        appointmentPayments.EnumerateArray().Sum(p => p.GetProperty("amount").GetProperty("amountMinor").GetInt64()).ShouldBe(125000);
        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}", _token)).Body;
        var card = cash.GetProperty("payments").EnumerateArray().Single(p => string.Equals(p.GetProperty("method").GetString(), "Card", StringComparison.Ordinal));
        card.GetProperty("purpose").GetString().ShouldBe("Appointment");
        card.GetProperty("productSummary").GetString().ShouldBe("Onarıcı şampuan ×1");
        card.GetProperty("productAmount").GetProperty("amountMinor").GetInt64().ShouldBe(12000);
    }

    [Fact]
    public async Task Criterion5_VoucherDoesNotPayProduct_Archived409_SellerOtherBranch400_NothingWritten()
    {
        var voucher = await SellAsync(200000);
        var (id, etag) = await WalkInAsync();

        var voucherTooMuch = await CompleteAsync(id, etag, new
        {
            payments = Array.Empty<object>(),
            giftVoucherRedemptions = new[] { Use(voucher.Id, 167000) },
            productLines = new[] { Line(_shampoo, 1) },
        });
        voucherTooMuch.Status.ShouldBe(400, voucherTooMuch.Body.ToString());
        voucherTooMuch.Body.GetProperty("errors").GetProperty("giftVoucherRedemptions")[0].GetString().ShouldBe("out_of_range");

        var kadikoy = (await PostAsync("/api/v1/manage/branches",
            new { name = "Kadıköy", addressLine = "Moda Cad. 1", district = "Kadıköy", city = "İstanbul" })).Body.GetProperty("id").GetString()!;
        var mert = (await PostAsync("/api/v1/manage/staff",
            new { fullName = "Mert Demir", role = "Staff", calendarColor = "#B4532A", branchIds = new[] { kadikoy }, sendInvite = false }))
            .Body.GetProperty("id").GetString()!;
        var seller = await CompleteAsync(id, etag, new { payments = new[] { Card(167000) }, productLines = new[] { Line(_shampoo, 1) }, productSellerStaffId = mert });
        seller.Body.GetProperty("errors").GetProperty("productSellerStaffId")[0].GetString().ShouldBe("out_of_range");

        var mask = await ProductAsync("Saç maskesi", 38000, 1);
        var maskEtag = (await _api.GetAsync($"/api/v1/manage/products/{mask}?branchId={_merkez}", _token)).ETag;
        (await _api.WriteAsync(HttpMethod.Patch, $"/api/v1/manage/products/{mask}?branchId={_merkez}", new { isActive = false }, _token, maskEtag)).Status
            .ShouldBe(200);
        var archived = await CompleteAsync(id, etag, new { payments = new[] { Card(163000) }, productLines = new[] { Line(mask, 1) } });
        archived.Body.GetProperty("code").GetString().ShouldBe("product_unavailable");

        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.product_sales")).ShouldBe(0);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM sales.payment_allocations WHERE target_id = '{id}'")).ShouldBe(0);
        (await StockAsync()).ShouldBe(5);
    }

    [Fact]
    public async Task Criterion9_ReturnOfCompletionSale_RefundsOnlyProductShare()
    {
        var (id, etag) = await WalkInAsync();
        (await CompleteAsync(id, etag, new { payments = new[] { Card(167000) }, productLines = new[] { Line(_shampoo, 1) } })).Status.ShouldBe(200);
        var saleId = await _api.ScalarAsync<string>("SELECT id::text FROM sales.product_sales");
        var sale = await _api.GetAsync($"/api/v1/manage/product-sales/{saleId}", _token);
        sale.Body.GetProperty("appointmentId").GetString().ShouldBe(id);
        var line = sale.Body.GetProperty("lines")[0].GetProperty("id").GetString()!;

        var returned = await _api.WriteAsync(HttpMethod.Post, $"/api/v1/manage/product-sales/{saleId}/returns",
            new { lines = new[] { new { lineId = line, quantity = 1 } }, restock = true, reason = "Alerji yaptı" }, _token, sale.ETag);

        returned.Status.ShouldBe(200, returned.Body.ToString());
        (await _api.ScalarAsync<string>("SELECT status || '/' || refunded_amount_minor FROM sales.payments")).ShouldBe("PartiallyRefunded/42000");
        (await StockAsync()).ShouldBe(5);
    }

    private async Task<(string Id, string Code, string DisplayCode)> SellAsync(long amountMinor, int validityDays = 365, string? purchaser = null)
    {
        var sold = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/gift-vouchers", new
        {
            branchId = _merkez,
            amount = Amount(amountMinor),
            validityDays,
            paymentMethod = "Cash",
            purchaserCustomerId = purchaser,
        }, _token, Key());
        sold.Status.ShouldBe(201, sold.Body.ToString());
        return (sold.Body.GetProperty("id").GetString()!, sold.Body.GetProperty("code").GetString()!, sold.Body.GetProperty("displayCode").GetString()!);
    }

    private async Task<(string Id, string ETag)> WalkInAsync()
    {
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _merkez,
            brandCustomerId = _customer,
            channel = "WalkIn",
            startUtc = NodaTime.Text.InstantPattern.General.Format(_factory.Clock.GetCurrentInstant()),
            items = new[] { new { serviceId = _boya, staffId = _defne } },
        });
        created.Status.ShouldBe(201, created.Body.ToString());
        _factory.Clock.Advance(Duration.FromHours(1));
        return (created.Body.GetProperty("appointment").GetProperty("id").GetString()!, created.ETag!);
    }

    private async Task<string> ProductAsync(string name, long priceMinor, int quantity)
    {
        var created = await PostAsync("/api/v1/manage/products", new { name, price = Amount(priceMinor), initialStock = new { branchId = _merkez, quantity } });
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("id").GetString()!;
    }

    private async Task<int> StockAsync() =>
        (await _api.GetAsync($"/api/v1/manage/products/{_shampoo}?branchId={_merkez}", _token)).Body.GetProperty("stockQuantity").GetInt32();

    private static object Line(string product, int quantity) => new { productId = product, quantity };

    private static object Amount(long amountMinor) => new { amountMinor, currency = "TRY" };

    private static object Card(long amountMinor) => new { method = "Card", amount = Amount(amountMinor) };

    private static object Cash(long amountMinor) => new { method = "Cash", amount = Amount(amountMinor) };

    private static object Use(string voucher, long amountMinor) => new { giftVoucherId = voucher, amount = Amount(amountMinor) };

    private Task<ManageApi.Response> CompleteAsync(string id, string etag, object body) =>
        _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/complete", body, _token,
            new Dictionary<string, string>(Key(), StringComparer.Ordinal) { ["If-Match"] = etag });

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
