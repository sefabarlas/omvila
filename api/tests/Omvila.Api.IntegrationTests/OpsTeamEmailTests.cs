using System.Net.Http.Headers;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-180 (ürün sahibi kararı 2026-12-19); bildirimler.md § OMVILA ekibine iş bildirimleri. Yeni işletme kaydı, havale
// bildirimi, SMS başlığı başvurusu ve işletmeyi kapatma talebi Platform:OpsAlertEmail'e anında e-posta olur. Kayıt e-postasında
// sahibin adı ve telefonu yazılır (ekip arar), onay işlerinde telefon yazılmaz; ad ve telefon günlüğe yazılmaz. Bağlantılar
// Platform:AdminPanelBaseUrl'den; ayar boşsa buton yok. Adres boşsa e-posta yok.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class OpsTeamEmailTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OpsAddress = "ekip@example.com";
    private const string AdminBase = "https://admin.example.test/";
    private const string OwnerPhone = "+905324187731";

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
