using System.Text.Json;
using Microsoft.Extensions.Configuration;
using NodaTime;
using Omvila.Host.PlatformUsers;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-06 KK4 (Destek kontör ekleyemez, plan ve durum değiştiremez: 403; Yönetici ekler, denetime yazılır) ve KK5 (marka
// detayının her açılışı AuditLog(View); telefonlar maskeli); K2 (platform girişi telefon + SMS kodu, kullanıcı komutla); K3 rol matrisi;
// ADR-0007 (aud=admin jetonu başka yüzeyde geçmez, yenileme jetonu gövdede ve döner); alan-modeli.md § User.PlatformRole (marka
// üyesi de olabilir, T-128); sözleşme admin-auth, admin-overview, admin-brands; T-116 (7), T-119. Saat: 2026-11-25 09:00Z (12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class AdminPlatformTests(PostgresFixture db) : IAsyncLifetime
{
    private const string AdminPhone = "+905550009901";
    private const string SupportPhone = "+905550009902";
    private const string FinancePhone = "+905550009903";
    private const string DefnePhone = "+905324187705";
    private const string KaanPhone = "+905324187706";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _defneToken = null!;
    private string _defneBrand = null!;
    private string _kaanBrand = null!;
    private int _requests;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600" });
        _api = new ManageApi(_factory, db);
        _defneToken = await _api.SignupAsync(DefnePhone, "Kuaför Defne");
        _defneBrand = (await _api.GetAsync("/api/v1/manage/session", _defneToken)).Body.GetProperty("brand").GetProperty("id").GetString()!;
        var kaanToken = await _api.SignupAsync(KaanPhone, "Berber Kaan");
        _kaanBrand = (await _api.GetAsync("/api/v1/manage/session", kaanToken)).Body.GetProperty("brand").GetProperty("id").GetString()!;
        (await CreatePlatformUserAsync(AdminPhone, "Deniz Yılmaz", "PlatformAdmin")).ShouldBe(0);
        (await CreatePlatformUserAsync(SupportPhone, "Ayşe Demir", "PlatformSupport")).ShouldBe(0);
        (await CreatePlatformUserAsync(FinancePhone, "Can Aydın", "PlatformFinance")).ShouldBe(0);
    }

    public async ValueTask DisposeAsync()
    {
        await _api.ScalarAsync<long>("""
            DELETE FROM platform.payment_notices;
            DELETE FROM platform.subscription_invoices;
            WITH s AS (DELETE FROM platform.subscriptions RETURNING 1), p AS (DELETE FROM platform.plans WHERE code IN ('solo', 'tiny', 'retired') RETURNING 1)
            SELECT (SELECT count(*) FROM s) + (SELECT count(*) FROM p)
            """);
        await _factory.DisposeAsync();
    }

    // ───────── Platform kullanıcısı komutu (K2) ─────────

    [Fact]
    public async Task Command_IsIdempotent_UpdatesRole_AcceptsBrandMember_AndRefusesBadInput()
    {
        var output = new StringWriter();
        (await CreatePlatformUserAsync(SupportPhone, "Ayşe Demir", "PlatformFinance", output)).ShouldBe(0);
        output.ToString().ShouldContain("güncellendi: 0555 *** ** 02 (PlatformFinance)");
        output.ToString().ShouldNotContain("0009902");
        (await _api.ScalarAsync<string>($"SELECT platform_role || ':' || count(*) OVER () FROM identity.users WHERE phone_e164 = '{SupportPhone}'"))
            .ShouldBe("PlatformFinance:1");

        // Marka üyesi platform kullanıcısı olabilir (T-128); adı boşsa komuttaki ad yazılır, doluysa salonda görünen adı değişmez.
        await _api.ScalarAsync<int>($"UPDATE identity.users SET full_name = NULL WHERE phone_e164 = '{DefnePhone}' RETURNING 1");
        var member = new StringWriter();
        (await CreatePlatformUserAsync(DefnePhone, "Defne Kaya", "PlatformAdmin", member)).ShouldBe(0);
        member.ToString().ShouldContain("güncellendi: 0532 *** ** 05 (PlatformAdmin)");
        (await _api.ScalarAsync<string>($"SELECT full_name || ':' || platform_role FROM identity.users WHERE phone_e164 = '{DefnePhone}'"))
            .ShouldBe("Defne Kaya:PlatformAdmin");
        (await CreatePlatformUserAsync(DefnePhone, "Başka Ad", "PlatformSupport")).ShouldBe(0);
        (await _api.ScalarAsync<string>($"SELECT full_name || ':' || platform_role FROM identity.users WHERE phone_e164 = '{DefnePhone}'"))
            .ShouldBe("Defne Kaya:PlatformSupport");

        (await CreatePlatformUserAsync("+905550009909", "Deniz Kara", "Owner")).ShouldBe(1);
        (await CreatePlatformUserAsync("02124445566", "Deniz Kara", "PlatformAdmin")).ShouldBe(1);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM identity.users WHERE platform_role IS NOT NULL")).ShouldBe(4);
    }

    [Fact]
    public async Task BrandOwnerWithPlatformRole_SignsInToBothPanels_WithSeparateTokens()
    {
        (await CreatePlatformUserAsync(DefnePhone, "Defne Kaya", "PlatformAdmin")).ShouldBe(0);

        var salon = await _api.SignInAsync(DefnePhone);
        salon.Status.ShouldBe(200, salon.Body.ToString());
        salon.Body.GetProperty("result").GetString().ShouldBe("SignedIn");
        var manageToken = salon.Body.GetProperty("accessToken").GetString()!;

        var (adminToken, _) = await AdminSignInAsync(DefnePhone);
        (await _api.GetAsync("/api/v1/admin/overview", adminToken)).Status.ShouldBe(200);
        (await _api.GetAsync("/api/v1/admin/overview", manageToken)).Status.ShouldBe(401, "salon jetonu admin yüzeyinde geçmez");
        (await _api.GetAsync("/api/v1/manage/branches", adminToken)).Status.ShouldBe(401, "admin jetonu salon yüzeyinde geçmez");
        (await _api.GetAsync("/api/v1/manage/branches", manageToken)).Status.ShouldBe(200);
    }

    // ───────── Giriş (K2, ADR-0007) ─────────

    [Fact]
    public async Task Login_IssuesAdminTokens_SessionHasRoleMatrix_AndAudienceDoesNotCrossSurfaces()
    {
        var (access, refresh) = await AdminSignInAsync(SupportPhone);

        var session = await _api.GetAsync("/api/v1/admin/session", access);
        session.Status.ShouldBe(200, session.Body.ToString());
        session.Body.GetProperty("role").GetString().ShouldBe("PlatformSupport");
        session.Body.GetProperty("user").GetProperty("fullName").GetString().ShouldBe("Ayşe Demir");
        session.Body.GetProperty("user").GetProperty("phoneMasked").GetString().ShouldBe("0555 *** ** 02");
        Strings(session.Body.GetProperty("permissions")).ShouldBe(
            ["platform.brands.view", "platform.payments.match", "platform.sms-senders.decide", "platform.plans.view", "platform.audit.view", "platform.app-versions.view"]);
        (await _api.ScalarAsync<string>("SELECT audience || ':' || client_type FROM identity.refresh_tokens WHERE audience = 'admin'")).ShouldBe("admin:Web");
        (await _api.ScalarAsync<string>("SELECT purpose FROM identity.otp_challenges ORDER BY created_utc DESC LIMIT 1")).ShouldBe("AdminLogin");
        (await _api.ScalarAsync<string>("SELECT action || ':' || entity_type || ':' || actor_type FROM platform.audit_logs WHERE entity_type = 'PlatformSession'"))
            .ShouldBe("Create:PlatformSession:PlatformUser");

        // Bir yüzeyin jetonu diğerinde geçmez (ADR-0007).
        (await _api.GetAsync("/api/v1/manage/session", access)).Status.ShouldBe(401);
        (await _api.GetAsync("/api/v1/admin/session", _defneToken)).Status.ShouldBe(401);
        (await _api.GetAsync("/api/v1/admin/overview", _defneToken)).Status.ShouldBe(401);

        // Yenileme jetonu HttpOnly oturum çerezinde, gövdede yok (A3 bulgu 16); X-Requested-With'siz çerez isteği 401.
        // Kullanılmış jeton yeniden gelirse zincir iptal; salon yenileme ucu admin jetonunu kabul etmez.
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/refresh", null, headers: new Dictionary<string, string>(StringComparer.Ordinal) { ["Cookie"] = refresh }))
            .Status.ShouldBe(401, "X-Requested-With yok");
        var rotated = await AdminRefreshAsync(refresh);
        rotated.Status.ShouldBe(200, rotated.Body.ToString());
        rotated.Body.TryGetProperty("refreshToken", out _).ShouldBeFalse();
        var next = AdminCookie(rotated);
        string.Equals(next, refresh, StringComparison.Ordinal).ShouldBeFalse();
        (await _api.GetAsync("/api/v1/admin/session", rotated.Body.GetProperty("accessToken").GetString()!)).Status.ShouldBe(200);
        var reused = await AdminRefreshAsync(refresh);
        reused.Status.ShouldBe(401);
        reused.Header("Set-Cookie")!.ShouldStartWith("omvila_admin_rt=;");
        (await AdminRefreshAsync(next)).Status.ShouldBe(401, "zincir iptal edildi");
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/auth/refresh", null, headers: AdminCookieHeaders(next.Replace("omvila_admin_rt=", "omvila_rt=", StringComparison.Ordinal))))
            .Status.ShouldBe(401);
    }

    [Fact]
    public async Task SignIn_SetsSessionOnlyStrictCookieOnAdminPath()
    {
        var verified = await AdminVerifyAsync(SupportPhone);

        verified.Body.TryGetProperty("refreshToken", out _).ShouldBeFalse();
        var cookie = verified.Header("Set-Cookie").ShouldNotBeNull();
        cookie.ShouldStartWith("omvila_admin_rt=");
        cookie.ShouldContain("path=/api/v1/admin/auth", Case.Insensitive);
        cookie.ShouldContain("httponly", Case.Insensitive);
        cookie.ShouldContain("secure", Case.Insensitive);
        cookie.ShouldContain("samesite=strict", Case.Insensitive);
        cookie.ShouldNotContain("expires=", Case.Insensitive);
    }

    [Fact]
    public async Task Logout_RevokesChain_AndRemovedRoleCannotRefresh()
    {
        var (access, refresh) = await AdminSignInAsync(AdminPhone);
        var logout = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/logout", null, access, AdminCookieHeaders(refresh));
        logout.Status.ShouldBe(204);
        logout.Header("Set-Cookie")!.ShouldStartWith("omvila_admin_rt=;");
        (await AdminRefreshAsync(refresh)).Status.ShouldBe(401);

        var (_, second) = await AdminSignInAsync(FinancePhone);
        await _api.ScalarAsync<long>($"WITH u AS (UPDATE identity.users SET platform_role = NULL WHERE phone_e164 = '{FinancePhone}' RETURNING 1) SELECT count(*) FROM u");
        (await AdminRefreshAsync(second)).Status.ShouldBe(401);
    }

    [Fact]
    public async Task BrandMember_GetsNoAdminCode_AndPlatformUserWithoutMembershipNeedsSignup()
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var codesBefore = await OtpCodeCountAsync();
        var challenge = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/request", new { phone = "0532 418 77 05" });
        challenge.Status.ShouldBe(202, "numaranın platform kullanıcısı olup olmadığı açık edilmez");
        (await OtpCodeCountAsync()).ShouldBe(codesBefore, "platform kullanıcısı olmayan numaraya SMS gitmez");
        var verify = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/admin/auth/otp/verify", new { otpId = challenge.Body.GetProperty("otpId").GetGuid(), code = "123456" });
        verify.Status.ShouldBe(422);
        verify.Body.GetProperty("code").GetString().ShouldBe("otp_invalid");

        // Salon kodu admin girişinde geçmez (amaç koda bağlı).
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var manageOtp = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/auth/otp/request", new { phone = AdminPhone, purpose = "Login" });
        var manageCode = await LatestCodeAsync(AdminPhone);
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/verify", new { otpId = manageOtp.Body.GetProperty("otpId").GetGuid(), code = manageCode }))
            .Body.GetProperty("code").GetString().ShouldBe("otp_invalid");

        // Marka üyeliği olmayan platform kullanıcısı salon girişinde kayıtsız numara gibi işlenir (T-128).
        var salon = await _api.SignInAsync(AdminPhone);
        salon.Status.ShouldBe(200);
        salon.Body.GetProperty("result").GetString().ShouldBe("SignupRequired");
    }

    // ───────── KK4: yetki ve denetim ─────────

    [Fact]
    public async Task Criterion4_SupportAndFinanceGet403_AdminGrantsCredits_AndEachWriteIsAudited()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        var finance = (await AdminSignInAsync(FinancePhone)).Access;
        var admin = (await AdminSignInAsync(AdminPhone)).Access;
        var grant = new { credits = 500, reason = "Destek talebi #4821" };
        var etag = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).ETag!;

        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/credits", grant, support, Key())).Status.ShouldBe(403);
        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/credits", grant, finance, Key())).Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/plan", new { planCode = "salon_plus", reason = "Deneme" }, support, etag))
            .Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/status", new { status = "Suspended", reason = "Deneme" }, support, etag))
            .Status.ShouldBe(403);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM notifications.credit_transactions WHERE type = 'Grant' AND reference_type = 'PlatformGrant'")).ShouldBe(0);

        var granted = await _api.SendAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/credits", grant, admin, Key());
        granted.Status.ShouldBe(201, granted.Body.ToString());
        granted.Body.GetProperty("balance").GetInt32().ShouldBe(600, "deneme hediyesi 100 + 500");
        var transaction = granted.Body.GetProperty("transaction");
        transaction.GetProperty("type").GetString().ShouldBe("Grant");
        transaction.GetProperty("credits").GetInt32().ShouldBe(500);
        transaction.GetProperty("note").GetString().ShouldBe("Destek talebi #4821");
        (await _api.ScalarAsync<string>("""
            SELECT action || ':' || actor_type || ':' || (changes->>'credits') || ':' || (changes->>'reason')
            FROM platform.audit_logs WHERE entity_type = 'CreditTransaction'
            """)).ShouldBe("Create:PlatformUser:500:Destek talebi #4821");

        var tooMuch = await _api.SendAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/credits", new { credits = -601, reason = "Düzeltme" }, admin, Key());
        tooMuch.Status.ShouldBe(409);
        tooMuch.Body.GetProperty("code").GetString().ShouldBe("insufficient_credits");
        (await _api.SendAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/credits", new { credits = 0, reason = "Düzeltme" }, admin, Key())).Status.ShouldBe(400);

        var credits = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/credit-transactions", support);
        credits.Status.ShouldBe(200, credits.Body.ToString());
        var rows = credits.Body.GetProperty("items").EnumerateArray().Select(r => $"{r.GetProperty("type").GetString()}:{r.GetProperty("credits").GetInt32()}:{r.GetProperty("balanceAfter").GetInt32()}:{Text(r.GetProperty("note"))}").ToList();
        rows.ShouldBe(["Grant:500:600:Destek talebi #4821", "TrialGift:100:100:-"]);
    }

    [Fact]
    public async Task Criterion4_AdminChangesStatusAndPlan_WithIfMatch_LimitsAndAudit()
    {
        var admin = (await AdminSignInAsync(AdminPhone)).Access;
        await _api.ScalarAsync<long>("""
            WITH p AS (
              INSERT INTO platform.plans (id, code, name, staff_limit, included_branch_count, is_public, is_active) VALUES
                ('0193a8f0-0000-7000-8000-0000000000a1', 'solo', 'Tekil', 1, 1, true, true),
                ('0193a8f0-0000-7000-8000-0000000000a2', 'tiny', 'Deneme sınırı', 0, 1, false, true),
                ('0193a8f0-0000-7000-8000-0000000000a3', 'retired', 'Eski plan', null, null, false, false)
              ON CONFLICT DO NOTHING RETURNING 1)
            SELECT count(*) FROM p
            """);
        var onboarding = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", admin);
        var notActive = await _api.WriteAsync(
            HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/status", new { status = "Suspended", reason = "Kullanım koşulları ihlali" }, admin, onboarding.ETag);
        notActive.Status.ShouldBe(409, "kurulumu bitmemiş marka askıya alınmaz");
        notActive.Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition");

        await ActivateBrandsAsync();
        var before = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", admin);
        var suspended = await _api.WriteAsync(
            HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/status", new { status = "Suspended", reason = "Kullanım koşulları ihlali" }, admin, before.ETag);
        suspended.Status.ShouldBe(200, suspended.Body.ToString());
        suspended.Body.GetProperty("brandStatus").GetString().ShouldBe("Suspended");
        string.Equals(suspended.ETag, before.ETag, StringComparison.Ordinal).ShouldBeFalse();
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/status", new { status = "Active", reason = "Yeniden açıldı" }, admin, before.ETag))
            .Status.ShouldBe(412);
        (await _api.ScalarAsync<string>("SELECT (changes->'status'->>1) || ':' || (changes->>'reason') FROM platform.audit_logs WHERE entity_type = 'Brand' AND action = 'Update'"))
            .ShouldBe("Suspended:Kullanım koşulları ihlali");

        var tiny = await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/plan", new { planCode = "tiny", reason = "Deneme" }, admin, suspended.ETag);
        tiny.Status.ShouldBe(409);
        tiny.Body.GetProperty("code").GetString().ShouldBe("plan_limit_exceeded");
        tiny.Body.GetProperty("meta").GetProperty("staffLimit").GetInt32().ShouldBe(0);
        tiny.Body.GetProperty("meta").GetProperty("staffCount").GetInt32().ShouldBe(1);
        var retired = await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/plan", new { planCode = "retired", reason = "Deneme" }, admin, suspended.ETag);
        retired.Status.ShouldBe(400);
        retired.Body.GetProperty("errors").GetProperty("planCode")[0].GetString().ShouldBe("invalid_format");

        var changed = await _api.WriteAsync(
            HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/plan", new { planCode = "solo", billingCycle = "Yearly", reason = "Tek kişi çalışıyor" }, admin, suspended.ETag);
        changed.Status.ShouldBe(200, changed.Body.ToString());
        changed.Body.GetProperty("subscription").GetProperty("planCode").GetString().ShouldBe("solo");
        changed.Body.GetProperty("subscription").GetProperty("planName").GetString().ShouldBe("Tekil");
        changed.Body.GetProperty("subscription").GetProperty("billingCycle").GetString().ShouldBe("Yearly");
        (await _api.ScalarAsync<string>("""
            SELECT (changes->'planCode'->>0) || '>' || (changes->'planCode'->>1) || ':' || (changes->>'reason')
            FROM platform.audit_logs WHERE entity_type = 'Subscription' AND action = 'Update'
            """)).ShouldBe("salon_plus>solo:Tek kişi çalışıyor");
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_defneBrand}/plan", new { planCode = "salon_plus", reason = "Geri" }, admin, suspended.ETag))
            .Status.ShouldBe(412);
    }

    // ───────── KK5: görüntüleme denetimi, maskeli telefon ─────────

    [Fact]
    public async Task Criterion5_EveryBrandOpeningAndTabIsAudited_PhonesMasked()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        var supportId = await _api.ScalarAsync<Guid>($"SELECT id FROM identity.users WHERE phone_e164 = '{SupportPhone}'");
        await SeedCalendarLinksAsync();

        var detail = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support);
        detail.Status.ShouldBe(200, detail.Body.ToString());
        detail.Body.GetProperty("name").GetString().ShouldBe("Kuaför Defne");
        detail.Body.GetProperty("owner").GetProperty("phoneMasked").GetString().ShouldBe("0532 *** ** 05");
        detail.Body.ToString().ShouldNotContain("4187705");
        detail.Body.GetProperty("bookingUrl").GetString().ShouldBe("https://omvila.com/kuafor-defne");
        detail.Body.GetProperty("subscription").GetProperty("status").GetString().ShouldBe("Trialing");
        detail.Body.GetProperty("subscription").GetProperty("trialDaysLeft").GetInt32().ShouldBe(14);
        detail.Body.GetProperty("subscription").GetProperty("paymentMethod").ValueKind.ShouldBe(JsonValueKind.Null);
        detail.Body.GetProperty("credits").GetProperty("balance").GetInt32().ShouldBe(100);
        detail.Body.GetProperty("credits").GetProperty("estimatedDaysLeft").ValueKind.ShouldBe(JsonValueKind.Null);
        detail.Body.GetProperty("appointmentsThisMonth").GetProperty("onlinePercent").ValueKind.ShouldBe(JsonValueKind.Null);
        detail.Body.GetProperty("smsSender").GetProperty("status").GetString().ShouldBe("None");
        detail.Body.GetProperty("activeStaffCount").GetInt32().ShouldBe(1);
        detail.Body.GetProperty("googleCalendarConnectedStaffCount").GetInt32().ShouldBe(1);
        detail.ETag.ShouldBe(detail.Body.GetProperty("version").GetString());
        await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support);

        // Fatura ve havale bildirimi sekmeleri markanın gerçek satırlarını döner (T-118); satırlar doğrudan yazılır.
        await _api.ScalarAsync<int>($"""
            INSERT INTO platform.subscription_invoices (id, brand_id, subscription_id, invoice_number, period_start, period_end, amount_minor, tax_minor, currency, status, issued_utc, due_on)
            SELECT gen_random_uuid(), brand_id, id, 'OMV-2026-000007', current_period_start, current_period_end, 100000, 20000, 'TRY', 'Issued', now(), current_period_start
            FROM platform.subscriptions WHERE brand_id = '{_defneBrand}';
            INSERT INTO platform.payment_notices (id, brand_id, purpose, channel, transfer_code, notified_utc, status)
            SELECT gen_random_uuid(), brand_id, 'Subscription', 'Panel', transfer_code, now(), 'Pending' FROM platform.subscriptions WHERE brand_id = '{_defneBrand}';
            SELECT 1
            """);
        var invoices = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/invoices", support)).Body.GetProperty("items");
        invoices.GetArrayLength().ShouldBe(1);
        invoices[0].GetProperty("invoiceNumber").GetString().ShouldBe("OMV-2026-000007");
        invoices[0].GetProperty("total").GetProperty("amountMinor").GetInt64().ShouldBe(120000);
        var notices = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/payment-notices", support);
        notices.Status.ShouldBe(200);
        notices.Body.GetProperty("items")[0].GetProperty("status").GetString().ShouldBe("Pending");
        notices.Body.GetProperty("items")[0].GetProperty("transferCode").GetString()!.ShouldStartWith("ABN-");
        notices.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);
        Card((await _api.GetAsync("/api/v1/admin/overview", support)).Body, "pendingApprovals").ShouldBe("total=1,paymentNotices=1,smsSenders=0");
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/credit-transactions", support)).Status.ShouldBe(200);
        (await _api.GetAsync("/api/v1/admin/brands", support)).Status.ShouldBe(200);

        (await _api.ScalarAsync<string>($"""
            SELECT string_agg(changes->>'section', ',' ORDER BY id) FROM platform.audit_logs
            WHERE action = 'View' AND entity_type = 'Brand' AND brand_id = '{_defneBrand}' AND entity_id = '{_defneBrand}'
              AND actor_type = 'PlatformUser' AND actor_id = '{supportId}'
            """)).ShouldBe("Summary,Summary,Invoices,Payments,Credits", "liste görüntülemesi denetime yazılmaz");
        var card = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body.GetProperty("subscription");
        card.GetProperty("transferCode").GetString()!.ShouldStartWith("ABN-KD-");
        card.GetProperty("pendingNoticeId").GetString().ShouldBe(notices.Body.GetProperty("items")[0].GetProperty("id").GetString());

        (await _api.GetAsync("/api/v1/admin/brands/0193a8f0-0000-7000-8000-00000000dead", support)).Status.ShouldBe(404);
        (await _api.GetAsync("/api/v1/admin/brands/0193a8f0-0000-7000-8000-00000000dead/invoices", support)).Status.ShouldBe(404);
    }

    // ───────── Dilim 12: kurulum, zaman çizelgesi, son giriş (KK1, KK3, KK9; T-185) ─────────

    [Fact]
    public async Task D12Criterion1_NewBrandShowsOnboardingSteps_AndCompletedBrandHidesThem()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var fresh = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body.GetProperty("onboarding");
        fresh.GetProperty("canTakeBookings").GetBoolean().ShouldBeFalse();
        Checklist(fresh).ShouldBe("1/5:BusinessCreated");

        await SetUpBookableBrandAsync();
        var bookable = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body.GetProperty("onboarding");
        bookable.GetProperty("canTakeBookings").GetBoolean().ShouldBeTrue();
        Checklist(bookable).ShouldBe("3/5:BusinessCreated,WorkingHours,Services");

        // Başka markanın adımları karışmaz.
        Checklist((await _api.GetAsync($"/api/v1/admin/brands/{_kaanBrand}", support)).Body.GetProperty("onboarding")).ShouldBe("1/5:BusinessCreated");

        // Platformun okuması marka durumunu değiştirmez; adımlar doğrudan yazılır ki salonun kendi değerlendirmesi araya girmesin.
        await _api.ScalarAsync<int>($"""
            INSERT INTO tenancy.brand_onboarding (brand_id, solo_confirmed_utc, booking_link_shared_utc) VALUES ('{_defneBrand}', now(), now())
            ON CONFLICT (brand_id) DO UPDATE SET solo_confirmed_utc = now(), booking_link_shared_utc = now() RETURNING 1
            """);
        var done = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support);
        done.Body.GetProperty("onboarding").ValueKind.ShouldBe(JsonValueKind.Null);
        done.Body.GetProperty("brandStatus").GetString().ShouldBe("Onboarding");
    }

    [Fact]
    public async Task D12Criterion3_TimelineSeparatesFirstAppointmentFromFirstOnline_AndSkipsMissingSteps()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        var empty = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body;
        var timeline = empty.GetProperty("timeline");
        timeline.GetProperty("signedUpUtc").GetString().ShouldBe(empty.GetProperty("createdUtc").GetString());
        foreach (var step in new[] { "firstServiceUtc", "firstAppointmentUtc", "firstOnlineAppointmentUtc", "firstSubscriptionPaymentUtc" })
        {
            timeline.GetProperty(step).ValueKind.ShouldBe(JsonValueKind.Null, step);
        }

        var serviceAt = _factory.Clock.GetCurrentInstant();
        var (service, staff, branch) = await SetUpBookableBrandAsync();
        _factory.Clock.Advance(Duration.FromHours(1));
        var firstAt = _factory.Clock.GetCurrentInstant();
        await BookAsync(service, staff, branch, "2026-11-27T09:00:00Z");
        _factory.Clock.Advance(Duration.FromHours(1));
        var onlineAt = _factory.Clock.GetCurrentInstant();
        var online = await BookAsync(service, staff, branch, "2026-11-27T11:00:00Z");
        await _api.ScalarAsync<int>($"UPDATE scheduling.appointments SET channel = 'Online' WHERE id = '{online}' RETURNING 1");
        await _api.ScalarAsync<int>($"""
            INSERT INTO platform.subscription_invoices (id, brand_id, subscription_id, invoice_number, period_start, period_end, amount_minor, tax_minor, currency, status, issued_utc, due_on, paid_utc, paid_via)
            SELECT gen_random_uuid(), brand_id, id, x.no, current_period_start + x.shift, current_period_end + x.shift, 100000, 20000, 'TRY', 'Paid', now(), current_period_start, x.paid::timestamptz, 'BankTransfer'
            FROM platform.subscriptions, (VALUES ('OMV-2026-000008', 0, '2026-12-01T10:00:00Z'), ('OMV-2026-000009', 40, '2027-01-01T10:00:00Z')) AS x(no, shift, paid)
            WHERE brand_id = '{_defneBrand}';
            SELECT 1
            """);

        timeline = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body.GetProperty("timeline");
        At(timeline, "firstServiceUtc").ShouldBe(serviceAt);
        At(timeline, "firstAppointmentUtc").ShouldBe(firstAt);
        At(timeline, "firstOnlineAppointmentUtc").ShouldBe(onlineAt);
        At(timeline, "firstSubscriptionPaymentUtc").ShouldBe(Instant.FromUtc(2026, 12, 1, 10, 0));

        // Başka markanın çizelgesi boş kalır.
        (await _api.GetAsync($"/api/v1/admin/brands/{_kaanBrand}", support)).Body.GetProperty("timeline")
            .GetProperty("firstAppointmentUtc").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    [Fact]
    public async Task D12LastSignIn_IsTheLatestLoginOfTheBrandsOwnUsers()
    {
        _factory.Clock.Advance(Duration.FromHours(3));
        (await _api.SignInAsync(DefnePhone)).Status.ShouldBe(200);
        var signedIn = await _api.ScalarAsync<DateTime>($"SELECT last_login_utc FROM identity.users WHERE phone_e164 = '{DefnePhone}'");
        _factory.Clock.Advance(Duration.FromHours(1));
        (await _api.SignInAsync(KaanPhone)).Status.ShouldBe(200);
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var body = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body;
        At(body.GetProperty("lastSignIn"), "signedInUtc").ShouldBe(Instant.FromDateTimeUtc(DateTime.SpecifyKind(signedIn, DateTimeKind.Utc)));
        body.GetProperty("lastSignIn").GetProperty("fullName").GetString().ShouldBe(body.GetProperty("owner").GetProperty("fullName").GetString());

        await _api.ScalarAsync<int>($"UPDATE identity.users SET last_login_utc = NULL WHERE phone_e164 = '{DefnePhone}' RETURNING 1");
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body.GetProperty("lastSignIn").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    // ───────── Dilim 12: Etkinlik sekmesi (KK2, KK9; T-185) ─────────

    [Fact]
    public async Task D12Criterion2_SessionsShowOneRowPerSignIn_WithActivityClosureAndDevices()
    {
        var branch = (await _api.GetAsync("/api/v1/manage/session", _defneToken)).Body.GetProperty("branches")[0].GetProperty("id").GetString()!;

        // Sahip web'den girer, oturumu yeniler (yeni satır üretmez) ve çıkar.
        var owner = await _api.SignInAsync(DefnePhone);
        var ownerIn = _factory.Clock.GetCurrentInstant();
        _factory.Clock.Advance(Duration.FromHours(2));
        var ownerActive = _factory.Clock.GetCurrentInstant();
        var refreshed = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/auth/refresh", new { }, headers: AdminCookieHeaders(AdminCookie(owner)));
        refreshed.Status.ShouldBe(200, refreshed.Body.ToString());
        _factory.Clock.Advance(Duration.FromHours(1));
        var ownerOut = _factory.Clock.GetCurrentInstant();
        (await _api.SendAsync(
            HttpMethod.Post, "/api/v1/manage/auth/logout", new { }, refreshed.Body.GetProperty("accessToken").GetString()!, AdminCookieHeaders(AdminCookie(refreshed))))
            .Status.ShouldBe(204);

        // Personel uygulamadan girer; oturumu açık kalır.
        var staff = await _api.AddMemberAndSignInAsync(_defneToken, "+905324187707", "Staff", branch);
        var staffIn = _factory.Clock.GetCurrentInstant();
        await _api.ScalarAsync<int>("""
            UPDATE identity.refresh_tokens SET client_type = 'Mobile', expires_utc = created_utc + interval '30 days'
            WHERE user_id = (SELECT id FROM identity.users WHERE phone_e164 = '+905324187707') RETURNING 1
            """);
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/devices", new { platform = "Android", pushToken = "fcm-token-staff-0123456789-abcdefgh", appVersion = "1.0.0" }, staff))
            .Status.ShouldBeInRange(200, 204);
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var page = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", support);
        page.Status.ShouldBe(200, page.Body.ToString());
        var rows = page.Body.GetProperty("items").EnumerateArray().ToList();
        rows.Count.ShouldBe(3, "personel, sahip ve kayıt oturumu; Berber Kaan'ın oturumu yok");
        rows[0].GetProperty("fullName").GetString().ShouldBe("Deniz Kara");
        rows[0].GetProperty("role").GetString().ShouldBe("Staff");
        rows[0].GetProperty("client").GetString().ShouldBe("BusinessApp");
        At(rows[0], "signedInUtc").ShouldBe(staffIn);
        rows[0].GetProperty("closedUtc").ValueKind.ShouldBe(JsonValueKind.Null);
        rows[1].GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
        rows[1].GetProperty("role").GetString().ShouldBe("Owner");
        rows[1].GetProperty("client").GetString().ShouldBe("Web");
        At(rows[1], "signedInUtc").ShouldBe(ownerIn);
        At(rows[1], "lastActiveUtc").ShouldBe(ownerActive);
        At(rows[1], "closedUtc").ShouldBe(ownerOut);
        var device = page.Body.GetProperty("devices").EnumerateArray().ShouldHaveSingleItem();
        device.GetProperty("fullName").GetString().ShouldBe("Deniz Kara");
        device.GetProperty("platform").GetString().ShouldBe("Android");
        device.GetProperty("appVersion").GetString().ShouldBe("1.0.0");
        At(device, "lastSeenUtc").ShouldBe(staffIn);
        page.Body.ToString().ShouldNotContain("4187707");
        page.Body.ToString().ShouldNotContain("fcm-token");
    }

    [Fact]
    public async Task D12Criterion9_SessionsPageByCursor_AndStayInsideTheBrand()
    {
        (await _api.SignInAsync(DefnePhone)).Status.ShouldBe(200);
        (await _api.SignInAsync(DefnePhone)).Status.ShouldBe(200);
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        var all = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", support)).Body.GetProperty("items");
        all.GetArrayLength().ShouldBe(3, "kayıt oturumu ve iki giriş");

        var first = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions?limit=2", support);
        first.Body.GetProperty("items").GetArrayLength().ShouldBe(2);
        var second = await _api.GetAsync(
            $"/api/v1/admin/brands/{_defneBrand}/sessions?limit=2&cursor={Uri.EscapeDataString(first.Body.GetProperty("nextCursor").GetString()!)}", support);
        second.Body.GetProperty("items").EnumerateArray().ShouldHaveSingleItem().GetProperty("id").GetString().ShouldBe(all[2].GetProperty("id").GetString());
        second.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);

        var other = (await _api.GetAsync($"/api/v1/admin/brands/{_kaanBrand}/sessions", support)).Body;
        other.GetProperty("items").GetArrayLength().ShouldBe(1);
        other.GetProperty("devices").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task D12Criterion2_ExpiredSessionIsClosed_AndOldSessionsLeaveTheList()
    {
        var signedIn = _factory.Clock.GetCurrentInstant();
        (await _api.SignInAsync(DefnePhone)).Status.ShouldBe(200);
        var expires = Instant.FromDateTimeUtc(DateTime.SpecifyKind(
            await _api.ScalarAsync<DateTime>("SELECT max(expires_utc) FROM identity.refresh_tokens WHERE audience = 'manage'"), DateTimeKind.Utc));
        _factory.Clock.Advance(Duration.FromDays(10));
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var latest = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", support)).Body.GetProperty("items")[0];
        At(latest, "signedInUtc").ShouldBeGreaterThan(signedIn);
        At(latest, "closedUtc").ShouldBe(expires, "çıkış yapılmadan süresi dolan oturum açık sayılmaz");

        _factory.Clock.Advance(Duration.FromDays(21));
        support = (await AdminSignInAsync(SupportPhone)).Access;
        var old = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", support);
        old.Status.ShouldBe(200);
        old.Body.GetProperty("items").GetArrayLength().ShouldBe(0);
        old.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    [Fact]
    public async Task D12Criterion9_SessionsRequireBrandsView_AreAudited_AndRejectBadInput()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions?limit=0", support)).Status.ShouldBe(400);
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions?cursor=bozuk", support)).Status.ShouldBe(400);
        (await _api.GetAsync("/api/v1/admin/brands/0193a8f0-0000-7000-8000-00000000dead/sessions", support)).Status.ShouldBe(404);
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", _defneToken)).Status.ShouldBe(401, "salon jetonu admin yüzeyinde geçmez");
        const string Views = "SELECT count(*) FROM platform.audit_logs WHERE action = 'View' AND entity_type = 'Brand' AND changes->>'section' = 'Sessions'";
        (await _api.ScalarAsync<long>(Views)).ShouldBe(0, "hatalı istek denetime yazılmaz");

        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/sessions", support)).Status.ShouldBe(200);
        (await _api.ScalarAsync<long>($"{Views} AND brand_id = '{_defneBrand}' AND actor_type = 'PlatformUser'")).ShouldBe(1);
    }

    // ───────── Dilim 12: Kullanım sekmesi (KK4, KK5, KK6, KK9; T-185) ─────────

    [Fact]
    public async Task D12Criterion4_UsageWeeksStartOnMonday_SkipDraftAndCancelled_AndFillEmptyWeeksWithZero()
    {
        var (service, staff, branch) = await SetUpBookableBrandAsync();
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T07:00:00Z"), "2026-11-22T21:00:00Z", "channel = 'Online'");
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T08:00:00Z"), "2026-11-22T20:59:00Z", "channel = 'Panel'");
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T09:00:00Z"), "2026-10-04T21:00:00Z", "channel = 'Panel'");
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T10:00:00Z"), "2026-10-04T20:59:00Z", "channel = 'Panel'");
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T11:00:00Z"), "2026-11-24T09:00:00Z", "status = 'Cancelled', cancelled_by = 'Salon', cancellation_reason = 'CustomerRequested', cancelled_utc = '2026-11-24T08:00:00Z'");
        await MoveAsync(await BookAsync(service, staff, branch, "2026-11-27T12:00:00Z"), "2026-11-24T10:00:00Z", "status = 'Draft'");
        await BookAsync(service, staff, branch, "2026-11-27T13:00:00Z");
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var usage = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", support);
        usage.Status.ShouldBe(200, usage.Body.ToString());
        Weeks(usage.Body).ShouldBe(
        [
            "2026-10-05:1:0", "2026-10-12:0:0", "2026-10-19:0:0", "2026-10-26:0:0", "2026-11-02:0:0", "2026-11-09:0:0", "2026-11-16:1:0", "2026-11-23:2:1",
        ]);

        var other = (await _api.GetAsync($"/api/v1/admin/brands/{_kaanBrand}/usage", support)).Body;
        Weeks(other).ShouldAllBe(w => w.EndsWith(":0:0", StringComparison.Ordinal));
    }

    [Fact]
    public async Task D12Criterion5_MarkedDepositIsInUse_UnsoldPackagesAreNot()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        await SeedPaymentAsync(_defneBrand, isDeposit: true, "Transfer", "2026-11-20T09:00:00Z");
        await SeedPaymentAsync(_defneBrand, isDeposit: true, "Transfer", "2026-10-20T09:00:00Z");
        await SeedPaymentAsync(_kaanBrand, isDeposit: false, "Cash", "2026-11-20T09:00:00Z");

        var usage = await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", support);
        usage.Status.ShouldBe(200, usage.Body.ToString());
        Features(usage.Body).ShouldBe(
        [
            "Deposit:True:False:1", "CashRegister:False:True:0", "Packages:False:True:0", "LoyaltyCard:False:False:0",
            "GiftVouchers:False:True:0", "ProductSales:False:True:0", "BusinessApp:False:True:0",
        ]);
    }

    [Fact]
    public async Task D12Criterion5_EveryFeatureCountsItsOwnRecords_AndShowsItsSetup()
    {
        (await _api.WriteAsync(
            HttpMethod.Put,
            "/api/v1/manage/brand/bank-account",
            new { accountHolderName = "Defne Kaya", bankName = "Ziraat Bankası", iban = "TR29 0006 4000 0011 2345 6789 01", transferCodePrefix = "OMV", transferWindowMinutes = 120 },
            _defneToken,
            "W/\"0\"")).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/devices", new { platform = "iOS", pushToken = "fcm-token-owner-0123456789-abcdefgh", appVersion = "1.0.0" }, _defneToken))
            .Status.ShouldBeInRange(200, 204);
        await SeedPaymentAsync(_defneBrand, isDeposit: false, "Cash", "2026-11-20T09:00:00Z");
        await SeedPaymentAsync(_defneBrand, isDeposit: false, "Card", "2026-11-21T09:00:00Z");
        await SeedPaymentAsync(_defneBrand, isDeposit: false, "GiftVoucher", "2026-11-21T09:00:00Z");
        await SeedSalesFeaturesAsync();
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        Features((await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", support)).Body).ShouldBe(
        [
            "Deposit:False:True:0", "CashRegister:True:True:2", "Packages:True:True:1", "LoyaltyCard:True:True:1",
            "GiftVouchers:True:True:1", "ProductSales:True:True:1", "BusinessApp:True:True:1",
        ]);
    }

    [Fact]
    public async Task D12Criterion6_UndeliveredMessagesGroupByReasonAndChannel_WithoutPhoneOrText()
    {
        await SeedMessageAsync(_defneBrand, "Sent", null, "2026-11-20T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Skipped", "insufficient_credits", "2026-11-20T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Skipped", "insufficient_credits", "2026-11-21T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Failed", "mutlucell_failed", "2026-11-22T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Skipped", "preference_off", "2026-11-20T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Cancelled", null, "2026-11-20T09:00:00Z");
        await SeedMessageAsync(_defneBrand, "Failed", "mutlucell_failed", "2026-10-20T09:00:00Z");
        await SeedMessageAsync(_kaanBrand, "Failed", "provider_error", "2026-11-20T09:00:00Z");
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var body = (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", support)).Body;
        var undelivered = body.GetProperty("undeliveredMessages");
        undelivered.GetProperty("attemptedCount").GetInt32().ShouldBe(4);
        undelivered.GetProperty("undeliveredCount").GetInt32().ShouldBe(3);
        var reasons = undelivered.GetProperty("reasons").EnumerateArray().ToList();
        reasons.Select(r => $"{r.GetProperty("reason").GetString()}:{r.GetProperty("channel").GetString()}:{r.GetProperty("count").GetInt32()}")
            .ShouldBe(["InsufficientCredits:Sms:2", "Undelivered:Sms:1"]);
        At(reasons[0], "lastOccurredUtc").ShouldBe(Instant.FromUtc(2026, 11, 21, 9, 0));
        body.ToString().ShouldNotContain("5321112233");
        body.ToString().ShouldNotContain("Gizli metin");
    }

    [Fact]
    public async Task D12Criterion9_UsageIsAudited_AndRejectsUnknownBrandAndSalonToken()
    {
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        (await _api.GetAsync("/api/v1/admin/brands/0193a8f0-0000-7000-8000-00000000dead/usage", support)).Status.ShouldBe(404);
        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", _defneToken)).Status.ShouldBe(401, "salon jetonu admin yüzeyinde geçmez");
        const string Views = "SELECT count(*) FROM platform.audit_logs WHERE action = 'View' AND entity_type = 'Brand' AND changes->>'section' = 'Usage'";
        (await _api.ScalarAsync<long>(Views)).ShouldBe(0);

        (await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}/usage", support)).Status.ShouldBe(200);
        (await _api.ScalarAsync<long>($"{Views} AND brand_id = '{_defneBrand}' AND actor_type = 'PlatformUser'")).ShouldBe(1);
    }

    // ───────── Dilim 12: dikkat işaretleri ve süzgeci (KK7, KK8; T-185) ─────────

    [Fact]
    public async Task D12Criterion7_DetailAndListReturnSameSigns_AndSuspendedBrandHasNone()
    {
        // 25 Kasım'da: kayıt 25 Ekim, son oturum 15 Kasım; hizmet ve çalışma saati var.
        var (service, staff, branch) = await SetUpBookableBrandAsync();
        await SeedAppointmentsAsync(await BookAsync(service, staff, branch, "2026-11-27T09:00:00Z"), 20, "2026-11-10T09:00:00Z");
        for (var i = 0; i < 5; i++)
        {
            await SeedMessageAsync(_defneBrand, "Failed", "mutlucell_failed", "2026-11-22T09:00:00Z");
            await SeedMessageAsync(_defneBrand, "Sent", null, "2026-11-22T09:00:00Z");
            await SeedMessageAsync(_defneBrand, "Skipped", "insufficient_credits", "2026-11-22T09:00:00Z");
            await SeedMessageAsync(_defneBrand, "Failed", "mutlucell_failed", "2026-11-10T09:00:00Z");
        }

        await SetSubscriptionAsync(_defneBrand, "trial_ends_on = '2026-11-27'");
        await AgeBrandAsync(_defneBrand, "2026-10-25T09:00:00Z", "2026-11-15T09:00:00Z");
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        string[] expected =
        [
            """{"reason":"TrialEnding","days":2,"hasAppointments":true}""",
            """{"reason":"Inactive","days":10}""",
            """{"reason":"AppointmentDrop","recentAppointmentCount":0,"weeklyAppointmentAverage":5}""",
            """{"reason":"MessagesFailing","failedMessageCount":5,"attemptedMessageCount":10}""",
        ];
        Signs((await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body).ShouldBe(expected);
        var items = (await _api.GetAsync("/api/v1/admin/brands", support)).Body.GetProperty("items");
        Signs(items[1]).ShouldBe(expected);
        Signs(items[0]).ShouldBeEmpty("yeni kaydolan markanın işareti yoktur; başka markanın kaydı karışmaz");

        await _api.ScalarAsync<int>($"UPDATE tenancy.brands SET status = 'Suspended' WHERE id = '{_defneBrand}' RETURNING 1");
        Signs((await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body).ShouldBeEmpty();
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=NeedsAttention", support)).Body).ShouldBeEmpty();
    }

    [Fact]
    public async Task D12Criterion7_BrandWithoutSetupIsStalled_AndUnusedTrialSaysSo()
    {
        await SetSubscriptionAsync(_kaanBrand, "trial_ends_on = '2026-11-25'");
        await AgeBrandAsync(_kaanBrand, "2026-10-01T09:00:00Z", "2026-10-20T09:00:00Z");
        await AgeBrandAsync(_defneBrand, "2026-11-22T21:00:00Z", "2026-11-25T08:00:00Z");
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        Signs((await _api.GetAsync($"/api/v1/admin/brands/{_kaanBrand}", support)).Body).ShouldBe(
        [
            """{"reason":"TrialEnding","days":0,"hasAppointments":false}""",
            """{"reason":"StalledOnboarding","days":55,"missingSteps":["WorkingHours","Services"]}""",
            """{"reason":"Inactive"}""",
        ]);

        // İstanbul'da 23 Kasım 00:00: iki takvim günü. Bir saniye öncesi 22 Kasım'dır, üç gün eder.
        Signs((await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body).ShouldBeEmpty();
        await AgeBrandAsync(_defneBrand, "2026-11-22T20:59:59Z", "2026-11-25T08:00:00Z");
        Signs((await _api.GetAsync($"/api/v1/admin/brands/{_defneBrand}", support)).Body)
            .ShouldBe(["""{"reason":"StalledOnboarding","days":3,"missingSteps":["WorkingHours","Services"]}"""]);
    }

    [Fact]
    public async Task D12Criterion8_NeedsAttentionFilter_WorksWithSearchAndCursor()
    {
        var salonToken = await _api.SignupAsync("+905324187707", "Salon Moda");
        salonToken.ShouldNotBeNullOrEmpty();
        var support = (await AdminSignInAsync(SupportPhone)).Access;
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=NeedsAttention", support)).Body).ShouldBeEmpty();

        await SetSubscriptionAsync(_defneBrand, "status = 'PastDue', past_due_since = '2026-11-19'");
        await _api.ScalarAsync<int>("UPDATE platform.subscriptions SET trial_ends_on = '2026-11-27' WHERE brand_id = (SELECT id FROM tenancy.brands WHERE name = 'Salon Moda') RETURNING 1");

        var first = await _api.GetAsync("/api/v1/admin/brands?filter=NeedsAttention&limit=1", support);
        Names(first.Body).ShouldBe(["Kuaför Defne"]);
        Signs(first.Body.GetProperty("items")[0]).ShouldBe(["""{"reason":"PastDue","days":6}"""]);
        first.Body.GetProperty("counts").GetProperty("trialing").GetInt32().ShouldBe(2, "sayılar süzgeçten bağımsızdır");
        var cursor = Uri.EscapeDataString(first.Body.GetProperty("nextCursor").GetString()!);
        var second = await _api.GetAsync($"/api/v1/admin/brands?filter=NeedsAttention&limit=1&cursor={cursor}", support);
        Names(second.Body).ShouldBe(["Salon Moda"]);
        second.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);

        Names((await _api.GetAsync("/api/v1/admin/brands?filter=NeedsAttention&q=salon", support)).Body).ShouldBe(["Salon Moda"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=NeedsAttention&q=berber", support)).Body).ShouldBeEmpty("işareti olmayan marka aramada da çıkmaz");
    }

    // ───────── Markalar (filtreler) ve Genel bakış ─────────

    [Fact]
    public async Task ListBrands_FiltersSearchesAndPages()
    {
        await ActivateBrandsAsync();
        await SetSubscriptionAsync(_kaanBrand, "status = 'PastDue', past_due_since = '2026-11-19'");
        (await _api.WriteAsync(
            HttpMethod.Put,
            "/api/v1/manage/brand/bank-account",
            new { accountHolderName = "Defne Kaya", bankName = "Ziraat Bankası", iban = "TR29 0006 4000 0011 2345 6789 01", transferCodePrefix = "OMV", transferWindowMinutes = 120 },
            _defneToken,
            "W/\"0\"")).Status.ShouldBe(200);
        var finance = (await AdminSignInAsync(FinancePhone)).Access;

        var all = await _api.GetAsync("/api/v1/admin/brands", finance);
        all.Status.ShouldBe(200, all.Body.ToString());
        all.Body.GetProperty("counts").GetProperty("active").GetInt32().ShouldBe(2);
        all.Body.GetProperty("counts").GetProperty("trialing").GetInt32().ShouldBe(1);
        Names(all.Body).ShouldBe(["Berber Kaan", "Kuaför Defne"]);
        var kaan = all.Body.GetProperty("items")[0];
        kaan.GetProperty("subscriptionStatus").GetString().ShouldBe("PastDue");
        kaan.GetProperty("pastDueDays").GetInt32().ShouldBe(6);
        kaan.GetProperty("trialDaysLeft").ValueKind.ShouldBe(JsonValueKind.Null);
        kaan.GetProperty("planName").GetString().ShouldBe("Salon Plus");
        kaan.GetProperty("creditBalance").GetInt32().ShouldBe(100);
        kaan.GetProperty("depositEnabled").GetBoolean().ShouldBeFalse();
        all.Body.GetProperty("items")[1].GetProperty("depositEnabled").GetBoolean().ShouldBeTrue();

        Names((await _api.GetAsync("/api/v1/admin/brands?filter=Trialing", finance)).Body).ShouldBe(["Kuaför Defne"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=PastDue", finance)).Body).ShouldBe(["Berber Kaan"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=ReadOnly", finance)).Body).ShouldBeEmpty();
        Names((await _api.GetAsync("/api/v1/admin/brands?filter=DepositEnabled", finance)).Body).ShouldBe(["Kuaför Defne"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?q=kuaf", finance)).Body).ShouldBe(["Kuaför Defne"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?q=berber-kaan", finance)).Body).ShouldBe(["Berber Kaan"]);
        Names((await _api.GetAsync("/api/v1/admin/brands?q=7706", finance)).Body).ShouldBe(["Berber Kaan"], "sahibin telefonunun son 4 hanesi");
        (await _api.GetAsync("/api/v1/admin/brands?filter=Archived", finance)).Status.ShouldBe(400);
        (await _api.GetAsync("/api/v1/admin/brands?q=k", finance)).Status.ShouldBe(400);

        var first = await _api.GetAsync("/api/v1/admin/brands?limit=1", finance);
        Names(first.Body).ShouldBe(["Berber Kaan"]);
        var cursor = first.Body.GetProperty("nextCursor").GetString()!;
        var second = await _api.GetAsync($"/api/v1/admin/brands?limit=1&cursor={Uri.EscapeDataString(cursor)}", finance);
        Names(second.Body).ShouldBe(["Kuaför Defne"]);
        second.Body.GetProperty("nextCursor").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    [Fact]
    public async Task Overview_CountsCardsFunnelAndAttentionBrands_AndSessionBadgeFollowsRole()
    {
        await ActivateBrandsAsync();
        await SetSubscriptionAsync(_defneBrand, "trial_ends_on = '2026-11-27'");
        await SetSubscriptionAsync(_kaanBrand, "status = 'PastDue', past_due_since = '2026-11-19'");
        var defneSession = (await _api.GetAsync("/api/v1/manage/session", _defneToken)).Body;
        var merkez = defneSession.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{merkez}/working-hours", _defneToken);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{merkez}/working-hours", Week(), _defneToken, hours.ETag)).Status.ShouldBe(200);
        var category = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/service-categories", new { name = "Saç" }, _defneToken, Key())).Body.GetProperty("id").GetString()!;
        (await _api.SendAsync(
            HttpMethod.Post,
            "/api/v1/manage/services",
            new
            {
                categoryId = category,
                name = "Saç kesimi",
                durationMinutes = 45,
                price = new { amountMinor = 45000, currency = "TRY" },
                priceDisplay = "Fixed",
                deposit = new { mode = "Inherit" },
                isOnlineBookable = true,
                staffIds = new[] { defneSession.GetProperty("membership").GetProperty("staffId").GetString() },
            },
            _defneToken,
            Key())).Status.ShouldBe(201);
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/brand/sms-sender", new { name = "KUAFORDEFNE" }, _defneToken, Key())).Status.ShouldBe(201);
        var support = (await AdminSignInAsync(SupportPhone)).Access;

        var overview = await _api.GetAsync("/api/v1/admin/overview", support);
        overview.Status.ShouldBe(200, overview.Body.ToString());
        var body = overview.Body;
        Card(body, "activeBrands").ShouldBe("count=2,newThisMonth=2");
        Card(body, "pendingApprovals").ShouldBe("total=1,paymentNotices=0,smsSenders=1");
        Card(body, "trialing").ShouldBe("count=1,endingThisWeek=1");
        Card(body, "pastDue").ShouldBe("count=1,readOnlySoon=1");
        Card(body, "funnel").ShouldBe("windowDays=30,signedUp=2,addedServices=1,setWorkingHours=1,firstOnlineAppointment=0");
        body.GetProperty("attentionBrands").EnumerateArray()
            .Select(a => $"{a.GetProperty("brandName").GetString()}:{a.GetProperty("reason").GetString()}:{Text(a.GetProperty("pastDueDays"))}:{Text(a.GetProperty("trialDaysLeft"))}")
            .ShouldBe(["Berber Kaan:PastDue:6:-", "Kuaför Defne:TrialEnding:-:2"]);

        (await _api.GetAsync("/api/v1/admin/session", support)).Body.GetProperty("pendingApprovalCount").GetInt32().ShouldBe(1);
        var finance = (await AdminSignInAsync(FinancePhone)).Access;
        (await _api.GetAsync("/api/v1/admin/session", finance)).Body.GetProperty("pendingApprovalCount").GetInt32().ShouldBe(0, "Finans SMS başlığı onaylamaz");
    }

    /// <summary>Kuaför Defne'ye çalışma saati ve hizmet girer (kurulumun 2. ve 3. adımı).</summary>
    private async Task<(string Service, string Staff, string Branch)> SetUpBookableBrandAsync()
    {
        var session = (await _api.GetAsync("/api/v1/manage/session", _defneToken)).Body;
        var branch = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var staff = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{branch}/working-hours", _defneToken);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{branch}/working-hours", Week(), _defneToken, hours.ETag)).Status.ShouldBe(200);
        var category = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/service-categories", new { name = "Saç" }, _defneToken, Key())).Body.GetProperty("id").GetString()!;
        var service = await _api.SendAsync(
            HttpMethod.Post,
            "/api/v1/manage/services",
            new
            {
                categoryId = category,
                name = "Saç kesimi",
                durationMinutes = 45,
                price = new { amountMinor = 45000, currency = "TRY" },
                priceDisplay = "Fixed",
                deposit = new { mode = "Inherit" },
                isOnlineBookable = true,
                staffIds = new[] { staff },
            },
            _defneToken,
            Key());
        service.Status.ShouldBe(201, service.Body.ToString());
        return (service.Body.GetProperty("id").GetString()!, staff, branch);
    }

    private async Task<string> BookAsync(string serviceId, string staffId, string branchId, string startUtc)
    {
        var created = await _api.SendAsync(
            HttpMethod.Post,
            "/api/v1/manage/appointments",
            new
            {
                branchId,
                newCustomer = new { fullName = "Selin Öztürk", phone = $"0532 111 22 {_requests:D2}" },
                channel = "Panel",
                startUtc,
                items = new[] { new { serviceId, staffId } },
                notifyCustomer = false,
            },
            _defneToken,
            Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("appointment").GetProperty("id").GetString()!;
    }

    private static List<string> Weeks(JsonElement usage) =>
        [.. usage.GetProperty("weeks").EnumerateArray()
            .Select(w => $"{w.GetProperty("weekStart").GetString()}:{w.GetProperty("appointmentCount").GetInt32()}:{w.GetProperty("onlineCount").GetInt32()}")];

    // Özellik:kullanıyor:kurulu:sayı.
    private static List<string> Features(JsonElement usage) =>
        [.. usage.GetProperty("features").EnumerateArray().Select(f =>
            $"{f.GetProperty("feature").GetString()}:{f.GetProperty("inUse").GetBoolean()}:{f.GetProperty("configured").GetBoolean()}:{f.GetProperty("count").GetInt32()}")];

    private Task<int> MoveAsync(string appointmentId, string startUtc, string assignment) => _api.ScalarAsync<int>($"""
        UPDATE scheduling.appointments SET start_utc = '{startUtc}', end_utc = '{startUtc}'::timestamptz + interval '45 minutes', {assignment}
        WHERE id = '{appointmentId}' RETURNING 1
        """);

    // Var olan randevunun verilen ana taşınmış kopyaları (çakışma denetimine girmesin diye kalemsiz).
    private Task<int> SeedAppointmentsAsync(string appointmentId, int count, string startUtc) => _api.ScalarAsync<int>($"""
        INSERT INTO scheduling.appointments
        SELECT (jsonb_populate_record(a, jsonb_build_object('id', gen_random_uuid(), 'start_utc', '{startUtc}'::timestamptz, 'end_utc', '{startUtc}'::timestamptz + interval '45 minutes'))).*
        FROM scheduling.appointments a, generate_series(1, {count}) WHERE a.id = '{appointmentId}';
        SELECT 1
        """);

    // Markanın kayıt ve son oturum anını geçmişe alır.
    private Task<int> AgeBrandAsync(string brandId, string signedUpUtc, string lastActiveUtc) => _api.ScalarAsync<int>($"""
        UPDATE identity.refresh_tokens SET created_utc = '{lastActiveUtc}'
        WHERE membership_id IN (SELECT id FROM identity.user_memberships WHERE brand_id = '{brandId}');
        UPDATE tenancy.brands SET created_utc = '{signedUpUtc}' WHERE id = '{brandId}' RETURNING 1
        """);

    private static List<string> Signs(JsonElement brand) =>
        [.. brand.GetProperty("attention").EnumerateArray().Select(a => a.GetRawText())];

    private Task<int> SeedPaymentAsync(string brandId, bool isDeposit, string method, string paidUtc) => _api.ScalarAsync<int>($"""
        INSERT INTO sales.payments (id, brand_id, branch_id, method, amount_minor, currency_code, is_deposit, status, refunded_amount_minor, paid_utc)
        VALUES (gen_random_uuid(), '{brandId}', gen_random_uuid(), '{method}', 10000, 'TRY', {isDeposit}, 'Recorded', 0, '{paidUtc}')
        RETURNING 1
        """);

    private Task<int> SeedMessageAsync(string brandId, string status, string? reason, string scheduledUtc) => _api.ScalarAsync<int>($$"""
        INSERT INTO notifications.notification_outbox
          (id, brand_id, event_code, category, recipient_type, recipient_phone, channel_plan, payload, rendered_body, scheduled_utc, status, attempt_count, credits_consumed, failure_reason, created_utc)
        VALUES (gen_random_uuid(), '{{brandId}}', 'appointment.confirmed', 'Transactional', 'Phone', '+905321112233', '{Sms}', '{}', 'Gizli metin', '{{scheduledUtc}}', '{{status}}', 1, 0,
          {{(reason is null ? "NULL" : $"'{reason}'")}}, '{{scheduledUtc}}')
        RETURNING 1
        """);

    // Satılan ve devirle açılan paket, açık sadakat kuralı ve damga (biri düzeltme), satılan ve iptal edilen çek, ürün satışı.
    private Task<int> SeedSalesFeaturesAsync() => _api.ScalarAsync<int>($"""
        WITH p AS (INSERT INTO sales.packages (id, brand_id, name, price_minor, currency_code, validity_days, is_available_all_branches, is_active, created_utc)
          VALUES ('0193a8f0-0000-7000-8000-0000000d1201', '{_defneBrand}', 'Bakım paketi', 100000, 'TRY', 90, true, true, '2026-11-01T09:00:00Z') RETURNING id)
        SELECT count(*)::int FROM p;
        INSERT INTO sales.customer_packages (id, brand_id, branch_id, brand_customer_id, package_id, package_name_snapshot, price_paid_minor, currency_code, is_available_all_branches, is_transferable, purchased_utc, expires_on, status)
          VALUES ('0193a8f0-0000-7000-8000-0000000d1202', '{_defneBrand}', gen_random_uuid(), gen_random_uuid(), '0193a8f0-0000-7000-8000-0000000d1201', 'Bakım paketi', 100000, 'TRY', true, true, '2026-11-20T09:00:00Z', '2027-02-18', 'Active');
        INSERT INTO sales.customer_packages (id, brand_id, branch_id, brand_customer_id, package_id, package_name_snapshot, price_paid_minor, currency_code, is_available_all_branches, is_transferable, purchased_utc, expires_on, status, transferred_from_customer_package_id, transferred_session_count)
          VALUES (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), gen_random_uuid(), '0193a8f0-0000-7000-8000-0000000d1201', 'Bakım paketi', 100000, 'TRY', true, true, '2026-11-20T09:00:00Z', '2027-02-18', 'Active', '0193a8f0-0000-7000-8000-0000000d1202', 1);
        INSERT INTO sales.loyalty_programs (id, brand_id, is_enabled, stamp_target, reward_service_id, eligible_scope, created_utc, eligible_service_ids)
          VALUES (gen_random_uuid(), '{_defneBrand}', true, 5, gen_random_uuid(), 'AllServices', '2026-11-01T09:00:00Z', ARRAY[]::uuid[]);
        INSERT INTO sales.loyalty_stamp_entries (id, brand_id, brand_customer_id, kind, delta, occurred_utc)
          VALUES (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), 'Earned', 1, '2026-11-20T09:00:00Z'), (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), 'Adjusted', 2, '2026-11-20T09:00:00Z');
        INSERT INTO sales.gift_vouchers (id, brand_id, branch_id, code, amount_minor, currency_code, sold_utc, expires_on, status, cancelled_utc)
          VALUES (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), 'ABCD2345', 50000, 'TRY', '2026-11-20T09:00:00Z', '2027-11-20', 'Active', NULL),
                 (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), 'ABCD2346', 50000, 'TRY', '2026-11-20T09:00:00Z', '2027-11-20', 'Cancelled', '2026-11-20T10:00:00Z');
        INSERT INTO sales.product_sales (id, brand_id, branch_id, sold_utc, total_minor, currency_code, status)
          VALUES (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), '2026-11-20T09:00:00Z', 20000, 'TRY', 'Recorded');
        """);

    private static string Checklist(JsonElement onboarding)
    {
        var checklist = onboarding.GetProperty("checklist");
        var done = checklist.GetProperty("steps").EnumerateArray().Where(s => s.GetProperty("done").GetBoolean()).Select(s => s.GetProperty("key").GetString());
        return $"{checklist.GetProperty("completedCount").GetInt32()}/{checklist.GetProperty("totalCount").GetInt32()}:{string.Join(',', done)}";
    }

    private static Instant At(JsonElement parent, string name) =>
        NodaTime.Text.InstantPattern.ExtendedIso.Parse(parent.GetProperty(name).GetString()!).Value;

    private async Task<int> CreatePlatformUserAsync(string phone, string name, string role, TextWriter? output = null)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>(StringComparer.Ordinal)
            {
                ["platform-phone"] = phone,
                ["platform-name"] = name,
                ["platform-role"] = role,
            })
            .Build();
        return await PlatformUserCommand.RunAsync(_factory.Services, configuration, output ?? TextWriter.Null, Ct);
    }

    private async Task<(string Access, string Refresh)> AdminSignInAsync(string phone)
    {
        var verified = await AdminVerifyAsync(phone);
        return (verified.Body.GetProperty("accessToken").GetString()!, AdminCookie(verified));
    }

    private async Task<ManageApi.Response> AdminVerifyAsync(string phone)
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/request", new { phone });
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var verified = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/admin/auth/otp/verify", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code = await LatestCodeAsync(phone) });
        verified.Status.ShouldBe(200, verified.Body.ToString());
        verified.Body.GetProperty("expiresInSeconds").GetInt32().ShouldBe(36000);
        return verified;
    }

    private Task<ManageApi.Response> AdminRefreshAsync(string cookie) =>
        _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/refresh", null, headers: AdminCookieHeaders(cookie));

    // Set-Cookie'nin ad=değer kısmı (tarayıcının geri gönderdiği Cookie başlığı).
    private static string AdminCookie(ManageApi.Response response) => response.Header("Set-Cookie").ShouldNotBeNull().Split(';')[0];

    private static Dictionary<string, string> AdminCookieHeaders(string cookie) =>
        new(StringComparer.Ordinal) { ["Cookie"] = cookie, ["X-Requested-With"] = "XMLHttpRequest" };

    // Google Takvim bağlantısı (Integrations, IPlatformCalendarLinks): bir etkin, bir kesilmiş bağlantı.
    private Task<int> SeedCalendarLinksAsync() => _api.ScalarAsync<int>($"""
        INSERT INTO integrations.calendar_links (id, brand_id, staff_id, user_id, provider, external_calendar_id, status, connected_utc, connect_nonce)
        VALUES (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), gen_random_uuid(), 'Google', 'primary', 'Active', now(), gen_random_uuid()),
               (gen_random_uuid(), '{_defneBrand}', gen_random_uuid(), gen_random_uuid(), 'Google', 'primary', 'Revoked', now(), gen_random_uuid())
        RETURNING 1
        """);

    private Task<string> LatestCodeAsync(string phone) => _api.ScalarAsync<string>($"""
        SELECT payload->>'kod' FROM notifications.notification_outbox
        WHERE event_code = 'otp.code' AND recipient_phone = '{phone}' ORDER BY created_utc DESC, id DESC LIMIT 1
        """);

    private Task<long> OtpCodeCountAsync() => _api.ScalarAsync<long>("SELECT count(*) FROM notifications.notification_outbox WHERE event_code = 'otp.code'");

    private Task<long> ActivateBrandsAsync() =>
        _api.ScalarAsync<long>("WITH b AS (UPDATE tenancy.brands SET status = 'Active' RETURNING 1) SELECT count(*) FROM b");

    private Task<long> SetSubscriptionAsync(string brandId, string assignments) =>
        _api.ScalarAsync<long>($"WITH s AS (UPDATE platform.subscriptions SET {assignments} WHERE brand_id = '{brandId}' RETURNING 1) SELECT count(*) FROM s");

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };

    private static object Week() => new
    {
        days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
    };

    private static List<string> Names(JsonElement page) =>
        [.. page.GetProperty("items").EnumerateArray().Select(i => i.GetProperty("name").GetString()!)];

    private static List<string> Strings(JsonElement array) => [.. array.EnumerateArray().Select(e => e.GetString()!)];

    private static string Card(JsonElement body, string name) =>
        string.Join(',', body.GetProperty(name).EnumerateObject().Select(p => $"{p.Name}={p.Value.GetInt32()}"));

    private static string Text(JsonElement value) => value.ValueKind switch
    {
        JsonValueKind.Null => "-",
        JsonValueKind.Number => value.GetInt32().ToString(System.Globalization.CultureInfo.InvariantCulture),
        _ => value.GetString() ?? "-",
    };
}
