using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-09 kabul kriteri 1, 2, 3, 7, 9, 10 (satış, kod, liste ve özet, iptal, şube kapsamı, kasa satırı); roller-yetkiler.md
// payment.collect (Owner, BranchManager kendi şubesinde; personel 403); sözleşme manageListGiftVouchers, manageSellGiftVoucher,
// manageLookupGiftVoucher, manageGetGiftVoucher, manageCancelGiftVoucher, manageGetCashDay (purpose GiftVoucher).
// Saat: 2026-11-25 09:00Z (Salı 12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class GiftVoucherTests(PostgresFixture db) : IAsyncLifetime
{
    private const string Path = "/api/v1/manage/gift-vouchers";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _customer = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600000" });
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        _merkez = (await _api.GetAsync("/api/v1/manage/session", _token)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _customer = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/customers", new { fullName = "Selin Öztürk", phone = "0532 123 45 67" }, _token, Key()))
            .Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Criterion1_Sell1500ByCard_DetailCodePayment_AndCashRow()
    {
        var sold = await SellAsync(150000, "Card", _customer);
        sold.Status.ShouldBe(201, sold.Body.ToString());
        sold.ETag.ShouldNotBeNull();
        var body = sold.Body;
        var code = body.GetProperty("code").GetString()!;
        code.Length.ShouldBe(8);
        body.GetProperty("displayCode").GetString().ShouldBe($"{code[..4]}-{code[4..]}");
        body.GetProperty("status").GetString().ShouldBe("Active");
        body.GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(150000);
        body.GetProperty("balance").GetProperty("amountMinor").GetInt64().ShouldBe(150000);
        body.GetProperty("expiresOn").GetString().ShouldBe("2027-11-25");
        body.GetProperty("branchName").GetString().ShouldNotBeNullOrEmpty();
        body.GetProperty("paymentMethod").GetString().ShouldBe("Card");
        body.GetProperty("purchaser").GetProperty("fullName").GetString().ShouldBe("Selin Öztürk");
        body.GetProperty("redemptions").GetArrayLength().ShouldBe(0);

        (await _api.ScalarAsync<string>(
            "SELECT p.method || '/' || p.amount_minor || '/' || a.target_type FROM sales.payments p JOIN sales.payment_allocations a ON a.payment_id = p.id"))
            .ShouldBe("Card/150000/GiftVoucher");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.commission_entries")).ShouldBe(0, "çek satışında prim yok");

        var cash = await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}", _token);
        cash.Status.ShouldBe(200, cash.Body.ToString());
        cash.Body.GetProperty("card").GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(150000);
        var row = cash.Body.GetProperty("payments").EnumerateArray().ShouldHaveSingleItem();
        row.GetProperty("purpose").GetString().ShouldBe("GiftVoucher");
        row.GetProperty("giftVoucherId").GetString().ShouldBe(body.GetProperty("id").GetString());
        row.GetProperty("giftVoucherCode").GetString().ShouldBe(body.GetProperty("displayCode").GetString());
    }

    [Fact]
    public async Task Criterion2_Validation_400()
    {
        var bad = await _api.SendAsync(HttpMethod.Post, Path, new
        {
            branchId = _merkez,
            amount = Amount(4900),
            validityDays = 90,
            paymentMethod = "GiftVoucher",
        }, _token, Key());
        bad.Status.ShouldBe(400, bad.Body.ToString());
        bad.Body.GetProperty("errors").GetProperty("paymentMethod")[0].GetString().ShouldBe("invalid_format");

        var range = await _api.SendAsync(HttpMethod.Post, Path, new { branchId = _merkez, amount = Amount(4900), validityDays = 90, paymentMethod = "Cash" }, _token, Key());
        range.Status.ShouldBe(400);
        range.Body.GetProperty("errors").GetProperty("amount")[0].GetString().ShouldBe("out_of_range");
        range.Body.GetProperty("errors").GetProperty("validityDays")[0].GetString().ShouldBe("out_of_range");

        var unknownCustomer = await SellAsync(150000, "Cash", "0193a8f0-0000-7000-8000-00000000ee01");
        unknownCustomer.Status.ShouldBe(400);
        unknownCustomer.Body.GetProperty("errors").GetProperty("purchaserCustomerId")[0].GetString().ShouldBe("out_of_range");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.gift_vouchers")).ShouldBe(0);
    }

    [Fact]
    public async Task Criterion3_ListFilterSearchSummary_AndLookup()
    {
        var first = (await SellAsync(150000, "Cash", null)).Body;
        _factory.Clock.Advance(Duration.FromMinutes(5));
        var second = (await SellAsync(50000, "Transfer", _customer, validityDays: 180)).Body;
        _factory.Clock.Advance(Duration.FromMinutes(5));
        var cancelled = await SellAsync(20000, "Cash", null);
        var cancel = await CancelAsync(cancelled.Body.GetProperty("id").GetString()!, "Yanlış tutar girildi", cancelled.ETag);
        cancel.Status.ShouldBe(200, cancel.Body.ToString());

        var listed = await _api.GetAsync(Path, _token);
        listed.Status.ShouldBe(200, listed.Body.ToString());
        Ids(listed.Body).ShouldBe([Id(second), Id(first)], "varsayılan Active, en yeni önde");
        var summary = listed.Body.GetProperty("summary");
        summary.GetProperty("activeCount").GetInt32().ShouldBe(2);
        summary.GetProperty("activeBalance").GetProperty("amountMinor").GetInt64().ShouldBe(200000);
        summary.GetProperty("soldThisMonthCount").GetInt32().ShouldBe(2, "iptal edilen sayılmaz");
        summary.GetProperty("soldThisMonthAmount").GetProperty("amountMinor").GetInt64().ShouldBe(200000);
        summary.GetProperty("expiringSoonCount").GetInt32().ShouldBe(0);
        summary.GetProperty("redeemedThisMonth").GetProperty("amountMinor").GetInt64().ShouldBe(0);

        Ids((await _api.GetAsync($"{Path}?status=All", _token)).Body).Count.ShouldBe(3);
        Ids((await _api.GetAsync($"{Path}?status=Cancelled", _token)).Body).ShouldBe([cancelled.Body.GetProperty("id").GetString()!]);
        var fragment = second.GetProperty("code").GetString()![2..6].ToLowerInvariant();
        Ids((await _api.GetAsync($"{Path}?q={fragment[..2]}-{fragment[2..]}", _token)).Body).Contains(Id(second), StringComparer.Ordinal).ShouldBeTrue();
        var paged = await _api.GetAsync($"{Path}?limit=1", _token);
        Ids(paged.Body).ShouldBe([Id(second)]);
        var next = paged.Body.GetProperty("nextCursor").GetString()!;
        Ids((await _api.GetAsync($"{Path}?limit=1&cursor={next}", _token)).Body).ShouldBe([Id(first)]);
        (await _api.GetAsync($"{Path}?status=Nope", _token)).Status.ShouldBe(400);

        var lookup = await _api.GetAsync($"{Path}/lookup?code={second.GetProperty("displayCode").GetString()!.ToLowerInvariant()}", _token);
        lookup.Status.ShouldBe(200, lookup.Body.ToString());
        lookup.Body.GetProperty("id").GetString().ShouldBe(Id(second));
        (await _api.GetAsync($"{Path}/lookup?code=2222-2222", _token)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}/lookup?code=0000", _token)).Status.ShouldBe(404);

        var detail = await _api.GetAsync($"{Path}/{Id(first)}", _token);
        detail.Status.ShouldBe(200);
        detail.ETag.ShouldNotBeNull();
        detail.Body.GetProperty("paymentMethod").GetString().ShouldBe("Cash");
    }

    [Fact]
    public async Task Criterion7_Cancel_RefundsSalePayment_ReasonRequired_IfMatch()
    {
        var sold = await SellAsync(150000, "Cash", null);
        var id = Id(sold.Body);

        (await CancelAsync(id, " ", sold.ETag)).Body.GetProperty("errors").GetProperty("reason")[0].GetString().ShouldBe("required");
        (await CancelAsync(id, "Yanlış tutar", "W/\"1\"")).Status.ShouldBe(412);
        var cancelled = await CancelAsync(id, "Yanlış tutar girildi", sold.ETag);
        cancelled.Status.ShouldBe(200, cancelled.Body.ToString());
        string.Equals(cancelled.ETag, sold.ETag, StringComparison.Ordinal).ShouldBeFalse();
        cancelled.Body.GetProperty("status").GetString().ShouldBe("Cancelled");
        cancelled.Body.GetProperty("cancelReason").GetString().ShouldBe("Yanlış tutar girildi");
        cancelled.Body.GetProperty("cancelledUtc").GetString().ShouldNotBeNullOrEmpty();
        (await _api.ScalarAsync<string>("SELECT status || '/' || refunded_amount_minor FROM sales.payments")).ShouldBe("Refunded/150000");

        var cash = (await _api.GetAsync($"/api/v1/manage/cash?branchId={_merkez}", _token)).Body;
        cash.GetProperty("cashRefunded").GetProperty("amountMinor").GetInt64().ShouldBe(150000);
        cash.GetProperty("expectedCash").GetProperty("amountMinor").GetInt64().ShouldBe(0);

        var again = await CancelAsync(id, "Tekrar", cancelled.ETag);
        again.Status.ShouldBe(409);
        again.Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition");
    }

    [Fact]
    public async Task Permissions_StaffForbidden_BranchManagerScoped_OtherBrand404()
    {
        var sold = await SellAsync(150000, "Cash", null);
        var id = Id(sold.Body);
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);
        (await _api.GetAsync(Path, staff)).Status.ShouldBe(403);
        (await _api.GetAsync($"{Path}/lookup?code={sold.Body.GetProperty("code").GetString()}", staff)).Status.ShouldBe(403);
        (await _api.SendAsync(HttpMethod.Post, Path, SaleBody(150000, "Cash", null), staff, Key())).Status.ShouldBe(403);

        var kadikoy = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/branches",
            new { name = "Kadıköy", addressLine = "Moda Cad. 1", district = "Kadıköy", city = "İstanbul" }, _token, Key())).Body.GetProperty("id").GetString()!;
        var kadikoyManager = await _api.AddMemberAndSignInAsync(_token, "+905382741907", "BranchManager", kadikoy);
        Ids((await _api.GetAsync(Path, kadikoyManager)).Body).ShouldBeEmpty("başka şubede satılan çek listede yok");
        (await _api.GetAsync(Path, kadikoyManager)).Body.GetProperty("summary").GetProperty("activeCount").GetInt32().ShouldBe(0);
        (await _api.GetAsync($"{Path}/{id}", kadikoyManager)).Status.ShouldBe(404);
        (await CancelAsync(id, "Yanlış", sold.ETag, kadikoyManager)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}/lookup?code={sold.Body.GetProperty("code").GetString()}", kadikoyManager)).Status
            .ShouldBe(200, "çek bütün şubelerde geçerli");
        (await _api.SendAsync(HttpMethod.Post, Path, SaleBody(150000, "Cash", null), kadikoyManager, Key())).Status.ShouldBe(404, "merkez kapsam dışında");
        var own = await _api.SendAsync(HttpMethod.Post, Path, new { branchId = kadikoy, amount = Amount(50000), validityDays = 365, paymentMethod = "Cash" }, kadikoyManager, Key());
        own.Status.ShouldBe(201, own.Body.ToString());

        var other = await _api.SignupAsync("+905427771122", "Berber Can");
        (await _api.GetAsync($"{Path}/{id}", other)).Status.ShouldBe(404);
        (await _api.GetAsync($"{Path}/lookup?code={sold.Body.GetProperty("code").GetString()}", other)).Status.ShouldBe(404);
        Ids((await _api.GetAsync(Path, other)).Body).ShouldBeEmpty();
    }

    [Fact]
    public async Task SameIdempotencyKey_SellsOnce()
    {
        var key = Key();
        var first = await _api.SendAsync(HttpMethod.Post, Path, SaleBody(150000, "Cash", null), _token, key);
        var replay = await _api.SendAsync(HttpMethod.Post, Path, SaleBody(150000, "Cash", null), _token, key);

        first.Status.ShouldBe(201);
        replay.Status.ShouldBe(201);
        Id(replay.Body).ShouldBe(Id(first.Body));
        (await _api.ScalarAsync<long>("SELECT count(*) FROM sales.gift_vouchers")).ShouldBe(1);
    }

    private Task<ManageApi.Response> SellAsync(long amountMinor, string method, string? purchaser, int validityDays = 365) =>
        _api.SendAsync(HttpMethod.Post, Path, SaleBody(amountMinor, method, purchaser, validityDays), _token, Key());

    private object SaleBody(long amountMinor, string method, string? purchaser, int validityDays = 365) =>
        new { branchId = _merkez, amount = Amount(amountMinor), validityDays, paymentMethod = method, purchaserCustomerId = purchaser };

    private Task<ManageApi.Response> CancelAsync(string id, string reason, string? etag, string? token = null) =>
        _api.SendAsync(HttpMethod.Post, $"{Path}/{id}/cancel", new { reason }, token ?? _token,
            etag is null ? null : new Dictionary<string, string>(StringComparer.Ordinal) { ["If-Match"] = etag });

    private static string Id(JsonElement body) => body.GetProperty("id").GetString()!;

    private static List<string> Ids(JsonElement page) => [.. page.GetProperty("items").EnumerateArray().Select(Id)];

    private static object Amount(long amountMinor) => new { amountMinor, currency = "TRY" };

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
