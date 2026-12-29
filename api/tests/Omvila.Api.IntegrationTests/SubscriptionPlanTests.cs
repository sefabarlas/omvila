using System.Text.Json;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-192 (KARAR-GUNLUGU.md "Salon planını kendisi seçer", 28 Aralık 2026); sözleşme manageListPlans, manageSelectPlan;
// durum-makinesi.md § 8; roller-yetkiler.md subscription.manage (yalnız Owner).
// Saat: 2026-11-25 09:00Z; deneme 14 gün → 2026-12-09. KDV %20.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class SubscriptionPlanTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OwnerPhone = "+905324187705";
    private const string AdvanceJob = "Omvila.Modules.Platform.Jobs.AdvanceSubscriptionStatuses, Omvila.Modules.Platform";
    private const string SubscriptionPath = "/api/v1/manage/subscription";
    private const string PlanPath = "/api/v1/manage/subscription/plan";
    private const string PlansPath = "/api/v1/manage/subscription/plans";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Platform:VatRatePercent"] = "20" });
        _api = new ManageApi(_factory, db);
        await RemoveTestPlansAsync();
        // salon_plus kayıtta verilen deneme planıdır; solo ve salon bu testin planlarıdır.
        await _api.ScalarAsync<int>("""
            UPDATE platform.plans SET monthly_price_minor = 249000, yearly_price_minor = 2490000, included_branch_count = 2, extra_branch_price_minor = 99000
            WHERE code = 'salon_plus';
            INSERT INTO platform.plans (id, code, name, is_public, is_active, monthly_price_minor, yearly_price_minor, staff_limit, included_branch_count, extra_branch_price_minor)
            VALUES (gen_random_uuid(), 'test_solo', 'Tekil', true, true, 54900, 549000, 1, 1, NULL),
                   (gen_random_uuid(), 'test_salon', 'Salon', true, true, 129000, 1290000, 10, 1, NULL),
                   (gen_random_uuid(), 'test_no_yearly', 'Yıllıksız', true, true, 300000, NULL, NULL, NULL, NULL),
                   (gen_random_uuid(), 'test_retired', 'Eski', true, false, 100, 100, NULL, NULL, NULL);
            SELECT 1
            """);
        _token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        await _api.ScalarAsync<int>("UPDATE tenancy.brands SET email = 'salon@example.com' RETURNING 1");
    }

    public async ValueTask DisposeAsync()
    {
        await ManageApi.ResetAsync(db);
        await RemoveTestPlansAsync();
        await _factory.DisposeAsync();
    }

    [Fact]
    public async Task ListPlans_ActivePlansWithPricesTotalsAndLimits()
    {
        await AddStaffAsync(1);

        var plans = await _api.GetAsync(PlansPath, _token);

        plans.Status.ShouldBe(200, plans.Body.ToString());
        var items = plans.Body.GetProperty("items").EnumerateArray().ToList();
        items.Select(p => p.GetProperty("code").GetString()).ShouldBe(["test_solo", "test_salon", "salon_plus", "test_no_yearly"]);
        items[0].GetProperty("staffLimitExceeded").GetBoolean().ShouldBeTrue("2 etkin personel, sınır 1");
        items[1].GetProperty("staffLimitExceeded").GetBoolean().ShouldBeFalse();
        items[1].GetProperty("monthlyPrice").GetProperty("amountMinor").GetInt64().ShouldBe(129000);
        items[1].GetProperty("monthlyTotal").GetProperty("amountMinor").GetInt64().ShouldBe(154800);
        items[1].GetProperty("yearlyTotal").GetProperty("amountMinor").GetInt64().ShouldBe(1548000);
        items[1].GetProperty("staffLimit").GetInt32().ShouldBe(10);
        items[1].GetProperty("extraBranchPrice").ValueKind.ShouldBe(JsonValueKind.Null);
        items[3].GetProperty("yearlyPrice").ValueKind.ShouldBe(JsonValueKind.Null);
        items[3].GetProperty("yearlyTotal").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    // Kural: görevin ana kabul kriteri — deneme sonunda fatura seçilen planla kesilir.
    [Theory]
    [InlineData("Monthly", 129000, "2027-01-08")]
    [InlineData("Yearly", 1290000, "2027-12-08")]
    public async Task SelectInTrial_InvoiceAtTrialEndUsesSelectedPlan(string cycle, long net, string periodEnd)
    {
        var before = await DetailAsync();
        before.Body.GetProperty("version").GetString().ShouldBe(before.ETag);
        before.Body.GetProperty("planSelected").GetBoolean().ShouldBeFalse();
        before.Body.GetProperty("planChangeable").GetBoolean().ShouldBeTrue();

        var selected = await SelectAsync("test_salon", cycle, before.ETag);

        selected.Status.ShouldBe(200, selected.Body.ToString());
        selected.ETag.ShouldNotBeNull();
        selected.ETag.ShouldNotBe(before.ETag, StringComparer.Ordinal);
        selected.Body.GetProperty("status").GetString().ShouldBe("Trialing");
        selected.Body.GetProperty("trialEndsOn").GetString().ShouldBe("2026-12-09", "seçim denemeyi kısaltmaz");
        selected.Body.GetProperty("plan").GetProperty("code").GetString().ShouldBe("test_salon");
        selected.Body.GetProperty("billingCycle").GetString().ShouldBe(cycle);
        selected.Body.GetProperty("planSelected").GetBoolean().ShouldBeTrue();
        selected.Body.GetProperty("planChangeable").GetBoolean().ShouldBeTrue("ilk ödemeye kadar");
        selected.Body.GetProperty("hasOpenInvoice").GetBoolean().ShouldBeFalse();
        selected.Body.GetProperty("amountDue").GetProperty("amountMinor").GetInt64().ShouldBe(net * 120 / 100);
        (await InvoicesAsync()).ShouldBeEmpty("fatura deneme bitince kesilir");

        await AdvanceToAsync(Instant.FromUtc(2026, 12, 9, 9, 0));
        await _api.RunJobAsync(AdvanceJob);
        await _api.RunJobAsync(AdvanceJob);

        var invoice = (await InvoicesAsync()).ShouldHaveSingleItem();
        invoice.GetProperty("periodStart").GetString().ShouldBe("2026-12-09");
        invoice.GetProperty("periodEnd").GetString().ShouldBe(periodEnd);
        invoice.GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(net);
        invoice.GetProperty("total").GetProperty("amountMinor").GetInt64().ShouldBe(net * 120 / 100);
        (await _api.ScalarAsync<string>("SELECT plan_name || ':' || billing_cycle FROM platform.subscription_invoices")).ShouldBe($"Salon:{cycle}");
    }

    [Fact]
    public async Task NotSelected_NoInvoice_StatusStillAdvances_EmailsAskForPlan_SelectionThenIssuesInvoice()
    {
        await AdvanceToAsync(Instant.FromUtc(2026, 12, 6, 9, 0));
        await RunAdvanceAndDispatchAsync();
        var ending = Email("owner.trial_ending");
        ending.TextBody.ShouldContain("Planınızı seçip havale ile ödeyerek devam edebilirsiniz");
        ending.TextBody.ShouldContain("Plan seçmezseniz fatura kesilmez");
        ending.TextBody.ShouldNotContain("Salon Plus");

        await AdvanceToAsync(Instant.FromUtc(2026, 12, 9, 9, 0));
        await RunAdvanceAndDispatchAsync();
        (await InvoicesAsync()).ShouldBeEmpty();
        (await DetailAsync()).Body.GetProperty("status").GetString().ShouldBe("PastDue");
        var pastDue = Email("owner.subscription_payment_failed");
        pastDue.Subject.ShouldBe("Deneme süreniz bitti");
        pastDue.TextBody.ShouldNotContain("Salon Plus");
        pastDue.HtmlBody.ShouldContain("Plan seç");

        await AdvanceToAsync(Instant.FromUtc(2026, 12, 16, 9, 0));
        await _api.RunJobAsync(AdvanceJob);
        var readOnly = await DetailAsync();
        readOnly.Body.GetProperty("status").GetString().ShouldBe("ReadOnly");
        (await InvoicesAsync()).ShouldBeEmpty();

        var selected = await SelectAsync("test_salon", "Yearly", readOnly.ETag);

        selected.Status.ShouldBe(200, selected.Body.ToString());
        selected.Body.GetProperty("status").GetString().ShouldBe("ReadOnly", "seçim ödeme değildir");
        selected.Body.GetProperty("hasOpenInvoice").GetBoolean().ShouldBeTrue();
        var invoice = (await InvoicesAsync()).ShouldHaveSingleItem();
        invoice.GetProperty("periodStart").GetString().ShouldBe("2026-12-09");
        invoice.GetProperty("periodEnd").GetString().ShouldBe("2027-12-08");
        invoice.GetProperty("amount").GetProperty("amountMinor").GetInt64().ShouldBe(1290000);
    }

    [Fact]
    public async Task ChangeAfterInvoice_IssuedInvoiceAndAmountDueUnchanged()
    {
        (await SelectAsync("test_salon", "Monthly", (await DetailAsync()).ETag)).Status.ShouldBe(200);
        await AdvanceToAsync(Instant.FromUtc(2026, 12, 9, 9, 0));
        await _api.RunJobAsync(AdvanceJob);

        var changed = await SelectAsync("salon_plus", "Yearly", (await DetailAsync()).ETag);

        changed.Status.ShouldBe(200, changed.Body.ToString());
        changed.Body.GetProperty("plan").GetProperty("code").GetString().ShouldBe("salon_plus");
        changed.Body.GetProperty("hasOpenInvoice").GetBoolean().ShouldBeTrue();
        changed.Body.GetProperty("amountDue").GetProperty("amountMinor").GetInt64().ShouldBe(154800, "ödenecek olan kesilmiş faturadır");
        var invoice = (await InvoicesAsync()).ShouldHaveSingleItem();
        invoice.GetProperty("total").GetProperty("amountMinor").GetInt64().ShouldBe(154800);
        invoice.GetProperty("periodEnd").GetString().ShouldBe("2027-01-08");
        var notice = await NotifyAsync();
        notice.Status.ShouldBe(201, notice.Text);
        notice.Json.GetProperty("expectedAmount").GetProperty("amountMinor").GetInt64().ShouldBe(154800);
    }

    [Fact]
    public async Task Select_StaffOrBranchLimitExceeded_409WithCounts_NothingChanges()
    {
        await AddStaffAsync(1);
        var etag = (await DetailAsync()).ETag;

        var staff = await SelectAsync("test_solo", "Monthly", etag);

        staff.Status.ShouldBe(409);
        staff.Body.GetProperty("code").GetString().ShouldBe("plan_limit_exceeded");
        staff.Body.GetProperty("meta").GetProperty("staffCount").GetInt32().ShouldBe(2);
        staff.Body.GetProperty("meta").GetProperty("staffLimit").GetInt32().ShouldBe(1);

        await _api.ScalarAsync<int>("UPDATE platform.plans SET included_branch_count = 0 WHERE code = 'test_salon' RETURNING 1");
        var branch = await SelectAsync("test_salon", "Monthly", etag);
        branch.Status.ShouldBe(409);
        branch.Body.GetProperty("meta").GetProperty("branchCount").GetInt32().ShouldBe(1);
        branch.Body.GetProperty("meta").GetProperty("includedBranchCount").GetInt32().ShouldBe(0);
        (await _api.GetAsync(PlansPath, _token)).Body.GetProperty("items").EnumerateArray()
            .Single(p => string.Equals(p.GetProperty("code").GetString(), "test_salon", StringComparison.Ordinal))
            .GetProperty("branchLimitExceeded").GetBoolean().ShouldBeTrue();

        var after = await DetailAsync();
        after.ETag.ShouldBe(etag);
        after.Body.GetProperty("planSelected").GetBoolean().ShouldBeFalse();
    }

    [Fact]
    public async Task Select_InvalidInput_400_StaleVersion_412_MissingVersion_428()
    {
        var etag = (await DetailAsync()).ETag;

        FieldError(await SelectAsync("yok", "Monthly", etag), "planCode").ShouldBe("invalid_format");
        FieldError(await SelectAsync("test_retired", "Monthly", etag), "planCode").ShouldBe("invalid_format");
        FieldError(await SelectAsync(null, "Monthly", etag), "planCode").ShouldBe("required");
        FieldError(await SelectAsync("test_salon", "Weekly", etag), "billingCycle").ShouldBe("invalid_format");
        FieldError(await SelectAsync("test_salon", null, etag), "billingCycle").ShouldBe("required");
        FieldError(await SelectAsync("test_no_yearly", "Yearly", etag), "billingCycle").ShouldBe("invalid_format", "yıllık fiyat yok");
        (await SelectAsync("test_salon", "Monthly", null)).Status.ShouldBe(428);

        (await SelectAsync("test_salon", "Monthly", etag)).Status.ShouldBe(200);
        (await SelectAsync("salon_plus", "Monthly", etag)).Status.ShouldBe(412);
        (await DetailAsync()).Body.GetProperty("plan").GetProperty("code").GetString().ShouldBe("test_salon");
    }

    [Fact]
    public async Task Select_PendingNotice_409_AfterFirstPayment_409()
    {
        (await SelectAsync("test_salon", "Monthly", (await DetailAsync()).ETag)).Status.ShouldBe(200);
        (await NotifyAsync()).Status.ShouldBe(201);
        var pending = await DetailAsync();
        pending.Body.GetProperty("planChangeable").GetBoolean().ShouldBeFalse();

        var blocked = await SelectAsync("salon_plus", "Monthly", pending.ETag);
        blocked.Status.ShouldBe(409);
        blocked.Body.GetProperty("code").GetString().ShouldBe("payment_notice_already_pending");
        blocked.Body.GetProperty("meta").GetProperty("paymentNoticeId").GetString()
            .ShouldBe(pending.Body.GetProperty("pendingNotice").GetProperty("id").GetString());

        await _api.ScalarAsync<int>("""
            UPDATE platform.payment_notices SET status = 'Rejected';
            UPDATE platform.subscriptions SET status = 'Active', payment_method = 'BankTransfer', trial_ends_on = NULL RETURNING 1
            """);
        var paid = await DetailAsync();
        paid.Body.GetProperty("planChangeable").GetBoolean().ShouldBeFalse();
        var after = await SelectAsync("salon_plus", "Monthly", paid.ETag);
        after.Status.ShouldBe(409);
        after.Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition");
    }

    [Fact]
    public async Task OwnerOnly_AndAudited()
    {
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        var branch = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905324187711", "BranchManager", branch);
        var etag = (await DetailAsync()).ETag;

        (await _api.GetAsync(PlansPath, manager)).Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Post, PlanPath, new { planCode = "test_salon", billingCycle = "Monthly" }, manager, etag)).Status.ShouldBe(403);

        (await SelectAsync("test_salon", "Yearly", etag)).Status.ShouldBe(200);
        (await _api.ScalarAsync<string>("""
            SELECT actor_type || ':' || action || ':' || (changes->'planCode'->>0) || '>' || (changes->'planCode'->>1) || ':' || (changes->'billingCycle'->>1)
            FROM platform.audit_logs WHERE entity_type = 'Subscription'
            """)).ShouldBe("User:Update:salon_plus>test_salon:Yearly");
    }

    private static string? FieldError(ManageApi.Response response, string field)
    {
        response.Status.ShouldBe(400, response.Body.ToString());
        return response.Body.GetProperty("errors").GetProperty(field)[0].GetString();
    }

    private Task<ManageApi.Response> DetailAsync() => _api.GetAsync(SubscriptionPath, _token);

    private Task<ManageApi.Response> SelectAsync(string? planCode, string? billingCycle, string? etag) =>
        _api.WriteAsync(HttpMethod.Post, PlanPath, new { planCode, billingCycle }, _token, etag);

    private async Task<List<JsonElement>> InvoicesAsync() =>
        [.. (await _api.GetAsync($"{SubscriptionPath}/invoices", _token)).Body.GetProperty("items").EnumerateArray()];

    private Task<ManageApi.RawResponse> NotifyAsync() =>
        _api.SendRawAsync(
            HttpMethod.Post, $"{SubscriptionPath}/payment-notices", new MultipartFormDataContent { { new StringContent("Subscription"), "purpose" } }, _token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });

    private EmailMessage Email(string eventCode) =>
        _factory.Services.GetRequiredService<FakeEmailSender>().Sent
            .Where(e => string.Equals(e.EventCode, eventCode, StringComparison.Ordinal)).ShouldHaveSingleItem();

    private async Task RunAdvanceAndDispatchAsync()
    {
        await _api.RunJobAsync(AdvanceJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
    }

    private async Task AddStaffAsync(int count)
    {
        var branch = (await _api.GetAsync("/api/v1/manage/session", _token)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;
        for (var i = 0; i < count; i++)
        {
            var created = await _api.SendAsync(
                HttpMethod.Post, "/api/v1/manage/staff",
                new { fullName = "Zeynep Aksoy", phone = $"+90538274190{i}", role = "Staff", calendarColor = "#2F5D8A", branchIds = new[] { branch }, sendInvite = false },
                _token,
                new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });
            created.Status.ShouldBe(201, created.Body.ToString());
        }
    }

    private async Task AdvanceToAsync(Instant target)
    {
        _factory.Clock.Advance(target - _factory.Clock.GetCurrentInstant());
        _token = (await _api.SignInAsync(OwnerPhone)).Body.GetProperty("accessToken").GetString()!;
    }

    private Task<int> RemoveTestPlansAsync() =>
        _api.ScalarAsync<int>("""
            DELETE FROM platform.plans WHERE code LIKE 'test\_%';
            UPDATE platform.plans SET monthly_price_minor = NULL, yearly_price_minor = NULL, staff_limit = NULL, included_branch_count = NULL, extra_branch_price_minor = NULL;
            SELECT 1
            """);
}
