using System.Text.Json;
using Microsoft.Extensions.Configuration;
using NodaTime;
using NodaTime.Text;
using Omvila.Host.PlatformUsers;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: T-188 deneme kampanyası. adminCreate/Update/EndTrialCampaign (Yönetici ve Finans; Destek görür, 403), publicGetTrialOffer
// (girişsiz, panel adı sızmaz), kayıtta süre ve hediye sabitlenir (kampanya bitince değişmez), çakışan tarih 409 trial_campaign_overlap.
// Saat: TestClock.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class TrialCampaignTests(PostgresFixture db) : IAsyncLifetime
{
    private const string FinancePhone = "+905550009931";
    private const string SupportPhone = "+905550009932";
    private const string Campaigns = "/api/v1/admin/trial-campaigns";
    private const string Offer = "/api/v1/public/trial-offer";
    private const string SiteText = "31 Ocak’a kadar kaydolun, 30 gün ücretsiz kullanın.";
    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private static int _requests;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    private LocalDate Today => BillingCalendarToday(_factory.Clock.GetCurrentInstant());

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "600" });
        _api = new ManageApi(_factory, db);
        (await CreatePlatformUserAsync(FinancePhone, "Can Aydın", "PlatformFinance")).ShouldBe(0);
        (await CreatePlatformUserAsync(SupportPhone, "Ayşe Demir", "PlatformSupport")).ShouldBe(0);
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task ActiveCampaign_FixesTermsAtSignup_AndEndingRestoresStandardTrial()
    {
        var finance = await AdminSignInAsync(FinancePhone);
        var standard = await _api.SendAsync(HttpMethod.Get, Offer, null);
        standard.Status.ShouldBe(200, standard.Body.ToString());
        standard.Body.GetProperty("trialDays").GetInt32().ShouldBe(14);
        standard.Body.GetProperty("campaign").ValueKind.ShouldBe(JsonValueKind.Null);
        standard.Header("Cache-Control").ShouldBe("public, max-age=60");

        var created = await WriteAsync(HttpMethod.Post, Campaigns, Input(Today, Today.PlusDays(36)), finance);

        created.Status.ShouldBe(201, created.Body.ToString());
        created.Body.GetProperty("status").GetString().ShouldBe("Active");
        var offer = await _api.SendAsync(HttpMethod.Get, Offer, null);
        offer.Body.GetProperty("trialDays").GetInt32().ShouldBe(30);
        offer.Body.GetProperty("trialCredits").GetInt32().ShouldBe(400);
        offer.Body.GetProperty("campaign").GetProperty("siteText").GetString().ShouldBe(SiteText);
        offer.Body.ToString().ShouldNotContain("Açılış");

        await _api.SignupAsync("+905324187731", "Kuaför Defne");
        (await TrialDaysAsync("Kuaför Defne")).ShouldBe(30);
        (await CreditsAsync("Kuaför Defne")).ShouldBe(400);
        var listed = (await _api.GetAsync(Campaigns, finance)).Body;
        listed.GetProperty("standardTrialDays").GetInt32().ShouldBe(14);
        listed.GetProperty("items")[0].GetProperty("signupCount").GetInt32().ShouldBe(1);

        var path = $"{Campaigns}/{created.Body.GetProperty("id").GetGuid()}";
        var edit = await WriteAsync(HttpMethod.Put, path, Input(Today, Today.PlusDays(60)), finance, created.ETag);
        edit.Status.ShouldBe(409, edit.Body.ToString());
        edit.Body.GetProperty("code").GetString().ShouldBe("invalid_state_transition");
        (await WriteAsync(HttpMethod.Post, path + "/end", null, finance, "W/\"1\"")).Status.ShouldBe(412);
        var ended = await WriteAsync(HttpMethod.Post, path + "/end", null, finance, created.ETag);
        ended.Status.ShouldBe(200, ended.Body.ToString());
        ended.Body.GetProperty("status").GetString().ShouldBe("Ended");
        ended.Body.GetProperty("signupCount").GetInt32().ShouldBe(1);
        (await WriteAsync(HttpMethod.Post, path + "/end", null, finance, ended.ETag)).Status.ShouldBe(409);

        await _api.SignupAsync("+905324187732", "Berber Kemal");
        (await TrialDaysAsync("Berber Kemal")).ShouldBe(14);
        (await TrialDaysAsync("Kuaför Defne")).ShouldBe(30, "kampanya bitince verilen hak değişmez");
        (await _api.SendAsync(HttpMethod.Get, Offer, null)).Body.GetProperty("trialDays").GetInt32().ShouldBe(14);
        (await _api.ScalarAsync<long>("SELECT count(*) FROM platform.audit_logs WHERE entity_type = 'TrialCampaign'")).ShouldBe(2);
        // Bitirilen kampanyanın tarihleri yeniden kullanılabilir.
        (await WriteAsync(HttpMethod.Post, Campaigns, Input(Today, Today.PlusDays(5)), finance)).Status.ShouldBe(201);
    }

    [Fact]
    public async Task PlannedCampaign_IsEditable_DoesNotApplyYet_AndDatesCannotOverlap()
    {
        var finance = await AdminSignInAsync(FinancePhone);
        var start = Today.PlusDays(10);
        var created = await WriteAsync(HttpMethod.Post, Campaigns, Input(start, start.PlusDays(10)), finance);
        created.Body.GetProperty("status").GetString().ShouldBe("Planned", created.Body.ToString());
        (await _api.SendAsync(HttpMethod.Get, Offer, null)).Body.GetProperty("trialDays").GetInt32().ShouldBe(14);

        var overlap = await WriteAsync(HttpMethod.Post, Campaigns, Input(start.PlusDays(10), start.PlusDays(20)), finance);
        overlap.Status.ShouldBe(409, overlap.Body.ToString());
        overlap.Body.GetProperty("code").GetString().ShouldBe("trial_campaign_overlap");
        (await WriteAsync(HttpMethod.Post, Campaigns, Input(start.PlusDays(11), start.PlusDays(20)), finance)).Status.ShouldBe(201);

        var path = $"{Campaigns}/{created.Body.GetProperty("id").GetGuid()}";
        var edited = await WriteAsync(HttpMethod.Put, path, Input(start.PlusDays(1), start.PlusDays(9), 45), finance, created.ETag);
        edited.Status.ShouldBe(200, edited.Body.ToString());
        edited.Body.GetProperty("trialDays").GetInt32().ShouldBe(45);
        (await WriteAsync(HttpMethod.Put, path, Input(start, start), finance, created.ETag)).Status.ShouldBe(412);
        (await WriteAsync(HttpMethod.Put, path, Input(start, start.PlusDays(12)), finance, edited.ETag)).Status.ShouldBe(409);
        (await WriteAsync(HttpMethod.Put, $"{Campaigns}/{Guid.Empty}", Input(start, start), finance, edited.ETag)).Status.ShouldBe(404);

        var invalid = await WriteAsync(HttpMethod.Post, Campaigns, Input(Today.PlusDays(-1), start, 13), finance);
        invalid.Status.ShouldBe(400, invalid.Body.ToString());
        invalid.Body.GetProperty("errors").GetProperty("startsOn")[0].GetString().ShouldBe("out_of_range");
        invalid.Body.GetProperty("errors").GetProperty("trialDays")[0].GetString().ShouldBe("out_of_range");
    }

    [Fact]
    public async Task OverlapRace_IsStoppedByDatabaseConstraint()
    {
        const string insert = """
            INSERT INTO platform.trial_campaigns (id, name, starts_on, ends_on, trial_days, trial_credits, site_text, created_utc)
            VALUES (gen_random_uuid(), 'Yarış', '2027-03-01', '2027-03-31', 30, 400, 'Mart boyunca 30 gün.', now()) RETURNING 1
            """;
        await _api.ScalarAsync<int>(insert);

        var error = await Should.ThrowAsync<Npgsql.PostgresException>(() => _api.ScalarAsync<int>(insert));

        error.ConstraintName.ShouldBe("ex_trial_campaigns_dates");
    }

    [Fact]
    public async Task Support_Sees_ButCannotSave()
    {
        var support = await AdminSignInAsync(SupportPhone);

        (await _api.GetAsync(Campaigns, support)).Status.ShouldBe(200);
        (await WriteAsync(HttpMethod.Post, Campaigns, Input(Today, Today), support)).Status.ShouldBe(403);
        (await WriteAsync(HttpMethod.Put, $"{Campaigns}/{Guid.Empty}", Input(Today, Today), support, "W/\"1\"")).Status.ShouldBe(403);
        (await WriteAsync(HttpMethod.Post, $"{Campaigns}/{Guid.Empty}/end", null, support, "W/\"1\"")).Status.ShouldBe(403);
    }

    private static LocalDate BillingCalendarToday(Instant now) => now.InZone(DateTimeZoneProviders.Tzdb["Europe/Istanbul"]).Date;

    private static object Input(LocalDate startsOn, LocalDate endsOn, int trialDays = 30) => new
    {
        name = "Açılış",
        startsOn = LocalDatePattern.Iso.Format(startsOn),
        endsOn = LocalDatePattern.Iso.Format(endsOn),
        trialDays,
        trialCredits = 400,
        siteText = SiteText,
    };

    private Task<ManageApi.Response> WriteAsync(HttpMethod method, string path, object? body, string token, string? ifMatch = null) =>
        _api.SendAsync(method, path, body, token, ifMatch is null
            ? new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{Interlocked.Increment(ref _requests):D12}" }
            : new Dictionary<string, string>(StringComparer.Ordinal) { ["If-Match"] = ifMatch });

    private Task<int> TrialDaysAsync(string brand) => _api.ScalarAsync<int>($"""
        SELECT s.trial_ends_on - s.current_period_start FROM platform.subscriptions s JOIN tenancy.brands b ON b.id = s.brand_id WHERE b.name = '{brand}'
        """);

    private Task<int> CreditsAsync(string brand) => _api.ScalarAsync<int>($"""
        SELECT sum(c.amount)::int FROM notifications.credit_transactions c JOIN tenancy.brands b ON b.id = c.brand_id WHERE b.name = '{brand}'
        """);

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

    private async Task<string> AdminSignInAsync(string phone)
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
        return verified.Body.GetProperty("accessToken").GetString()!;
    }
}
