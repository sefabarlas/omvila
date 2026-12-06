using System.Net.Http.Headers;
using Omvila.TestKit;
using SkiaSharp;

namespace Omvila.Api.IntegrationTests;

// Kural: T-159 Profilim (sözleşme manageGetMyProfile, manageUpdateMyProfile): kendi personel kaydı (jetondaki staff_id), izin
// gerekmez, kayıt yoksa 404; ad T-130 kurallarıyla personel kaydına ve kullanıcıya yazılır; unvan yalnız staff.manage (yoksa 403);
// If-Match personel kaydının sürümü (api-kurallari.md § Eşzamanlı düzenleme).
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class MyProfileTests(PostgresFixture db) : IAsyncLifetime
{
    private const string ProfilePath = "/api/v1/manage/me/profile";
    private const string OwnerPhone = "+905324187705";
    private const string MertPhone = "+905382741905";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _owner = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _mert = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _owner = await _api.SignupAsync(OwnerPhone, "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _owner)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        var created = await _api.SendAsync(HttpMethod.Post, "/api/v1/manage/staff", new
        {
            fullName = "Mert Demir",
            phone = MertPhone,
            role = "Staff",
            title = "Berber",
            calendarColor = "#B4532A",
            branchIds = new[] { _merkez },
            sendInvite = true,
        }, _owner, Key());
        created.Status.ShouldBe(201, created.Body.ToString());
        _mert = created.Body.GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Get_Owner_ReturnsOwnRecord_CanEditTitle()
    {
        var profile = await _api.GetAsync(ProfilePath, _owner);

        profile.Status.ShouldBe(200, profile.Body.ToString());
        profile.Body.GetProperty("staffId").GetString().ShouldBe(_defne);
        profile.Body.GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
        profile.Body.GetProperty("phone").GetString().ShouldBe(OwnerPhone);
        profile.Body.GetProperty("canEditTitle").GetBoolean().ShouldBeTrue();
        profile.ETag.ShouldBe($"W/\"{profile.Body.GetProperty("version").GetString()}\"");
        profile.ETag.ShouldBe((await _api.GetAsync($"/api/v1/manage/staff/{_defne}", _owner)).ETag, "sürüm personel kaydınındır");
    }

    [Fact]
    public async Task Get_StaffRole_ReturnsOwnRecord_CannotEditTitle()
    {
        var mert = await SignInMertAsync();

        var profile = await _api.GetAsync(ProfilePath, mert);

        profile.Status.ShouldBe(200, profile.Body.ToString());
        profile.Body.GetProperty("staffId").GetString().ShouldBe(_mert);
        profile.Body.GetProperty("fullName").GetString().ShouldBe("Mert Demir");
        profile.Body.GetProperty("title").GetString().ShouldBe("Berber");
        profile.Body.GetProperty("phone").GetString().ShouldBe(MertPhone);
        profile.Body.GetProperty("canEditTitle").GetBoolean().ShouldBeFalse();
    }

    [Fact]
    public async Task UserWithoutStaffRecord_IsNotFound()
    {
        var member = await _api.AddMemberAndSignInAsync(_owner, "+905383333333", "BranchManager", _merkez);

        (await _api.GetAsync(ProfilePath, member)).Status.ShouldBe(404);
        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Deniz Kara" }, member, "W/\"1\"")).Status.ShouldBe(404);
    }

    [Fact]
    public async Task Patch_FullName_WritesStaffAndUser_SessionShowsIt()
    {
        var mert = await SignInMertAsync();
        var etag = (await _api.GetAsync(ProfilePath, mert)).ETag;

        var updated = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "  Mert   Demirci " }, mert, etag);

        updated.Status.ShouldBe(200, updated.Body.ToString());
        updated.Body.GetProperty("fullName").GetString().ShouldBe("Mert Demirci");
        updated.Body.GetProperty("title").GetString().ShouldBe("Berber", "gönderilmeyen alan değişmez");
        string.Equals(updated.ETag, etag, StringComparison.Ordinal).ShouldBeFalse();
        (await _api.GetAsync($"/api/v1/manage/staff/{_mert}", _owner)).Body.GetProperty("fullName").GetString().ShouldBe("Mert Demirci");
        (await _api.GetAsync("/api/v1/manage/session", mert)).Body.GetProperty("user").GetProperty("fullName").GetString().ShouldBe("Mert Demirci");
    }

    [Theory]
    [InlineData("", "required")]
    [InlineData("A", "too_short")]
    [InlineData("Mert 2", "invalid_format")]
    public async Task Patch_InvalidFullName_IsValidationError_NothingChanges(string fullName, string code)
    {
        var etag = (await _api.GetAsync(ProfilePath, _owner)).ETag;

        var result = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName }, _owner, etag);

        result.Status.ShouldBe(400, result.Body.ToString());
        result.Body.GetProperty("errors").GetProperty("fullName")[0].GetString().ShouldBe(code);
        (await _api.GetAsync(ProfilePath, _owner)).Body.GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
        (await _api.GetAsync("/api/v1/manage/session", _owner)).Body.GetProperty("user").GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
    }

    [Fact]
    public async Task Patch_Title_StaffRoleIsForbidden_OwnerIsAllowed()
    {
        var mert = await SignInMertAsync();
        var mertETag = (await _api.GetAsync(ProfilePath, mert)).ETag;

        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = "Usta" }, mert, mertETag)).Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Mert Demir", title = (string?)null }, mert, mertETag)).Status.ShouldBe(403);
        (await _api.GetAsync(ProfilePath, mert)).Body.GetProperty("title").GetString().ShouldBe("Berber");

        var owner = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = "Kurucu · kuaför" }, _owner, (await _api.GetAsync(ProfilePath, _owner)).ETag);
        owner.Status.ShouldBe(200, owner.Body.ToString());
        owner.Body.GetProperty("title").GetString().ShouldBe("Kurucu · kuaför");
        owner.Body.GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
        var tooLong = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = new string('a', 61) }, _owner, owner.ETag);
        tooLong.Status.ShouldBe(400);
        tooLong.Body.GetProperty("errors").GetProperty("title")[0].GetString().ShouldBe("too_long");
    }

    [Theory]
    [InlineData("Berber")]
    [InlineData("  Berber ")]
    public async Task Patch_StaffRole_UnchangedTitle_IsIgnored_NameIsSaved(string title)
    {
        var mert = await SignInMertAsync();
        var etag = (await _api.GetAsync(ProfilePath, mert)).ETag;

        // Üretilmiş Dart istemcisi title'ı her zaman gönderir (T-113 (3)); değişmeyen unvan 403 değildir.
        var updated = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Mert Demirci", title }, mert, etag);

        updated.Status.ShouldBe(200, updated.Body.ToString());
        updated.Body.GetProperty("fullName").GetString().ShouldBe("Mert Demirci");
        updated.Body.GetProperty("title").GetString().ShouldBe("Berber");
    }

    [Fact]
    public async Task Patch_StaffRole_WithoutTitle_NullOrEmptyTitleIsUnchanged()
    {
        await _api.WriteAsync(HttpMethod.Patch, $"/api/v1/manage/staff/{_mert}", new { title = (string?)null }, _owner,
            (await _api.GetAsync($"/api/v1/manage/staff/{_mert}", _owner)).ETag);
        var mert = await SignInMertAsync();
        var etag = (await _api.GetAsync(ProfilePath, mert)).ETag;

        var withNull = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Mert Demirci", title = (string?)null }, mert, etag);
        withNull.Status.ShouldBe(200, withNull.Body.ToString());
        var withEmpty = await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = " " }, mert, withNull.ETag);
        withEmpty.Status.ShouldBe(200, withEmpty.Body.ToString());
        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = "Usta" }, mert, withEmpty.ETag)).Status.ShouldBe(403);
    }

    [Fact]
    public async Task Patch_StaleIfMatch_Returns412_WithoutIfMatch_Returns428()
    {
        var etag = (await _api.GetAsync(ProfilePath, _owner)).ETag;
        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { title = "Kuaför" }, _owner, etag)).Status.ShouldBe(200);

        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Defne Kaya" }, _owner, etag)).Status.ShouldBe(412);
        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Defne Kaya" }, _owner, ifMatch: null)).Status.ShouldBe(428);
    }

    [Fact]
    public async Task AnotherBrand_SeesOnlyItsOwnRecord_AndCannotChangeOthers()
    {
        var kaan = await _api.SignupAsync("+905330000001", "Berber Kaan");
        var kaanStaff = (await _api.GetAsync("/api/v1/manage/session", kaan)).Body.GetProperty("membership").GetProperty("staffId").GetString()!;

        var profile = await _api.GetAsync(ProfilePath, kaan);
        profile.Status.ShouldBe(200);
        profile.Body.GetProperty("staffId").GetString().ShouldBe(kaanStaff);
        profile.Body.GetRawText().ShouldNotContain(_defne);
        profile.Body.GetRawText().ShouldNotContain(OwnerPhone);

        (await _api.WriteAsync(HttpMethod.Patch, ProfilePath, new { fullName = "Kaan Er" }, kaan, profile.ETag)).Status.ShouldBe(200);
        (await _api.GetAsync(ProfilePath, _owner)).Body.GetProperty("fullName").GetString().ShouldBe("Defne Kaya");
    }

    [Fact]
    public async Task OwnPhotoUpload_ShowsInProfile_WithProfileVersion()
    {
        var mert = await SignInMertAsync();
        var etag = (await _api.GetAsync(ProfilePath, mert)).ETag;
        var form = new MultipartFormDataContent();
        var content = new ByteArrayContent(Image(400, 400));
        content.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        form.Add(content, "photo", "foto.png");

        var uploaded = await _api.SendRawAsync(HttpMethod.Put, $"/api/v1/manage/staff/{_mert}/photo", form, mert,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["If-Match"] = etag! });

        uploaded.Status.ShouldBe(200, uploaded.Text);
        var profile = await _api.GetAsync(ProfilePath, mert);
        profile.Body.GetProperty("photoUrl").GetString().ShouldBe(uploaded.Json.GetProperty("photoUrl").GetString());
        profile.ETag.ShouldBe(uploaded.Header("ETag"));
    }

    private async Task<string> SignInMertAsync() => (await _api.SignInAsync(MertPhone)).Body.GetProperty("accessToken").GetString()!;

    private Dictionary<string, string> Key() =>
        new(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" };

    private static byte[] Image(int width, int height)
    {
        using var bitmap = new SKBitmap(width, height);
        bitmap.Erase(new SKColor(180, 60, 40));
        using var data = bitmap.Encode(SKEncodedImageFormat.Png, 90);
        return data.ToArray();
    }
}
