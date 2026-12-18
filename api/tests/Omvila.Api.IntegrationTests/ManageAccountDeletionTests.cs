using Omvila.TestKit;

namespace Omvila.Api.IntegrationTests;

// Kural: R1 (magaza-yayini.md § 8; T-179), sözleşme manageRequestAccountDeletionOtp ve manageDeleteAccount: sahip olmayan kullanıcı
// kendi hesabını doğrulama koduyla siler; üyelik kapanır, oturumlar ve cihazlar silinir, giriş kaydı anonimleşir, personel kaydı salonda
// kalır. Sahip bu uçla silemez (409 last_owner_required).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class ManageAccountDeletionTests(PostgresFixture db) : IAsyncLifetime
{
    private const string OtpPath = "/api/v1/manage/me/account/deletion/otp";
    private const string DeletePath = "/api/v1/manage/me/account/deletion";
    private const string OwnerPhone = "+905324187706";
    private const string MertPhone = "+905382741906";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _mertStaffId = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        var merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/staff", new
        {
            fullName = "Mert Demir",
            phone = MertPhone,
            role = "Staff",
            title = "Berber",
            calendarColor = "#B4532A",
            branchIds = new[] { merkez },
            sendInvite = false,
        }, _owner, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        _mertStaffId = created.Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Staff_DeletesOwnAccount_WithCode_MembershipClosed_SignInDataErased_StaffRecordStays()
    {
        var mert = await SignInAsync(MertPhone);
        var userId = await _api.ScalarAsync<Guid>($"SELECT id FROM identity.users WHERE phone_e164 = '{MertPhone}'");
        (await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/devices", new { platform = "iOS", pushToken = "fcm-token-staff-0123456789-abcdefgh", appVersion = "1.0.0" }, mert))
            .Status.ShouldBe(200);

        _factory.Clock.Advance(NodaTime.Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, OtpPath, null, mert);
        otp.Status.ShouldBe(202, otp.Body.ToString());
        otp.Body.GetProperty("phoneMasked").GetString().ShouldBe("0538 *** ** 06");
        (await _api.ScalarAsync<string>("SELECT purpose FROM identity.otp_challenges ORDER BY created_utc DESC LIMIT 1")).ShouldBe("AccountDeletion");
        var otpId = otp.Body.GetProperty("otpId").GetGuid();

        (await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId, code = "000000" }, mert)).Status.ShouldBe(422);
        (await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId, code = "12ab" }, mert)).Status.ShouldBe(400);
        (await MembershipStatusAsync(userId)).ShouldBe("Active");

        var deleted = await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId, code = await LatestCodeAsync() }, mert);

        deleted.Status.ShouldBe(200, deleted.Body.ToString());
        deleted.Body.GetProperty("deletedUtc").GetString().ShouldNotBeNullOrEmpty();
        (await MembershipStatusAsync(userId)).ShouldBe("Disabled");
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM identity.users WHERE phone_e164 = '{MertPhone}'")).ShouldBe(0, "numara serbest kalır");
        (await _api.ScalarAsync<bool>($"SELECT full_name IS NULL AND NOT is_active FROM identity.users WHERE id = '{userId}'")).ShouldBeTrue();
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM identity.refresh_tokens WHERE user_id = '{userId}' AND revoked_utc IS NULL")).ShouldBe(0);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM notifications.devices WHERE owner_id = '{userId}'")).ShouldBe(0);
        (await _api.ScalarAsync<long>($"SELECT count(*) FROM platform.audit_logs WHERE action = 'Delete' AND entity_type = 'UserMembership'")).ShouldBe(1);
        (await _api.GetAsync("/api/v1/manage/session", mert)).Status.ShouldBe(401);

        var staff = await _api.GetAsync($"/api/v1/manage/staff/{_mertStaffId}", _owner);
        staff.Status.ShouldBe(200, "personel kaydı salonda kalır");
        staff.Body.GetProperty("fullName").GetString().ShouldBe("Mert Demir");

        var again = await _api.SignInAsync(MertPhone);
        again.Body.GetProperty("result").GetString().ShouldBe("SignupRequired", "eski üyelik bulunmaz");
    }

    [Fact]
    public async Task Owner_CannotDeleteAccount_LastOwnerRequired()
    {
        _factory.Clock.Advance(NodaTime.Duration.FromMinutes(2));
        var otp = await _api.SendAsync(HttpMethod.Post, OtpPath, null, _owner);
        otp.Status.ShouldBe(202, otp.Body.ToString());

        var result = await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId = otp.Body.GetProperty("otpId").GetGuid(), code = await LatestCodeAsync() }, _owner);

        result.Status.ShouldBe(409, result.Body.ToString());
        result.Body.GetProperty("code").GetString().ShouldBe("last_owner_required");
        (await _api.GetAsync("/api/v1/manage/session", _owner)).Status.ShouldBe(200);
    }

    [Fact]
    public async Task CodeSentToAnotherNumber_DoesNotDelete()
    {
        var mert = await SignInAsync(MertPhone);
        _factory.Clock.Advance(NodaTime.Duration.FromMinutes(2));
        var ownerOtp = await _api.SendAsync(HttpMethod.Post, OtpPath, null, _owner);
        var ownerCode = await LatestCodeAsync();

        var result = await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId = ownerOtp.Body.GetProperty("otpId").GetGuid(), code = ownerCode }, mert);

        result.Status.ShouldBe(422, result.Body.ToString());
        (await _api.GetAsync("/api/v1/manage/session", mert)).Status.ShouldBe(200);
    }

    [Fact]
    public async Task WithoutSession_Returns401()
    {
        (await _api.SendAsync(HttpMethod.Post, OtpPath, null)).Status.ShouldBe(401);
        (await _api.SendAsync(HttpMethod.Post, DeletePath, new { otpId = Guid.Empty, code = "123456" })).Status.ShouldBe(401);
    }

    private async Task<string> SignInAsync(string phone) => (await _api.SignInAsync(phone)).Body.GetProperty("accessToken").GetString()!;

    private Task<string> MembershipStatusAsync(Guid userId) =>
        _api.ScalarAsync<string>($"SELECT status FROM identity.user_memberships WHERE user_id = '{userId}'");

    private Task<string> LatestCodeAsync() => _api.ScalarAsync<string>(
        "SELECT payload->>'kod' FROM notifications.notification_outbox WHERE event_code = 'otp.code' ORDER BY created_utc DESC, id DESC LIMIT 1");

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };
}
