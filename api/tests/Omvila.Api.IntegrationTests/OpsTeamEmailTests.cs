using System.Net.Http.Headers;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-180 (ürün sahibi kararı 2026-12-19); bildirimler.md § OMVILA ekibine iş bildirimleri. Yeni işletme kaydı, havale
// bildirimi, SMS başlığı başvurusu ve işletmeyi kapatma talebi Platform:OpsAlertEmail'e anında e-posta olur. Kayıt e-postasında
// sahibin adı ve telefonu yazılır (ekip arar), onay işlerinde telefon yazılmaz; ad ve telefon günlüğe yazılmaz. Bağlantılar
// Platform:AdminPanelBaseUrl'den; ayar boşsa buton yok. Adres boşsa e-posta yok. Salt okunur, iptal ve kurulumda takılanlar
// (StalledOnboardingDays 3, StalledOnboardingDigestHour 9, Europe/Istanbul) e-postalarında da sahibin adı ve telefonu yazılır.
// Saat: 2026-11-25 09:00Z (Çarşamba 12:00 İstanbul); deneme 14 gün → 2026-12-09.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OpsTeamEmailTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OpsAddress = "ekip@example.com";
    private const string AdminBase = "https://admin.example.test/";
    private const string OwnerPhone = "+905324187731";
    private const string AdvanceJob = "Omvila.Modules.Platform.Jobs.AdvanceSubscriptionStatuses, Omvila.Modules.Platform";
    private const string StalledJob = "Omvila.Modules.Platform.Jobs.QueueStalledOnboardingDigest, Omvila.Modules.Platform";

    private readonly SerilogCapture _logs = new();
    private OmvilaApiFactory? _factory;
    private ManageApi _api = null!;
    private int _requests;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync() => await ManageApi.ResetAsync(db);

    public async ValueTask DisposeAsync()
    {
        if (_factory is not null)
        {
            await _factory.DisposeAsync();
        }
    }

    [Fact]
    public async Task Signup_EmailsTeam_WithOwnerNameAndPhone_AndBrandLink_PhoneNotLogged()
    {
        Start(OpsAddress, AdminBase);
        var token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var brandId = await BrandIdAsync(token);

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.brand_signed_up").ShouldHaveSingleItem();
        mail.To.ShouldBe(OpsAddress);
        mail.Subject.ShouldBe("Yeni işletme kaydı: Kuaför Defne");
        mail.TextBody.ShouldContain("Sektör: Kuaför");
        mail.TextBody.ShouldContain("Sahibi: Defne Kaya");
        mail.TextBody.ShouldContain("Telefon: 0532 418 77 31");
        mail.TextBody.ShouldContain($"Markayı aç: {AdminBase}markalar/{brandId}");

        _logs.ShouldNotContainAny("+905324187731", "0532 418 77 31", "5324187731", "Defne Kaya");
    }

    [Fact]
    public async Task NoOpsAddress_SignupSendsNothingToTeam()
    {
        Start(string.Empty, AdminBase);
        await _api.SignupAsync(OwnerPhone, "Kuaför Defne");

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        Emails().Sent.ShouldNotContain(e => e.EventCode.StartsWith("ops.", StringComparison.Ordinal));
    }

    [Fact]
    public async Task NoAdminPanelUrl_EmailHasNoButton()
    {
        Start(OpsAddress, string.Empty);
        await _api.SignupAsync(OwnerPhone, "Kuaför Defne");

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.brand_signed_up").ShouldHaveSingleItem();
        mail.TextBody.ShouldNotContain("Markayı aç");
        mail.HtmlBody.ShouldNotContain("markalar/");
    }

    [Fact]
    public async Task SmsSenderRequest_EmailsTeam_WithQueueLink_NoPhone()
    {
        Start(OpsAddress, AdminBase);
        var token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/brand/sms-sender", new { name = "DEFNEKUAFOR" }, token, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.sms_sender_requested").ShouldHaveSingleItem();
        mail.To.ShouldBe(OpsAddress);
        mail.Subject.ShouldBe("SMS başlığı başvurusu: Kuaför Defne");
        mail.TextBody.ShouldContain("İstenen ad: DEFNEKUAFOR");
        mail.TextBody.ShouldContain($"Onay kuyruğunu aç: {AdminBase}onay");
        mail.TextBody.ShouldNotContain("418 77 31");
    }

    [Fact]
    public async Task PaymentNotice_EmailsTeam_WithNoticeLink_NoPhone()
    {
        Start(OpsAddress, AdminBase);
        var token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        await _api.ScalarAsync<int>("UPDATE tenancy.brands SET email = 'salon@example.com' RETURNING 1");
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        using var form = new MultipartFormDataContent { { new StringContent("Subscription"), "purpose" } };
        var receipt = new ByteArrayContent("%PDF-1.4 dekont"u8.ToArray());
        receipt.Headers.ContentType = new MediaTypeHeaderValue("application/pdf");
        form.Add(receipt, "receipt", "dekont.pdf");
        var notice = await _api.SendRawAsync(HttpMethod.Post, "/api/v1/manage/subscription/payment-notices", form, token, Key());
        notice.Status.ShouldBe(201, notice.Text);
        var noticeId = notice.Json.GetProperty("id").GetString();
        var code = notice.Json.GetProperty("transferCode").GetString();
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.payment_notice_submitted").ShouldHaveSingleItem();
        mail.To.ShouldBe(OpsAddress);
        mail.Subject.ShouldBe("Havale bildirimi: Kuaför Defne");
        mail.TextBody.ShouldContain("Amaç: Abonelik");
        mail.TextBody.ShouldContain($"Açıklama kodu: {code}");
        mail.TextBody.ShouldContain("Dekont: Eklendi");
        mail.TextBody.ShouldContain($"Bildirimi aç: {AdminBase}onay/havale/{noticeId}");
        mail.TextBody.ShouldNotContain("418 77 31");
        mail.TextBody.ShouldNotContain("dekont.pdf");
        Emails().Sent.ShouldContain(e => e.EventCode == "owner.payment_notice_received", "işletme e-postası da gider");
    }

    [Fact]
    public async Task ClosureRequest_EmailsTeam_WithQueueLink()
    {
        Start(OpsAddress, AdminBase);
        var token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        _factory!.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/me/account/deletion/otp", null, token);
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var otpCode = await _api.ScalarAsync<string>(
            "SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1");
        var created = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/manage/brand/closure-request", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code = otpCode }, token);
        created.Status.ShouldBe(201, created.Body.ToString());
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.brand_closure_requested").ShouldHaveSingleItem();
        mail.To.ShouldBe(OpsAddress);
        mail.Subject.ShouldBe("İşletmeyi kapatma talebi: Kuaför Defne");
        mail.TextBody.ShouldContain("İşletme e-postası: Yok");
        mail.TextBody.ShouldContain($"Onay kuyruğunu aç: {AdminBase}onay");
        mail.TextBody.ShouldNotContain("418 77 31");
    }

    [Fact]
    public async Task ReadOnlyThenCancelled_EmailsTeam_WithOwnerNameAndPhone()
    {
        Start(OpsAddress, AdminBase);
        var token = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var brandId = await BrandIdAsync(token);

        foreach (var day in new[] { Instant.FromUtc(2026, 12, 9, 9, 0), Instant.FromUtc(2026, 12, 15, 9, 0), Instant.FromUtc(2026, 12, 16, 9, 0) })
        {
            AdvanceTo(day);
            await _api.RunJobAsync(AdvanceJob);
        }

        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var readOnly = OpsEmails("ops.subscription_read_only").ShouldHaveSingleItem();
        readOnly.To.ShouldBe(OpsAddress);
        readOnly.Subject.ShouldBe("Panel salt okunura geçti: Kuaför Defne");
        readOnly.TextBody.ShouldContain("Sahibi: Defne Kaya");
        readOnly.TextBody.ShouldContain("Telefon: 0532 418 77 31");
        readOnly.TextBody.ShouldContain("İptal günü: 15 Ocak 2027");
        readOnly.TextBody.ShouldContain($"Markayı aç: {AdminBase}markalar/{brandId}");

        AdvanceTo(Instant.FromUtc(2027, 1, 15, 9, 0));
        await _api.RunJobAsync(AdvanceJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        var cancelled = OpsEmails("ops.subscription_cancelled").ShouldHaveSingleItem();
        cancelled.Subject.ShouldBe("Abonelik iptal edildi: Kuaför Defne");
        cancelled.TextBody.ShouldContain("Neden: Ödeme gelmedi");
        cancelled.TextBody.ShouldContain("Telefon: 0532 418 77 31");
        cancelled.TextBody.ShouldContain("Arşiv günü: 14 Şubat 2027");

        _logs.ShouldNotContainAny("0532 418 77 31", "5324187731");
    }

    [Fact]
    public async Task StalledOnboarding_ThreeDaysAfterSignup_ListsBrandMissingSteps_OncePerDay()
    {
        Start(OpsAddress, AdminBase);
        var stalled = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var stalledId = await BrandIdAsync(stalled);
        var ready = await _api.SignupAsync("+905324187732", "Berber Ali");
        await CompleteSetupAsync(ready);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        // 2 gün sonra 09:30 İstanbul: henüz liste yok.
        AdvanceTo(Instant.FromUtc(2026, 11, 27, 6, 30));
        await _api.RunJobAsync(StalledJob);
        // 3 gün sonra: saat 09:00–10:00 dışında liste yok, içinde iki tur bir e-posta.
        AdvanceTo(Instant.FromUtc(2026, 11, 28, 5, 30));
        await _api.RunJobAsync(StalledJob);
        AdvanceTo(Instant.FromUtc(2026, 11, 28, 6, 10));
        await _api.RunJobAsync(StalledJob);
        AdvanceTo(Instant.FromUtc(2026, 11, 28, 6, 50));
        await _api.RunJobAsync(StalledJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);

        var mail = OpsEmails("ops.stalled_onboarding").ShouldHaveSingleItem();
        mail.To.ShouldBe(OpsAddress);
        mail.Subject.ShouldBe("Kurulumda takılan 1 işletme");
        mail.TextBody.ShouldContain("Kuaför Defne");
        mail.TextBody.ShouldNotContain("Berber Ali", customMessage: "kurulumu tamam olan listelenmez");
        mail.TextBody.ShouldContain("Sahibi: Defne Kaya");
        mail.TextBody.ShouldContain("Telefon: 0532 418 77 31");
        mail.TextBody.ShouldContain("Kayıt günü: 25 Kasım 2026");
        mail.TextBody.ShouldContain("Eksik: Hizmet, çalışma saatleri");
        mail.TextBody.ShouldContain($"Markayı aç: {AdminBase}markalar/{stalledId}");

        // Ertesi gün aynı marka yeniden listelenmez.
        AdvanceTo(Instant.FromUtc(2026, 11, 29, 6, 30));
        await _api.RunJobAsync(StalledJob);
        await _api.RunJobAsync(ManageApi.OutboxDispatcherJob);
        OpsEmails("ops.stalled_onboarding").Count.ShouldBe(1);
        _logs.ShouldNotContainAny("0532 418 77 31", "5324187731");
    }

    private async Task CompleteSetupAsync(string token)
    {
        var session = (await _api.GetAsync("/api/v1/manage/session", token)).Body;
        var branch = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var owner = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var week = new
        {
            days = Enumerable.Range(1, 6).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
        };
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{branch}/working-hours", token);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{branch}/working-hours", week, token, hours.ETag)).Status.ShouldBe(200);
        var category = (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/service-categories", new { name = "Saç" }, token, Key()))
            .Body.GetProperty("id").GetString()!;
        var service = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Saç kesimi",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { owner },
        }, token, Key());
        service.Status.ShouldBe(201, service.Body.ToString());
    }

    private void AdvanceTo(Instant target)
    {
        var now = _factory!.Clock.GetCurrentInstant();
        if (target > now)
        {
            _factory.Clock.Advance(target - now);
        }
    }

    private void Start(string opsAddress, string adminBase)
    {
        _factory = new OmvilaApiFactory(
            db,
            new Dictionary<string, string?>(StringComparer.Ordinal)
            {
                ["Auth:AccessTokenMinutes"] = "600",
                ["Platform:OpsAlertEmail"] = opsAddress,
                ["Platform:AdminPanelBaseUrl"] = adminBase,
            },
            _logs);
        _api = new ManageApi(_factory, db);
    }

    private async Task<string> BrandIdAsync(string token) =>
        (await _api.GetAsync("/api/v1/manage/session", token)).Body.GetProperty("brand").GetProperty("id").GetString()!;

    private FakeEmailSender Emails() => _factory!.Services.GetRequiredService<FakeEmailSender>();

    private List<EmailMessage> OpsEmails(string eventCode) =>
        [.. Emails().Sent.Where(e => string.Equals(e.EventCode, eventCode, StringComparison.Ordinal))];

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };
}
