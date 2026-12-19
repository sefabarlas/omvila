using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: KARAR-GUNLUGU K3 ek (19.12.2026: salonun marka düzeyinde WhatsApp anahtarı, yalnız SMS açıkken); sözleşme
// NotificationSettings.whatsAppEnabled, NotificationSettingsUpdate.whatsAppEnabled, MessageChannels (markaya bağlı yanıtlar).
// Saat: 2026-11-25 09:00Z (Çarşamba 12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class BrandWhatsAppSwitchTests(PostgresFixture db) : IAsyncLifetime
{
    private const string MervePhone = "+905551112288";
    private const string OwnerPhone = "+905324187788";
    private const string SettingsPath = "/api/v1/manage/brand/notification-settings";
    private static readonly int[] OneDay = [1440];
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _fon = null!;
    private int _requests;

    public async ValueTask InitializeAsync() => await ManageApi.ResetAsync(db);

    public async ValueTask DisposeAsync()
    {
        if (_factory is not null)
        {
            await _factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task SwitchOff_SendsEveryCustomerMessageBySms_AndClientsSeeSmsOnly()
    {
        _factory = Factory(sms: "Fake");
        await SetUpAsync();
        var settings = await _api.GetAsync(SettingsPath, _owner);
        settings.Body.GetProperty("whatsAppEnabled").GetBoolean().ShouldBeTrue("varsayılan açık");

        var off = await _api.WriteAsync(HttpMethod.Put, SettingsPath, new { reminderOffsetsMinutes = OneDay, reviewInviteEnabled = true, whatsAppEnabled = false }, _owner, settings.ETag);
        off.Status.ShouldBe(200, off.Body.ToString());
        off.Body.GetProperty("whatsAppEnabled").GetBoolean().ShouldBeFalse();

        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        session.GetProperty("messageChannels").GetProperty("whatsAppEnabled").GetBoolean().ShouldBeFalse("panel metinleri SMS'i anlatır");
        var slug = session.GetProperty("brand").GetProperty("slug").GetString();
        var brand = (await _api.SendAsync(HttpMethod.Get, $"/api/v1/public/brands/{slug}", null)).Body;
        brand.GetProperty("messageChannels").GetProperty("whatsAppEnabled").GetBoolean().ShouldBeFalse("rezervasyon metinleri SMS'i anlatır");

        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/public/otp/request", new { phone = MervePhone, branchId = _merkez });
        otp.Body.GetProperty("challenge").GetProperty("channel").GetString().ShouldBe("Sms");
        (await _api.ScalarAsync<string>(
            $"SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'otp.code' AND recipient_phone = '{MervePhone}'"))
            .ShouldBe("Sms", "salonun rezervasyon kodu da WhatsApp'sız");

        var merve = await SignInAsync(MervePhone);
        (await BookAsync(merve, "2026-11-27T11:30:00Z")).Status.ShouldBe(201);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'"))
            .ShouldBe("Push,Sms");

        // Uygulama girişi markasızdır: OMVILA kodu platform kanalıyla gider.
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1"))
            .ShouldBe("WhatsApp,Sms");
    }

    [Fact]
    public async Task SwitchOn_KeepsWhatsAppFirst()
    {
        _factory = Factory(sms: "Fake");
        await SetUpAsync();
        var merve = await SignInAsync(MervePhone);

        (await BookAsync(merve, "2026-11-27T11:30:00Z")).Status.ShouldBe(201);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'"))
            .ShouldBe("Push,WhatsApp,Sms");
    }

    [Fact]
    public async Task SwitchOff_IsRejected_WhileSmsIsOff()
    {
        _factory = Factory(sms: string.Empty);
        await SetUpAsync();
        var settings = await _api.GetAsync(SettingsPath, _owner);

        var rejected = await _api.WriteAsync(HttpMethod.Put, SettingsPath, new { reminderOffsetsMinutes = OneDay, reviewInviteEnabled = true, whatsAppEnabled = false }, _owner, settings.ETag);

        rejected.Status.ShouldBe(400, rejected.Body.ToString());
        rejected.Body.GetProperty("errors").GetProperty("whatsAppEnabled")[0].GetString().ShouldBe("unavailable");
        (await _api.GetAsync(SettingsPath, _owner)).Body.GetProperty("whatsAppEnabled").GetBoolean().ShouldBeTrue();
    }

    private OmvilaApiFactory Factory(string sms) => new(db, new Dictionary<string, string?>(StringComparer.Ordinal)
    {
        ["Auth:AccessTokenMinutes"] = "600",
        ["WhatsApp:Provider"] = "Fake",
        ["Sms:Provider"] = sms,
    });

    private async Task SetUpAsync()
    {
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var week = new
        {
            days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_merkez}/working-hours", _owner);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_merkez}/working-hours", week, _owner, hours.ETag)).Status.ShouldBe(200);
        var member = await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _owner);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_defne}/branches/{_merkez}/working-hours", week, _owner, member.ETag)).Status.ShouldBe(200);
        var category = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/service-categories", new { name = "Saç" }, _owner, Key())).Body.GetProperty("id").GetString()!;
        var service = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Fön",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { _defne },
        }, _owner, Key());
        service.Status.ShouldBe(201, service.Body.ToString());
        _fon = service.Body.GetProperty("id").GetString()!;
    }

    private async Task<string> SignInAsync(string phone)
    {
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/me/auth/otp/request", new { phone });
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var code = await _api.ScalarAsync<string>(
            "SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1");
        var verified = await _api.SendAsync(HttpMethod.Post, "/api/v1/me/auth/otp/verify", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code });
        verified.Status.ShouldBe(200, verified.Body.ToString());
        return verified.Body.GetProperty("accessToken").GetString()!;
    }

    private Task<ManageApi.Response> BookAsync(string token, string startUtc)
    {
        var headers = new Dictionary<string, string>(Key(), StringComparer.Ordinal) { ["X-Client"] = "customer-app" };
        return _api.SendAsync(HttpMethod.Post, $"/api/v1/public/branches/{_merkez}/appointments", new
        {
            items = new[] { new { serviceId = _fon, staffId = _defne } },
            sameStaffForAll = true,
            startUtc,
            fullName = "Merve Yıldız",
            privacyNoticeAcknowledged = true,
            privacyNoticeVersion = "2026-11-01",
            marketingConsent = false,
        }, token, headers);
    }

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
