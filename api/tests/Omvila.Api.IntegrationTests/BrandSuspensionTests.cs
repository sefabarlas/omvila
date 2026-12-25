using System.Text.Json;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Host.PlatformUsers;
using Omvila.Infrastructure.Security;
using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: dilim-13 kabul kriterleri 1–4, 6, 8, 9 (T-189); durum-makinesi.md § 10; api-kurallari.md § Askıdaki marka; sözleşme
// adminChangeBrandStatus, AdminBrandSuspension, ManageSuspension. Saat: 2026-11-25 09:00Z (12:00 İstanbul).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed partial class BrandSuspensionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string AdminPhone = "+905550009901";
    private const string SupportPhone = "+905550009902";
    private const string Reason = "Fatura 2026-112 ödenmedi";
    private const string Message = "Abonelik ödemenizi alamadık.";

    // api-kurallari.md § Askıdaki marka: oturum isteyen açık uçlar (giriş ve yenileme uçları jetonsuzdur).
    private static readonly string[] OpenEndpoints =
    [
        "manageDeleteAccount", "manageGetBrandClosureRequest", "manageGetBrandClosureTerms", "manageGetLatestDataExport", "manageGetSession",
        "manageLogout", "manageRequestAccountDeletionOtp", "manageRequestBrandClosure", "manageRequestDataExport",
    ];

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _admin = null!;
    private string _brand = null!;
    private string _branch = null!;
    private string _staff = null!;
    private int _requests;

    private static CancellationToken Ct => TestContext.Current.CancellationToken;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db, new Dictionary<string, string?>(StringComparer.Ordinal) { ["Auth:AccessTokenMinutes"] = "43200" });
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        _brand = session.GetProperty("brand").GetProperty("id").GetString()!;
        _branch = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _staff = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        _admin = await AdminAsync(AdminPhone, "Deniz Yılmaz", "PlatformAdmin");
    }

    public async ValueTask DisposeAsync()
    {
        await _api.ScalarAsync<long>("WITH s AS (DELETE FROM platform.subscriptions RETURNING 1) SELECT count(*) FROM s");
        await _factory.DisposeAsync();
    }

    [Fact]
    public async Task Criterion1And2_EveryManageEndpointClosesWithTheSameToken_ExceptTheListedOnes()
    {
        (await SuspendAsync()).Status.ShouldBe(200);

        var endpoints = _factory.Services.GetServices<EndpointDataSource>().SelectMany(s => s.Endpoints).OfType<RouteEndpoint>()
            .Where(e => e.RoutePattern.RawText!.StartsWith("/api/v1/manage/", StringComparison.Ordinal) && e.Metadata.GetMetadata<IAllowAnonymous>() is null)
            .ToList();
        endpoints.Where(e => e.Metadata.GetMetadata<AllowedWhileSuspendedMetadata>() is not null)
            .Select(e => e.Metadata.GetMetadata<IEndpointNameMetadata>()!.EndpointName).Order(StringComparer.Ordinal).ShouldBe(OpenEndpoints);

        var open = new List<string>();
        var closed = 0;
        foreach (var endpoint in endpoints.Where(e => e.Metadata.GetMetadata<AllowedWhileSuspendedMetadata>() is null))
        {
            var method = endpoint.Metadata.GetMetadata<HttpMethodMetadata>()!.HttpMethods[0];
            var path = RouteParameter().Replace(endpoint.RoutePattern.RawText!, m => m.Value.Contains(":int", StringComparison.Ordinal) ? "1" : _brand);
            var response = await _api.SendAsync(new HttpMethod(method), path, null, _owner);
            if (response.Status != 403 || !string.Equals(Code(response), "brand_suspended", StringComparison.Ordinal))
            {
                open.Add($"{method} {path}: {response.Status}");
            }

            closed++;
        }

        open.ShouldBeEmpty();
        closed.ShouldBeGreaterThan(100);
    }

    [Fact]
    public async Task Criterion3_OwnerSeesNoteExportsAndLeaves_StaffSeesNeither()
    {
        var staff = await _api.AddMemberAndSignInAsync(_owner, "+905324187711", "Staff", _branch);
        (await _api.GetAsync("/api/v1/manage/session", _owner)).Body.GetProperty("suspension").ValueKind.ShouldBe(JsonValueKind.Null);
        (await SuspendAsync()).Status.ShouldBe(200);

        var own = await _api.GetAsync("/api/v1/manage/session", _owner);
        own.Status.ShouldBe(200, own.Body.ToString());
        own.Body.GetProperty("brand").GetProperty("status").GetString().ShouldBe("Suspended");
        own.Body.GetProperty("suspension").GetProperty("messageToBrand").GetString().ShouldBe(Message);
        own.Body.ToString().ShouldNotContain(Reason);

        var theirs = (await _api.GetAsync("/api/v1/manage/session", staff)).Body.GetProperty("suspension");
        theirs.GetProperty("suspendedUtc").ValueKind.ShouldBe(JsonValueKind.String);
        theirs.TryGetProperty("messageToBrand", out _).ShouldBeFalse();

        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/brand/data-exports", new { email = "defne@ornek.com" }, _owner, Key())).Status.ShouldBe(202);
        (await _api.GetAsync("/api/v1/manage/brand/closure-terms", _owner)).Status.ShouldBe(200);
        (await _api.GetAsync("/api/v1/manage/brand/closure-request", _owner)).Status.ShouldBe(404, "bekleyen talep yok; uç açık");
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/me/account/deletion/otp", new { }, _owner, Key());
        otp.Status.ShouldBe(202, otp.Body.ToString());
        var code = await _api.ScalarAsync<string>(
            "SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1");
        var closure = await _api.SendAsync(
            HttpMethod.Post, "/api/v1/manage/brand/closure-request", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code }, _owner, Key());
        closure.Status.ShouldBe(201, closure.Body.ToString());

        var export = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/brand/data-exports", new { email = "defne@ornek.com" }, staff, Key());
        export.Status.ShouldBe(403);
        Code(export).ShouldBe("forbidden");
    }

    [Fact]
    public async Task Criterion4_ReopenReturnsToPreviousStatus_ArchivedIsConflict()
    {
        (await SuspendAsync()).Status.ShouldBe(200);
        var again = await SuspendAsync();
        again.Status.ShouldBe(409);
        Code(again).ShouldBe("invalid_state_transition");
        (await ReopenAsync()).Body.GetProperty("brandStatus").GetString().ShouldBe("Onboarding");

        await SetStatusAsync("Active");
        (await SuspendAsync()).Status.ShouldBe(200);
        var reopened = await ReopenAsync();
        reopened.Body.GetProperty("brandStatus").GetString().ShouldBe("Active");
        reopened.Body.GetProperty("suspension").ValueKind.ShouldBe(JsonValueKind.Null);
        (await _api.GetAsync("/api/v1/manage/brand", _owner)).Status.ShouldBe(200, "aynı jetonla, yeniden giriş istemeden");
        (await _api.ScalarAsync<long>("SELECT count(*) FROM tenancy.brand_suspensions WHERE ended_utc IS NOT NULL")).ShouldBe(2);

        await SetStatusAsync("Archived");
        Code(await SuspendAsync()).ShouldBe("invalid_state_transition");
        Code(await ReopenAsync()).ShouldBe("invalid_state_transition");
    }

    [Fact]
    public async Task Criterion6_NoShowIsNeverWrittenForAppointmentsThatPassedWhileSuspended()
    {
        var service = await PrepareBookingAsync();
        await SetStatusAsync("Active");
        var passed = await BookAsync(service, "2026-11-25T10:00:00Z");
        var later = await BookAsync(service, "2026-11-25T14:00:00Z");
        await BookAsync(service, "2026-11-26T10:00:00Z");

        SetClock(9, 30);
        var suspended = await SuspendAsync();
        var impact = suspended.Body.GetProperty("suspensionImpact");
        impact.GetProperty("upcomingAppointmentCount").GetInt32().ShouldBe(3);
        impact.GetProperty("pendingAppointmentCount").GetInt32().ShouldBe(0);
        suspended.Body.GetProperty("suspension").GetProperty("unmarkedAppointmentCount").GetInt32().ShouldBe(0);

        SetClock(12, 0);
        await _api.RunJobAsync(ManageApi.MarkNoShowsJob);
        (await StatusOfAsync(passed)).ShouldBe("Confirmed");
        (await DetailAsync()).Body.GetProperty("suspension").GetProperty("unmarkedAppointmentCount").GetInt32().ShouldBe(1);

        (await ReopenAsync()).Status.ShouldBe(200);
        SetClock(14, 15);
        await _api.RunJobAsync(ManageApi.MarkNoShowsJob);
        (await StatusOfAsync(passed)).ShouldBe("Confirmed", "askıya denk gelen randevuyu marka açıldıktan sonra da sistem kapatmaz");
        (await StatusOfAsync(later)).ShouldBe("NoShow", "askıdan sonraki randevuda kural aynı");
        (await _api.ScalarAsync<int>("SELECT sum(no_show_count)::int FROM customers.brand_customers")).ShouldBe(1);

        var appointment = await _api.GetAsync($"/api/v1/manage/appointments/{passed}", _owner);
        (await _api.WriteAsync(HttpMethod.Post, $"/api/v1/manage/appointments/{passed}/check-in", new { }, _owner, appointment.ETag)).Status.ShouldBe(200);
    }

    [Fact]
    public async Task Criterion8_OnlyAdminChangesStatus_BothTransitionsAudited_StaleVersionRejected()
    {
        var support = await AdminAsync(SupportPhone, "Ayşe Demir", "PlatformSupport");
        var before = await DetailAsync();
        (await ChangeAsync(new { status = "Suspended", reason = Reason, messageToBrand = Message, noticeGiven = false }, before.ETag, support)).Status.ShouldBe(403);

        var invalid = await ChangeAsync(new { status = "Suspended", reason = Reason }, before.ETag);
        invalid.Status.ShouldBe(400);
        invalid.Body.GetProperty("errors").GetProperty("messageToBrand")[0].GetString().ShouldBe("required");
        invalid.Body.GetProperty("errors").GetProperty("noticeGiven")[0].GetString().ShouldBe("required");

        var suspended = await SuspendAsync();
        suspended.Body.GetProperty("hasBrandEmail").GetBoolean().ShouldBeFalse();
        var card = suspended.Body.GetProperty("suspension");
        card.GetProperty("suspendedByName").GetString().ShouldBe("Deniz Yılmaz");
        card.GetProperty("noticeGiven").GetBoolean().ShouldBeTrue();
        card.GetProperty("messageToBrand").GetString().ShouldBe(Message);
        card.GetProperty("reason").GetString().ShouldBe(Reason);
        (await ChangeAsync(new { status = "Active", reason = "Ödeme geldi" }, before.ETag)).Status.ShouldBe(412);
        (await ReopenAsync()).Status.ShouldBe(200);

        (await _api.ScalarAsync<string>("""
            SELECT string_agg(concat_ws(':', changes->'status'->>0, changes->'status'->>1, changes->>'reason', changes->>'noticeGiven'), '|' ORDER BY id)
            FROM platform.audit_logs WHERE entity_type = 'Brand' AND action = 'Update' AND actor_type = 'PlatformUser'
            """)).ShouldBe($"Onboarding:Suspended:{Reason}:true|Suspended:Onboarding:Ödeme geldi");
    }

    [Fact]
    public async Task Criterion9_SuspensionDoesNotTouchAnotherBrand()
    {
        var kaan = await _api.SignupAsync("+905324187706", "Berber Kaan");
        (await SuspendAsync()).Status.ShouldBe(200);

        (await _api.GetAsync("/api/v1/manage/brand", kaan)).Status.ShouldBe(200);
        (await _api.GetAsync("/api/v1/manage/session", kaan)).Body.GetProperty("suspension").ValueKind.ShouldBe(JsonValueKind.Null);
    }

    private static string? Code(ManageApi.Response response) =>
        response.Body.ValueKind == JsonValueKind.Object && response.Body.TryGetProperty("code", out var code) ? code.GetString() : null;

    private Task<ManageApi.Response> DetailAsync() => _api.GetAsync($"/api/v1/admin/brands/{_brand}", _admin);

    private Task<ManageApi.Response> ChangeAsync(object body, string? etag, string? token = null) =>
        _api.WriteAsync(HttpMethod.Post, $"/api/v1/admin/brands/{_brand}/status", body, token ?? _admin, etag);

    private async Task<ManageApi.Response> SuspendAsync() =>
        await ChangeAsync(new { status = "Suspended", reason = Reason, messageToBrand = Message, noticeGiven = true }, (await DetailAsync()).ETag);

    private async Task<ManageApi.Response> ReopenAsync() => await ChangeAsync(new { status = "Active", reason = "Ödeme geldi" }, (await DetailAsync()).ETag);

    private Task<int> SetStatusAsync(string status) =>
        _api.ScalarAsync<int>($"UPDATE tenancy.brands SET status = '{status}' WHERE id = '{_brand}' RETURNING 1");

    private Task<string> StatusOfAsync(string appointmentId) =>
        _api.ScalarAsync<string>($"SELECT status FROM scheduling.appointments WHERE id = '{appointmentId}'");

    private void SetClock(int hour, int minute) => _factory.Clock.Reset(Instant.FromUtc(2026, 11, 25, hour, minute));

    private async Task<string> AdminAsync(string phone, string name, string role)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>(StringComparer.Ordinal)
            {
                ["platform-phone"] = phone,
                ["platform-name"] = name,
                ["platform-role"] = role,
            })
            .Build();
        (await PlatformUserCommand.RunAsync(_factory.Services, configuration, TextWriter.Null, Ct)).ShouldBe(0);
        _factory.Clock.Advance(Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/request", new { phone });
        var code = await _api.ScalarAsync<string>($"""
            SELECT payload->>'kod' FROM notifications.notification_outbox
            WHERE event_code = 'otp.code' AND recipient_phone = '{phone}' ORDER BY created_utc DESC, id DESC LIMIT 1
            """);
        var verified = await _api.SendAsync(HttpMethod.Post, "/api/v1/admin/auth/otp/verify", new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code });
        return verified.Body.GetProperty("accessToken").GetString()!;
    }

    private async Task<(string Service, string Customer)> PrepareBookingAsync()
    {
        var hours = await _api.GetAsync($"/api/v1/manage/branches/{_branch}/working-hours", _owner);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/branches/{_branch}/working-hours", Week(), _owner, hours.ETag)).Status.ShouldBe(200);
        var staff = await _api.GetAsync($"/api/v1/manage/staff/{_staff}", _owner);
        (await _api.WriteAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_staff}/branches/{_branch}/working-hours", Week(), _owner, staff.ETag)).Status.ShouldBe(200);
        var category = (await PostAsync("/api/v1/manage/service-categories", new { name = "Saç" })).Body.GetProperty("id").GetString();
        var service = await PostAsync("/api/v1/manage/services", new
        {
            categoryId = category,
            name = "Saç kesimi",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { _staff },
        });
        service.Status.ShouldBe(201, service.Body.ToString());
        var customer = await PostAsync("/api/v1/manage/customers", new { fullName = "Selin Arslan", phone = "0532 418 77 20" });
        customer.Status.ShouldBe(201, customer.Body.ToString());
        return (service.Body.GetProperty("id").GetString()!, customer.Body.GetProperty("id").GetString()!);
    }

    private async Task<string> BookAsync((string Service, string Customer) booking, string startUtc, bool notify = false)
    {
        var created = await PostAsync("/api/v1/manage/appointments", new
        {
            branchId = _branch,
            brandCustomerId = booking.Customer,
            channel = "Phone",
            startUtc,
            items = new[] { new { serviceId = booking.Service, staffId = _staff } },
            notifyCustomer = notify,
        });
        created.Status.ShouldBe(201, created.Body.ToString());
        return created.Body.GetProperty("appointment").GetProperty("id").GetString()!;
    }

    private Task<ManageApi.Response> PostAsync(string path, object body) => _api.SendAsync(HttpMethod.Post, path, body, _owner, Key());

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };

    private static object Week() => new
    {
        days = Enumerable.Range(1, 7).Select(d => new { dayOfWeek = d, intervals = new[] { new { start = "09:00", end = "19:00" } } }).ToArray(),
    };

    [GeneratedRegex(@"\{[^}]+\}", RegexOptions.None, 1000)]
    private static partial Regex RouteParameter();
}
