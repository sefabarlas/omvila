using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Host.PlatformUsers;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: R1 (magaza-yayini.md § 8; T-179), sözleşme manageGetBrandClosureTerms, manageGetBrandClosureRequest, manageRequestBrandClosure, adminListApprovalQueue
// (BrandClosure), adminCompleteBrandClosure, adminRejectBrandClosure; durum-makinesi.md § 10 BrandClosureRequest.Status; bildirimler.md
// owner.brand_closure_requested / owner.brand_closure_rejected / owner.subscription_cancelled. Sahip kodla talep gönderir; markada tek
// Pending; satırlar yalnız platform.brands.manage izninde; "Kapatmayı onayla" aboneliği hemen Cancelled yapar; "Reddet" neden ister.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class BrandClosureTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ClosurePath = "/api/v1/manage/brand/closure-request";
    private const string TermsPath = "/api/v1/manage/brand/closure-terms";
    private const string OtpPath = "/api/v1/manage/me/account/deletion/otp";
    private const string AdminPhone = "+905550009921";
    private const string SupportPhone = "+905550009922";
    private const string OwnerPhone = "+905324187725";
    private const string MertPhone = "+905382741925";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _brand = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal)
        {
            ["Auth:AccessTokenMinutes"] = "600",
            // Süre ayardan gelir (sureler-ve-ayarlar.md CancelledArchiveDays); varsayılandan farklı değer sabit yazılmadığını sınar.
            ["Platform:CancelledArchiveDays"] = "45",
        });
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        _brand = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body.GetProperty("brand").GetProperty("id").GetString()!;
        await _api.ScalarAsync<int>($"UPDATE tenancy.brands SET email = 'salon@example.com' WHERE id = '{_brand}' RETURNING 1");
        (await CreatePlatformUserAsync(AdminPhone, "Deniz Yılmaz", "PlatformAdmin")).ShouldBe(0);
        (await CreatePlatformUserAsync(SupportPhone, "Ayşe Demir", "PlatformSupport")).ShouldBe(0);
        Emails().Clear();
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task OwnerRequests_WithCode_SinglePending_AdminCompletes_SubscriptionCancelled_OwnerEmailed()
    {
        (await _api.GetAsync(ClosurePath, _owner)).Status.ShouldBe(404);
        var terms = await _api.GetAsync(TermsPath, _owner);
        terms.Status.ShouldBe(200, terms.Body.ToString());
        terms.Body.GetProperty("archiveAfterDays").GetInt32().ShouldBe(45, "talep yokken de ayardan");

        var created = await RequestAsync(_owner);
        created.Status.ShouldBe(201, created.Body.ToString());
        created.Body.GetProperty("status").GetString().ShouldBe("Pending");
        created.Body.GetProperty("notifyEmail").GetString().ShouldBe("salon@example.com");
        created.Body.GetProperty("archiveAfterDays").GetInt32().ShouldBe(45);
        var requestId = created.Body.GetProperty("id").GetString()!;
        (await _api.GetAsync(ClosurePath, _owner)).Body.GetProperty("id").GetString().ShouldBe(requestId);
        (await RequestAsync(_owner)).Status.ShouldBe(409, "markada tek bekleyen talep");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.audit_logs WHERE action = 'Create' AND entity_type = 'BrandClosureRequest'")).ShouldBe(1);
        (await SubscriptionStatusAsync()).ShouldBe("Trialing", "talep sonuçlanana kadar işletme değişmez");

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var requested = Emails().Sent.Single(e => string.Equals(e.EventCode, "owner.brand_closure_requested", StringComparison.Ordinal));
        requested.To.ShouldBe("salon@example.com");
        requested.Subject.ShouldBe("İşletmenizi kapatma talebiniz alındı");
        requested.TextBody.ShouldContain("45 gün salt okunur");

        await SupportSeesNoClosureAsync(requestId);
        var (admin, version) = await AdminQueueRowAsync(requestId);

        var path = $"/api/v1/admin/brand-closure-requests/{requestId}/complete";
        (await _api.WriteAsync(HttpMethod.Post, path, new { }, admin, "W/\"1\"")).Status.ShouldBe(412);
        var completed = await _api.WriteAsync(HttpMethod.Post, path, new { }, admin, version);
        completed.Status.ShouldBe(200, completed.Body.ToString());
        completed.Body.GetProperty("status").GetString().ShouldBe("Completed");
        completed.Body.GetProperty("subscriptionStatus").GetString().ShouldBe("Cancelled");
        completed.Body.GetProperty("archiveAfterDays").GetInt32().ShouldBe(45);
        completed.Body.GetProperty("resolvedByName").GetString().ShouldBe("Deniz Yılmaz");
        (await SubscriptionStatusAsync()).ShouldBe("Cancelled");
        (await _api.GetAsync(ClosurePath, _owner)).Status.ShouldBe(404);
        (await _api.WriteAsync(HttpMethod.Post, path, new { }, admin, completed.ETag!)).Status.ShouldBe(409);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.audit_logs WHERE action = 'Update' AND entity_type = 'BrandClosureRequest'")).ShouldBe(1);

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var cancelled = Emails().Sent.Single(e => string.Equals(e.EventCode, "owner.subscription_cancelled", StringComparison.Ordinal));
        cancelled.TextBody.ShouldContain("kapatma talebiniz üzerine");
        cancelled.TextBody.ShouldNotContain("ödeme gelmediği");
    }

    [Fact]
    public async Task AdminRejects_WithReason_SubscriptionUnchanged_OwnerEmailed_OwnerCanRequestAgain()
    {
        var created = await RequestAsync(_owner);
        var requestId = created.Body.GetProperty("id").GetString()!;
        var (admin, _) = await AdminSignInAsync(AdminPhone);
        var version = (await _api.GetAsync("/api/v1/admin/approval-queue", admin)).Body
            .GetProperty("items").EnumerateArray().Single().GetProperty("brandClosure").GetProperty("version").GetString()!;
        var path = $"/api/v1/admin/brand-closure-requests/{requestId}/reject";

        (await _api.WriteAsync(HttpMethod.Post, path, new { message = "" }, admin, version)).Status.ShouldBe(400);
        var rejected = await _api.WriteAsync(HttpMethod.Post, path, new { message = "İşletme sahibi telefonla vazgeçtiğini bildirdi." }, admin, version);

        rejected.Status.ShouldBe(200, rejected.Body.ToString());
        rejected.Body.GetProperty("status").GetString().ShouldBe("Rejected");
        rejected.Body.GetProperty("message").GetString().ShouldBe("İşletme sahibi telefonla vazgeçtiğini bildirdi.");
        (await SubscriptionStatusAsync()).ShouldBe("Trialing");
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var email = Emails().Sent.Single(e => string.Equals(e.EventCode, "owner.brand_closure_rejected", StringComparison.Ordinal));
        email.Subject.ShouldBe("İşletmenizi kapatma talebiniz sonuçlanmadı");
        email.TextBody.ShouldContain("OMVILA ekibinin notu: İşletme sahibi telefonla vazgeçtiğini bildirdi.");
        (await RequestAsync(_owner)).Status.ShouldBe(201, "sahip yeniden talep gönderebilir");
    }

    [Fact]
    public async Task WrongCode_Returns422_NothingWritten_StaffForbidden()
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, OtpPath, null, _owner);
        var wrong = await _api.SendAsync(HttpMethod.Post, ClosurePath, new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code = "000000" }, _owner);
        wrong.Status.ShouldBe(422, wrong.Body.ToString());
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.brand_closure_requests")).ShouldBe(0);

        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        var staff = await _api.AddMemberAndSignInAsync(_owner, MertPhone, "Staff", session.GetProperty("branches")[0].GetProperty("id").GetString()!);
        (await _api.GetAsync(ClosurePath, staff)).Status.ShouldBe(403);
        (await _api.GetAsync(TermsPath, staff)).Status.ShouldBe(403);
        (await _api.SendAsync(HttpMethod.Post, ClosurePath, new { otpId = Guid.Empty, code = "123456" }, staff)).Status.ShouldBe(403);
    }

    private async Task SupportSeesNoClosureAsync(string requestId)
    {
        var (support, _) = await AdminSignInAsync(SupportPhone);
        var supportQueue = (await _api.GetAsync("/api/v1/admin/approval-queue", support)).Body;
        supportQueue.GetProperty("brandClosureCount").GetInt32().ShouldBe(0);
        supportQueue.GetProperty("items").EnumerateArray().ShouldNotContain(i => i.GetProperty("type").GetString() == "BrandClosure");
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brand-closure-requests/{requestId}/complete", new { }, support, "W/\"1\""))
            .Status.ShouldBe(403);
    }

    private async Task<(string Admin, string Version)> AdminQueueRowAsync(string requestId)
    {
        var (admin, _) = await AdminSignInAsync(AdminPhone);
        var queue = (await _api.GetAsync("/api/v1/admin/approval-queue?type=BrandClosure", admin)).Body;
        queue.GetProperty("brandClosureCount").GetInt32().ShouldBe(1);
        var row = queue.GetProperty("items").EnumerateArray().Single();
        row.GetProperty("type").GetString().ShouldBe("BrandClosure");
        row.GetProperty("id").GetString().ShouldBe(requestId);
        row.GetProperty("brandName").GetString().ShouldBe("Kuaför Defne");
        row.GetProperty("paymentNotice").ValueKind.ShouldBe(System.Text.Json.JsonValueKind.Null);
        var summary = row.GetProperty("brandClosure");
        summary.GetProperty("ownerName").GetString().ShouldBe("Defne Kaya");
        summary.GetProperty("subscriptionStatus").GetString().ShouldBe("Trialing");
        summary.GetProperty("archiveAfterDays").GetInt32().ShouldBe(45, "CancelledArchiveDays ayarından (POnayKapatmaOnayla)");
        return (admin, summary.GetProperty("version").GetString()!);
    }

    private async Task<ManageApi.Response> RequestAsync(string token)
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, OtpPath, null, token);
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var code = await _api.ScalarAsync<string>(
            "SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1");
        return await _api.SendAsync(HttpMethod.Post, ClosurePath, new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code }, token);
    }

    private Task<string> SubscriptionStatusAsync() =>
        _api.ScalarAsync<string>($"SELECT status FROM platform.subscriptions WHERE brand_id = '{_brand}'");

    private FakeEmailSender Emails() => _factory.Services.GetRequiredService<FakeEmailSender>();

    private async Task<int> CreatePlatformUserAsync(string phone, string name, string role)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>(StringComparer.Ordinal)
            {
                ["platform-phone"] = phone,
                ["platform-name"] = name,
                ["platform-role"] = role,
            })
            .Build();
        return await PlatformUserCommand.RunAsync(_factory.Services, configuration, TextWriter.Null, Ct);
    }

    private async Task<(string Access, string Refresh)> AdminSignInAsync(string phone)
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/request", new { phone });
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var code = await _api.ScalarAsync<string>($"""
            SELECT payload->>'kod' FROM notifications.notification_outbox
            WHERE event_code = 'otp.code' AND recipient_phone = '{phone}' ORDER BY created_utc DESC, id DESC LIMIT 1
            """);
        var verified = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/verify", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code });
        verified.Status.ShouldBe(200, verified.Body.ToString());
        return (verified.Body.GetProperty("accessToken").GetString()!, verified.Header("Set-Cookie")!.Split(';')[0]);
    }
}
