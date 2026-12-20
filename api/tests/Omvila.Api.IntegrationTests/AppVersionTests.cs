using Microsoft.Extensions.Configuration;
using NodaTime;
using Omvila.Host.PlatformUsers;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-183 zorunlu güncelleme. Sözleşme publicGetAppVersionPolicy (girişsiz; satır yokken Platform:AppVersions varsayılanı),
// adminListAppVersionPolicies (dört satır, "Önerilenin altında" son DeviceWindowDays günde görülen cihaz), adminUpdateAppVersionPolicy
// (yalnız Yönetici; If-Match, ilk kayıtta W/"0"; recommended < minimum out_of_range; en düşük yükselirken mağaza onayı; denetim),
// adminGetAppVersionImpact; api-kurallari.md § Mobil sürüm denetimi (eski sürüme 426 app_update_required, web ve kural ucu muaf).
// Saat: TestClock.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class AppVersionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string AdminPhone = "+905550009921";
    private const string SupportPhone = "+905550009922";
    private const string FinancePhone = "+905550009923";
    private const string Policies = "/api/v1/admin/app-version-policies";
    private const string BusinessIos = Policies + "/Business/iOS";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _defne = null!;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600" });
        _api = new ManageApi(_factory, db);
        _defne = await _api.SignupAsync("+905324187731", "Kuaför Defne");
        (await CreatePlatformUserAsync(AdminPhone, "Deniz Yılmaz", "PlatformAdmin")).ShouldBe(0);
        (await CreatePlatformUserAsync(SupportPhone, "Ayşe Demir", "PlatformSupport")).ShouldBe(0);
        (await CreatePlatformUserAsync(FinancePhone, "Can Aydın", "PlatformFinance")).ShouldBe(0);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task PublicPolicy_WithoutLogin_ReturnsDefaultsAndStoreUrl_AndRejectsUnknownPathValues()
    {
        var policy = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Business/iOS", null);

        policy.Status.ShouldBe(200, policy.Body.ToString());
        policy.Body.GetProperty("app").GetString().ShouldBe("Business");
        policy.Body.GetProperty("platform").GetString().ShouldBe("iOS");
        policy.Body.GetProperty("minimumVersion").GetString().ShouldBe("0.0.0");
        policy.Body.GetProperty("recommendedVersion").GetString().ShouldBe("0.0.0");
        policy.Body.GetProperty("storeUrl").GetString()!.ShouldStartWith("https://apps.apple.com/");
        policy.Header("Cache-Control").ShouldBe("public, max-age=60");
        var android = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Customer/Android", null);
        android.Body.GetProperty("storeUrl").GetString().ShouldBe("https://play.google.com/store/apps/details?id=com.omvila.app");

        var badApp = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Web/iOS", null);
        badApp.Status.ShouldBe(400);
        badApp.Body.GetProperty("errors").GetProperty("app")[0].GetString().ShouldBe("invalid_format");
        var badPlatform = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Business/ios", null);
        badPlatform.Body.GetProperty("errors").GetProperty("platform")[0].GetString().ShouldBe("invalid_format");
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/1/iOS", null)).Status.ShouldBe(400);
    }

    [Fact]
    public async Task List_FourRowsFromDefaults_EveryPlatformRoleSees_OnlyAdminSaves()
    {
        var (support, _) = await AdminSignInAsync(SupportPhone);
        var (finance, _) = await AdminSignInAsync(FinancePhone);

        var list = await _api.GetAsync(Policies, support);

        list.Status.ShouldBe(200, list.Body.ToString());
        list.Body.GetProperty("deviceWindowDays").GetInt32().ShouldBe(30);
        var rows = list.Body.GetProperty("items").EnumerateArray()
            .Select(i => $"{i.GetProperty("app").GetString()}/{i.GetProperty("platform").GetString()}:{i.GetProperty("minimumVersion").GetString()}:{i.GetProperty("version").GetString()}")
            .ToList();
        rows.ShouldBe(["Customer/iOS:0.0.0:W/\"0\"", "Customer/Android:0.0.0:W/\"0\"", "Business/iOS:0.0.0:W/\"0\"", "Business/Android:0.0.0:W/\"0\""]);
        list.Body.GetProperty("items")[0].TryGetProperty("updatedAtUtc", out _).ShouldBeFalse();
        (await _api.GetAsync(Policies, finance)).Status.ShouldBe(200);

        var body = new { minimumVersion = "1.1.0", recommendedVersion = "1.1.0", storeAvailabilityConfirmed = true };
        (await _api.WriteAsync(HttpMethod.Put, BusinessIos, body, support, "W/\"0\"")).Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Put, BusinessIos, body, finance, "W/\"0\"")).Status.ShouldBe(403);
        (await _api.GetAsync(Policies, _defne)).Status.ShouldBe(401);
    }

    [Fact]
    public async Task AdminRaisesBusinessIosMinimum_CountsDevices_Audits_OldAppGets426_OthersPass()
    {
        await RegisterDeviceAsync("iOS", "1.0.0", "a");
        await RegisterDeviceAsync("iOS", "1.0.2+41", "b");
        await RegisterDeviceAsync("iOS", "1.1.0", "c");
        await RegisterDeviceAsync("iOS", "0.1.0-dev", "d");
        await RegisterDeviceAsync("Android", "1.0.0", "e");
        await RegisterDeviceAsync("iOS", "1.0.1", "f");
        var (admin, _) = await AdminSignInAsync(AdminPhone);

        // Pencere 30 gün: 31 gün önce görülen cihazlar sayılmaz; yalnız bugün görülen 1.0.1 kalır. Biçimsiz sürüm (0.1.0-dev) hiç sayılmaz.
        await _api.ScalarAsync<int>("""
            UPDATE notifications.devices SET last_seen_utc = last_seen_utc - interval '31 days' WHERE push_token <> 'fcm-token-t182-0123456789-f' RETURNING 1
            """);
        var impact = await _api.GetAsync(BusinessIos + "/impact?minimumVersion=1.1.0", admin);
        impact.Status.ShouldBe(200, impact.Body.ToString());
        impact.Body.GetProperty("devicesBelow").GetInt32().ShouldBe(1);
        impact.Body.GetProperty("deviceWindowDays").GetInt32().ShouldBe(30);
        (await _api.GetAsync(BusinessIos + "/impact?minimumVersion=1.1", admin)).Status.ShouldBe(400);
        await _api.ScalarAsync<int>("""
            UPDATE notifications.devices SET last_seen_utc = last_seen_utc + interval '31 days' WHERE push_token <> 'fcm-token-t182-0123456789-f' RETURNING 1
            """);
        (await _api.GetAsync(BusinessIos + "/impact?minimumVersion=1.1.0", admin)).Body.GetProperty("devicesBelow").GetInt32().ShouldBe(3);

        var noConfirm = await _api.WriteAsync(HttpMethod.Put, BusinessIos, new { minimumVersion = "1.1.0", recommendedVersion = "1.1.0", storeAvailabilityConfirmed = false }, admin, "W/\"0\"");
        noConfirm.Status.ShouldBe(400, noConfirm.Body.ToString());
        noConfirm.Body.GetProperty("errors").GetProperty("storeAvailabilityConfirmed")[0].GetString().ShouldBe("required");
        var inverted = await _api.WriteAsync(HttpMethod.Put, BusinessIos, new { minimumVersion = "1.1.0", recommendedVersion = "1.0.9", storeAvailabilityConfirmed = true }, admin, "W/\"0\"");
        inverted.Body.GetProperty("errors").GetProperty("recommendedVersion")[0].GetString().ShouldBe("out_of_range");
        var body = new { minimumVersion = "1.1.0", recommendedVersion = "1.2.0", storeAvailabilityConfirmed = true };
        (await _api.WriteAsync(HttpMethod.Put, BusinessIos, body, admin, "W/\"7\"")).Status.ShouldBe(412);

        var saved = await _api.WriteAsync(HttpMethod.Put, BusinessIos, body, admin, "W/\"0\"");

        saved.Status.ShouldBe(200, saved.Body.ToString());
        saved.Body.GetProperty("minimumVersion").GetString().ShouldBe("1.1.0");
        saved.Body.GetProperty("recommendedVersion").GetString().ShouldBe("1.2.0");
        saved.Body.GetProperty("devicesBelowRecommended").GetInt32().ShouldBe(4);
        saved.Body.GetProperty("updatedByName").GetString().ShouldBe("Deniz Yılmaz");
        saved.Body.GetProperty("updatedAtUtc").GetDateTimeOffset().ShouldBe(_factory.Clock.GetCurrentInstant().ToDateTimeOffset());
        saved.ETag.ShouldBe(saved.Body.GetProperty("version").GetString());
        (await _api.ScalarAsync<string>("""
            SELECT changes->>'minimumVersion' FROM platform.audit_logs WHERE entity_type = 'AppVersionPolicy' AND action = 'Update'
            """)).ShouldBe("""["0.0.0", "1.1.0"]""");
        (await _api.WriteAsync(HttpMethod.Put, BusinessIos, body, admin, "W/\"0\"")).Status.ShouldBe(412);

        await GateAsync(admin, saved.ETag!);
    }

    [Fact]
    public async Task CustomerAppMinimum_BlocksOldAppOnPublicAndMe_ButNotPolicyEndpoint()
    {
        var (admin, _) = await AdminSignInAsync(AdminPhone);
        var saved = await _api.WriteAsync(
            HttpMethod.Put, Policies + "/Customer/Android", new { minimumVersion = "1.1.0", recommendedVersion = "1.1.0", storeAvailabilityConfirmed = true }, admin, "W/\"0\"");
        saved.Status.ShouldBe(200, saved.Body.ToString());

        var publicOld = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/brands/kuafor-defne", null, null, App("1.0.0", "Android"));
        publicOld.Status.ShouldBe(426, publicOld.Body.ToString());
        publicOld.Body.GetProperty("meta").GetProperty("storeUrl").GetString().ShouldBe("https://play.google.com/store/apps/details?id=com.omvila.app");
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/me/auth/otp/request", new { phone = "+905324187732" }, null, App("1.0.0", "Android")))
            .Status.ShouldBe(426);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/public/brands/kuafor-defne", null, null, App("1.0.0", "iOS"))).Status.ShouldNotBe(426);
        var policy = await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Customer/Android", null, null, App("1.0.0", "Android"));
        policy.Status.ShouldBe(200);
        policy.Body.GetProperty("minimumVersion").GetString().ShouldBe("1.1.0");
        // İşletme uygulaması müşteri kuralından etkilenmez.
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.0.0", "Android"))).Status.ShouldBe(200);
    }

    // Eski İşletme iOS: 426 + mağaza adresi; yeni sürüm, Android, web (başlıksız) ve müşteri uygulaması geçer; kural ucu muaf.
    private async Task GateAsync(string admin, string savedETag)
    {
        var blocked = await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.0.9", "iOS"));
        blocked.Status.ShouldBe(426, blocked.Body.ToString());
        blocked.Body.GetProperty("code").GetString().ShouldBe("app_update_required");
        blocked.Body.GetProperty("meta").GetProperty("minimumVersion").GetString().ShouldBe("1.1.0");
        blocked.Body.GetProperty("meta").GetProperty("storeUrl").GetString()!.ShouldStartWith("https://apps.apple.com/");
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.0.9+3", "iOS"))).Status.ShouldBe(426);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.1.0", "iOS"))).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.0.9", "Android"))).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne)).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("gecersiz", "iOS"))).Status.ShouldBe(200);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Customer/iOS", null, null, App("1.0.9", "iOS"))).Status.ShouldNotBe(426);
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/public/app-version-policies/Business/iOS", null, null, App("1.0.9", "iOS"))).Status.ShouldBe(200);

        // Düşürmek onay istemez; kayıttan sonra denetim yeni değeri hemen görür.
        var lowered = await _api.WriteAsync(HttpMethod.Put, BusinessIos, new { minimumVersion = "1.0.0", recommendedVersion = "1.2.0", storeAvailabilityConfirmed = false }, admin, savedETag);
        lowered.Status.ShouldBe(200, lowered.Body.ToString());
        (await _api.SendAsync(HttpMethod.Get, "/api/v1/manage/session", null, _defne, App("1.0.9", "iOS"))).Status.ShouldBe(200);
    }

    private static Dictionary<string, string> App(string version, string platform) =>
        new(StringComparer.Ordinal) { ["X-App-Version"] = version, ["X-App-Platform"] = platform };

    private async Task RegisterDeviceAsync(string platform, string appVersion, string token)
    {
        var device = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/manage/devices", new { platform, pushToken = $"fcm-token-t182-0123456789-{token}", appVersion }, _defne);
        device.Status.ShouldBe(200, device.Body.ToString());
    }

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
