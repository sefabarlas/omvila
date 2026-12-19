using System.Text.Json;
using NodaTime;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: KARAR-GUNLUGU § WhatsApp hukuk kararları K3 (WhatsApp onayı kanal tercihidir; seçim consent_records'a metin sürümüyle yazılır);
// acik-sorular.md T-176 (8)(c) varsayımları; sözleşme PublicAppointmentCreate.messageChannel, PublicOtpRequest.channel, MeConsent.messageChannel,
// meUpdateMessageChannel, CustomerSummary.messageChannel. Saat: 2026-11-25 09:00Z (Çarşamba 12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class MessageChannelPreferenceTests(PostgresFixture db) : IAsyncLifetime
{
    private const string MervePhone = "+905551112266";
    private const string OwnerPhone = "+905324187766";
    private const string FridayAt1430 = "2026-11-27T11:30:00Z";
    private const string NoticeVersion = "2026-11-01";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _brandId = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _fon = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = Factory(sms: "Fake");
        await SetUpAsync();
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task SmsChoice_IsRecordedAsChannelPreference_AndBrandMessagesSkipWhatsApp()
    {
        var merve = await SignInAsync(MervePhone);

        var created = await BookAsync(merve, FridayAt1430, "Sms");
        created.Status.ShouldBe(201, created.Body.ToString());

        (await _api.ScalarAsync<string>(
            "SELECT consent_type || '|' || is_granted || '|' || document_version || '|' || channel || '|' || (brand_id IS NOT NULL) FROM customers.consent_records WHERE consent_type = 'WhatsAppMessages'"))
            .ShouldBe($"WhatsAppMessages|false|{NoticeVersion}|CustomerApp|true", "SMS seçimi WhatsApp'a verilmemiş kanal tercihidir");

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'"))
            .ShouldBe("Push,Sms", "SMS'i seçen müşteriye WhatsApp denenmez");
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.reminder' LIMIT 1"))
            .ShouldBe("Push,Sms");
    }

    [Fact]
    public async Task WhatsAppChoice_IsRecorded_SameValueAddsNoRow_AndOmittedChannelKeepsThePreference()
    {
        var merve = await SignInAsync(MervePhone);

        (await BookAsync(merve, FridayAt1430, "WhatsApp")).Status.ShouldBe(201);
        (await BookAsync(merve, "2026-11-27T13:00:00Z", "WhatsApp")).Status.ShouldBe(201);
        (await BookAsync(merve, "2026-11-27T14:00:00Z", channel: null)).Status.ShouldBe(201);

        (await _api.ScalarAsync<string>(
            "SELECT string_agg(is_granted::text, ',') FROM customers.consent_records WHERE consent_type = 'WhatsAppMessages'"))
            .ShouldBe("true", "aynı değer ve gönderilmeyen kanal yeni satır yazmaz");

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await _api.ScalarAsync<string>(
            "SELECT DISTINCT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'"))
            .ShouldBe("Push,WhatsApp,Sms");
    }

    [Fact]
    public async Task SmsChoice_IsIgnored_WhileSmsIsOff()
    {
        await _factory.DisposeAsync();
        await ManageApi.ResetAsync(db);
        _factory = Factory(sms: string.Empty);
        await SetUpAsync();
        var merve = await SignInAsync(MervePhone);

        (await BookAsync(merve, FridayAt1430, "Sms")).Status.ShouldBe(201);

        (await _api.ScalarAsync<long>("SELECT count(*) FROM customers.consent_records WHERE consent_type = 'WhatsAppMessages'"))
            .ShouldBe(0, "SMS kapalıyken WhatsApp tek kanaldır; seçim yok sayılır");
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'appointment.confirmed'"))
            .ShouldBe("Push,WhatsApp,Sms");
    }

    [Fact]
    public async Task PublicOtp_WithSmsChannel_SkipsWhatsApp()
    {
        var sms = await _api.SendAsync(HttpMethod.Post, "/api/v1/public/otp/request", new { phone = MervePhone, branchId = _merkez, channel = "Sms" });
        sms.Status.ShouldBe(200, sms.Body.ToString());
        var challenge = sms.Body.GetProperty("challenge");
        challenge.GetProperty("channel").GetString().ShouldBe("Sms");
        challenge.GetProperty("smsFallback").GetBoolean().ShouldBeFalse();
        (await _api.ScalarAsync<string>(
            $"SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'otp.code' AND recipient_phone = '{MervePhone}'"))
            .ShouldBe("Sms");

        _factory.Clock.Advance(Duration.FromMinutes(2));
        var whatsApp = await _api.SendAsync(HttpMethod.Post, "/api/v1/public/otp/request", new { phone = "+905551112277", branchId = _merkez });
        whatsApp.Body.GetProperty("challenge").GetProperty("channel").GetString().ShouldBe("WhatsApp");
        (await _api.ScalarAsync<string>(
            "SELECT array_to_string(channel_plan, ',') FROM notifications.notification_outbox WHERE event_code = 'otp.code' AND recipient_phone = '+905551112277'"))
            .ShouldBe("WhatsApp,Sms");
    }

    [Fact]
    public async Task MeConsents_ShowTheChannel_AndTheSelectorRecordsChanges()
    {
        var merve = await SignInAsync(MervePhone);
        (await BookAsync(merve, FridayAt1430, channel: null)).Status.ShouldBe(201);

        var list = await _api.GetAsync("/api/v1/me/consents", merve);
        Row(list.Body).GetProperty("messageChannel").GetString().ShouldBe("WhatsApp", "kayıt yoksa WhatsApp");

        var updated = await _api.SendAsync(HttpMethod.Put, "/api/v1/me/consents/message-channel", new { brandId = _brandId, channel = "Sms" }, merve);
        updated.Status.ShouldBe(200, updated.Body.ToString());
        Row(updated.Body).GetProperty("messageChannel").GetString().ShouldBe("Sms");
        (await _api.SendAsync(HttpMethod.Put, "/api/v1/me/consents/message-channel", new { brandId = _brandId, channel = "Sms" }, merve)).Status.ShouldBe(200);
        (await _api.ScalarAsync<string>(
            "SELECT string_agg(is_granted || '/' || channel || '/' || document_version, ',') FROM customers.consent_records WHERE consent_type = 'WhatsAppMessages'"))
            .ShouldBe($"false/CustomerApp/{NoticeVersion}", "aynı değer yeni satır yazmaz; sürüm son aydınlatma kaydından");

        var card = await CustomerCardAsync();
        card.GetProperty("messageChannel").GetString().ShouldBe("Sms");

        (await _api.SendAsync(HttpMethod.Put, "/api/v1/me/consents/message-channel", new { brandId = "0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f6c99", channel = "Sms" }, merve))
            .Status.ShouldBe(404);
        (await _api.SendAsync(HttpMethod.Put, "/api/v1/me/consents/message-channel", new { brandId = _brandId }, merve)).Status.ShouldBe(400);
    }

    [Fact]
    public async Task MeChannelSelector_RejectsSms_WhileSmsIsOff()
    {
        await _factory.DisposeAsync();
        await ManageApi.ResetAsync(db);
        _factory = Factory(sms: string.Empty);
        await SetUpAsync();
        var merve = await SignInAsync(MervePhone);
        (await BookAsync(merve, FridayAt1430, channel: null)).Status.ShouldBe(201);

        var rejected = await _api.SendAsync(HttpMethod.Put, "/api/v1/me/consents/message-channel", new { brandId = _brandId, channel = "Sms" }, merve);
        rejected.Status.ShouldBe(400, rejected.Body.ToString());
        rejected.Body.GetProperty("errors").GetProperty("channel")[0].GetString().ShouldBe("unavailable");
    }

    [Fact]
    public async Task CustomerCard_HasNoChannel_UntilTheCustomerChooses()
    {
        var merve = await SignInAsync(MervePhone);
        (await BookAsync(merve, FridayAt1430, channel: null)).Status.ShouldBe(201);

        var card = await CustomerCardAsync();
        card.TryGetProperty("messageChannel", out _).ShouldBeFalse("müşteri seçmediyse alan yazılmaz");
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
        _brandId = session.GetProperty("brand").GetProperty("id").GetString()!;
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

    private Task<ManageApi.Response> BookAsync(string token, string startUtc, string? channel)
    {
        var headers = new Dictionary<string, string>(Key(), StringComparer.Ordinal) { ["X-Client"] = "customer-app" };
        return _api.SendAsync(HttpMethod.Post, $"/api/v1/public/branches/{_merkez}/appointments", new
        {
            items = new[] { new { serviceId = _fon, staffId = _defne } },
            sameStaffForAll = true,
            startUtc,
            fullName = "Merve Yıldız",
            privacyNoticeAcknowledged = true,
            privacyNoticeVersion = NoticeVersion,
            marketingConsent = false,
            messageChannel = channel,
        }, token, headers);
    }

    private async Task<JsonElement> CustomerCardAsync()
    {
        var id = await _api.ScalarAsync<Guid>("SELECT id FROM customers.brand_customers LIMIT 1");
        var card = await _api.GetAsync($"/api/v1/manage/customers/{id}", _owner);
        card.Status.ShouldBe(200, card.Body.ToString());
        return card.Body;
    }

    private static JsonElement Row(JsonElement list) => list.GetProperty("items").EnumerateArray().ShouldHaveSingleItem();

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" };
}
