using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-09 kabul kriteri 4, 5, 6, 8, 10, 11 (kasada kısmi ve tam kullanım, uymayan çek, süre dolumu, kasa ve prim, birleştirme ve
// KVKK); sözleşme manageCompleteAppointment (giftVoucherRedemptions, 409 gift_voucher_unavailable), PaymentMethod.GiftVoucher.
// Kapıdan gelen randevu doğrudan Geldi açılır, sonra tamamlanır.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class GiftVoucherCompletionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ExpireGiftVouchersJob = "Omvila.Modules.Sales.Jobs.ExpireGiftVouchers, Omvila.Modules.Sales";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _boya = null!;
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
        await _api.ScalarAsync<int>($"UPDATE tenancy.staff SET service_commission_percent = 24 WHERE id = '{_defne}' RETURNING 1");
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
        _customer = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" })).Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion4_10_PartialRedemption_PlusCard_KasaShowsButTotalsExclude_CommissionCountsVoucher()
    {
        var voucher = await SellAsync(150000);
        var (id, etag) = await WalkInAsync();

        var completed = await CompleteAsync(id, etag, new { payments = new[] { Card(21000) }, giftVoucherRedemptions = new[] { Use(voucher.Id, 104000) } });

        completed.Status.ShouldBe(200, completed.Body.ToString());
        (await _api.ScalarAsync<string>(
            $"SELECT string_agg(p.method || '/' || p.amount_minor || '/' || coalesce(p.reference, '-'), ',' ORDER BY p.amount_minor) FROM sales.payments p JOIN sales.payment_allocations a ON a.payment_id = p.id WHERE a.target_id = '{id}'"))
            .ShouldBe($"Card/21000/-,GiftVoucher/104000/{voucher.Code}");
        (await _api.ScalarAsync<long>("SELECT basis_minor FROM sales.commission_entries")).ShouldBe(125000, "çekten düşülen prim tabanında tahsil edilmiş sayılır");

        var detail = (await _api.GetAsync($"/api/v1/manage/gift-vouchers/{voucher.Id}", _token)).Body;
        detail.GetProperty("status").GetString().ShouldBe("Active");
        detail.GetProperty("balance").GetProperty("amountMinor").GetInt64().ShouldBe(46000);
        var use = detail.GetProperty("redemptions").EnumerateArray().ShouldHaveSingleItem();
        use.GetProperty("appointmentId").GetString().ShouldBe(id);
        use.GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(104000);
        use.GetProperty("serviceNames")[0].GetString().ShouldBe("Boya");
        use.GetProperty("customer").GetProperty("fullName").GetString().ShouldBe("Selin Öztürk");
        (await _api.GetAsync("/api/v1/manage/gift-vouchers", _token)).Body.GetProperty("summary").GetProperty("redeemedThisMonth")
            .GetProperty("amountMinor").GetInt64().ShouldBe(104000);

        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}&date={Today()}", _token)).Body;
        cash.GetProperty("total").GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(150000 + 21000, "çek satışı + kart; çekle ödeme toplama girmez");
        cash.GetProperty("total").GetProperty("count").GetInt32().ShouldBe(3);
        var row = cash.GetProperty("payments").EnumerateArray().Single(p => string.Equals(p.GetProperty("method").GetString(), "GiftVoucher", StringComparison.Ordinal));
        row.GetProperty("purpose").GetString().ShouldBe("Appointment");
        row.GetProperty("giftVoucherId").GetString().ShouldBe(voucher.Id);
        row.GetProperty("giftVoucherCode").GetString().ShouldBe(voucher.DisplayCode);
    }

    [Fact]
    public async Task Criterion5_WholeBalance_NoPaymentLines_VoucherRedeemed()
    {
        var voucher = await SellAsync(125000);
        var (id, etag) = await WalkInAsync();

        var completed = await CompleteAsync(id, etag, new { payments = Array.Empty<object>(), giftVoucherRedemptions = new[] { Use(voucher.Id, 125000) } });

        completed.Status.ShouldBe(200, completed.Body.ToString());
        var detail = (await _api.GetAsync($"/api/v1/manage/gift-vouchers/{voucher.Id}", _token)).Body;
        detail.GetProperty("status").GetString().ShouldBe("Redeemed");
        detail.GetProperty("balance").GetProperty("amountMinor").GetInt64().ShouldBe(0);
        var cancel = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/gift-vouchers/{voucher.Id}/cancel", new { reason = "Deneme" }, _token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["If-Match"] = (await _api.GetAsync($"/api/v1/manage/gift-vouchers/{voucher.Id}", _token)).ETag! });
        cancel.Status.ShouldBe(409, "kullanılmış çek iptal edilmez");
    }

    [Fact]
    public async Task Criterion6_UnusableVoucher_Returns409_AndWritesNothing()
    {
        var voucher = await SellAsync(50000);
        var (id, etag) = await WalkInAsync();

        var tooMuch = await CompleteAsync(id, etag, new { payments = new[] { Card(65000) }, giftVoucherRedemptions = new[] { Use(voucher.Id, 60000) } });
        tooMuch.Status.ShouldBe(409);
        tooMuch.Body.GetProperty("code").GetString().ShouldBe("gift_voucher_unavailable");
        tooMuch.Body.GetProperty("meta").GetProperty("giftVoucherId").GetString().ShouldBe(voucher.Id);

        var duplicate = await CompleteAsync(
            id, etag, new { payments = new[] { Card(105000) }, giftVoucherRedemptions = new[] { Use(voucher.Id, 10000), Use(voucher.Id, 10000) } });
        duplicate.Status.ShouldBe(409);
        duplicate.Body.GetProperty("code").GetString().ShouldBe("gift_voucher_unavailable");

        var unknown = await CompleteAsync(
            id, etag, new { payments = new[] { Card(115000) }, giftVoucherRedemptions = new[] { Use("0193a8f0-0000-7000-8000-00000000ee01", 10000) } });
        unknown.Status.ShouldBe(409);

        var mismatch = await CompleteAsync(id, etag, new { payments = new[] { Card(10000) }, giftVoucherRedemptions = new[] { Use(voucher.Id, 50000) } });
        mismatch.Status.ShouldBe(409);
        mismatch.Body.GetProperty("code").GetString().ShouldBe("payment_total_mismatch");
        mismatch.Body.GetProperty("meta").GetProperty("expectedAmountMinor").GetInt64().ShouldBe(125000);

        var tooMany = await CompleteAsync(id, etag, new
        {
            payments = new[] { Card(95000) },
            giftVoucherRedemptions = new[] { Use(voucher.Id, 10000), Use(voucher.Id, 10000), Use(voucher.Id, 10000) },
        });
        tooMany.Status.ShouldBe(400);
        tooMany.Body.GetProperty("errors").GetProperty("giftVoucherRedemptions")[0].GetString().ShouldBe("out_of_range");

        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.gift_voucher_redemptions")).ShouldBe(0);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.payments WHERE method = 'GiftVoucher'")).ShouldBe(0);
        (await _api.ScalarAsync<string>($"SELECT status FROM scheduling.appointments WHERE id = '{id}'")).ShouldBe("CheckedIn");
    }

    [Fact]
    public async Task Criterion8_ExpireJob_AfterLastDay_ThenUnavailable()
    {
        var voucher = await SellAsync(50000, validityDays: 180);
        _factory.Clock.Advance(Duration.FromDays(180));
        await _api.RunJobAsync(ExpireGiftVouchersJob);
        (await StatusAsync(voucher.Id)).ShouldBe("Active", "son gün dahil");

        _factory.Clock.Advance(Duration.FromDays(1));
        await _api.RunJobAsync(ExpireGiftVouchersJob);
        (await StatusAsync(voucher.Id)).ShouldBe("Expired");
        await _api.RunJobAsync(ExpireGiftVouchersJob);

        var (id, etag) = await WalkInAsync();
        var expired = await CompleteAsync(id, etag, new { payments = new[] { Card(115000) }, giftVoucherRedemptions = new[] { Use(voucher.Id, 10000) } });
        expired.Status.ShouldBe(409);
        expired.Body.GetProperty("code").GetString().ShouldBe("gift_voucher_unavailable");
    }

    [Fact]
    public async Task Criterion11_Merge_MovesPurchaser_Erasure_ClearsIt_VoucherStays()
    {
        var voucher = await SellAsync(100000, purchaser: _customer);
        var target = (await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0533 765 43 21" })).Body.GetProperty("id").GetString()!;

        var merged = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/merge", new { sourceBrandCustomerId = _customer }, _token);
        merged.Status.ShouldBe(200, merged.Body.ToString());
        (await _api.ScalarAsync<string>($"SELECT purchaser_brand_customer_id::text FROM sales.gift_vouchers WHERE id = '{voucher.Id}'")).ShouldBe(target);

        var erased = await _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/customers/{target}/deletion", new { confirmFullName = "Selin Öztürk" }, _token);
        erased.Status.ShouldBe(200, erased.Body.ToString());
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM sales.gift_vouchers WHERE id = '{voucher.Id}' AND purchaser_brand_customer_id IS NULL AND status = 'Active'"))
            .ShouldBe(1);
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

    private Task<string> StatusAsync(string voucher) => _api.ScalarAsync<string>($"SELECT status FROM sales.gift_vouchers WHERE id = '{voucher}'");

    private string Today() =>
        _factory.Clock.GetCurrentInstant().InZone(DateTimeZoneProviders.Tzdb["Europe/Istanbul"]).Date.ToString("yyyy-MM-dd", null);

    private static object Amount(long amountMinor) => new { amountMinor, currency = "TRY" };

    private static object Card(long amountMinor) => new { method = "Card", amount = Amount(amountMinor) };

    private static object Use(string voucher, long amountMinor) => new { giftVoucherId = voucher, amount = Amount(amountMinor) };

    private Task<ManageApi.Response> CompleteAsync(string id, string etag, object body) =>
        _api.SendAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{id}/complete", body, _token,
            new Dictionary<string, string>(Key(), StringComparer.Ordinal) { ["If-Match"] = etag });

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _token, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
