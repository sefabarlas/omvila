using System.Net.Http.Headers;
using System.Text.Json;
using Omvila.TestKit;
using SkiaSharp;

namespace Omvila.Api.IntegrationTests;

// Kural: T-160 (personel fotoğrafı), sözleşme manageUploadStaffPhoto / manageDeleteStaffPhoto / publicGetStaffPhoto,
// guvenlik-kvkk.md § Dosya yükleme (≤ 2 MB, PNG/JPG içerikten, yeniden kodlama), api-kurallari.md § Eşzamanlı düzenleme,
// roller-yetkiler.md § Kapsam kuralları (şube yöneticisi başka şubeye 404). Ürün sahibi kararı: personel kendi fotoğrafını
// değiştirir; başkasınınkine staff.manage olmadan 404.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class StaffPhotoTests(PostgresFixture db) : IAsyncLifetime
{
    private const string MertPhone = "+905382741905";
    private const string PublicPrefix = "https://api.omvila.com/api/v1/public/staff-photos/";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;
    private string _defne = null!;
    private string _mert = null!;
    private int _requests;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
        _defne = session.GetProperty("membership").GetProperty("staffId").GetString()!;
        _mert = await PostIdAsync(_token, "/api/v1/manage/staff", new
        {
            fullName = "Mert Demir",
            phone = MertPhone,
            role = "Staff",
            calendarColor = "#B4532A",
            branchIds = new[] { _merkez },
            sendInvite = true,
        });
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Upload_SetsPhotoUrl_PublicGetServesReencodedImage_Immutable()
    {
        var etag = await ETagAsync(_mert);

        var result = await UploadAsync(_mert, Image(800, 1600, SKEncodedImageFormat.Jpeg), "foto.jpg", etag);

        result.Status.ShouldBe(200, result.Text);
        result.Json.GetProperty("id").GetString().ShouldBe(_mert);
        var photoUrl = result.Json.GetProperty("photoUrl").GetString()!;
        photoUrl.ShouldStartWith(PublicPrefix);
        photoUrl.ShouldMatch("[0-9a-f]{32}\\.jpg$");
        var newETag = result.Header("ETag");
        newETag.ShouldBe($"W/\"{result.Json.GetProperty("version").GetString()}\"");
        string.Equals(newETag, etag, StringComparison.Ordinal).ShouldBeFalse();
        (await _api.GetAsync($"/api/v1/manage/staff/{_mert}", _token)).Body.GetProperty("photoUrl").GetString().ShouldBe(photoUrl);

        var file = await PublicGetAsync(photoUrl);
        file.Status.ShouldBe(200);
        file.ContentType.ShouldBe("image/jpeg");
        file.Header("Cache-Control").ShouldBe("public, max-age=31536000, immutable");
        file.Header("X-Content-Type-Options").ShouldBe("nosniff");
        using var decoded = SKBitmap.Decode(file.Body);
        decoded.Width.ShouldBe(512);
        decoded.Height.ShouldBe(1024);
    }

    [Fact]
    public async Task UploadedPhoto_AppearsInPanelStaffList_AndBookingPageStaff()
    {
        var categoryId = await PostIdAsync(_token, "/api/v1/manage/service-categories", new { name = "Saç" });
        await PostIdAsync(_token, "/api/v1/manage/services", new
        {
            categoryId,
            name = "Saç kesimi",
            durationMinutes = 45,
            price = new { amountMinor = 45000, currency = "TRY" },
            priceDisplay = "Fixed",
            deposit = new { mode = "Inherit" },
            isOnlineBookable = true,
            staffIds = new[] { _defne, _mert },
        });
        var uploaded = await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", await ETagAsync(_mert));
        var photoUrl = uploaded.Json.GetProperty("photoUrl").GetString()!;

        var list = await _api.GetAsync("/api/v1/manage/staff", _token);
        var items = list.Body.GetProperty("items").EnumerateArray().ToList();
        PhotoOf(items, "id", _mert).ShouldBe(photoUrl);
        PhotoOf(items, "id", _defne).ShouldBeNull();

        var catalog = await _api.SendAsync(HttpMethod.Get, $"/api/v1/public/branches/{_merkez}/catalog", null);
        catalog.Status.ShouldBe(200, catalog.Body.ToString());
        var staff = catalog.Body.GetProperty("staff").EnumerateArray().ToList();
        PhotoOf(staff, "id", _mert).ShouldBe(photoUrl);
        PhotoOf(staff, "id", _defne).ShouldBeNull();
    }

    [Fact]
    public async Task Upload_NewUploadGetsNewAddress_OldFileStays()
    {
        var first = await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", await ETagAsync(_mert));
        var firstUrl = first.Json.GetProperty("photoUrl").GetString()!;

        var second = await UploadAsync(_mert, Image(500, 400, SKEncodedImageFormat.Jpeg), "foto.png", first.Header("ETag"));

        second.Status.ShouldBe(200);
        var secondUrl = second.Json.GetProperty("photoUrl").GetString()!;
        secondUrl.ShouldEndWith(".jpg");
        string.Equals(secondUrl, firstUrl, StringComparison.Ordinal).ShouldBeFalse();
        (await PublicGetAsync(firstUrl)).Status.ShouldBe(200, "T-160 (2): eski dosya hemen silinmez");
    }

    [Fact]
    public async Task Upload_ValidationCodes()
    {
        var etag = await ETagAsync(_mert);
        var path = PhotoPath(_mert);

        Error(await _api.SendRawAsync(HttpMethod.Put, path, new MultipartFormDataContent(), _token, IfMatch(etag))).ShouldBe("required");
        Error(await UploadAsync(_mert, [0x89, .. "PNG\r\n\u001a\n"u8, .. new byte[(2 * 1024 * 1024) + 1]], "foto.png", etag)).ShouldBe("too_large");
        Error(await _api.SendRawAsync(HttpMethod.Put, path, ManageApi.OversizedForm(6 * 1024 * 1024), _token, IfMatch(etag))).ShouldBe("too_large", "gövde sınırı formdan önce");
        Error(await UploadAsync(_mert, [.. "GIF89a"u8, .. new byte[64]], "foto.png", etag)).ShouldBe("invalid_format");
        Error(await UploadAsync(_mert, Image(399, 400, SKEncodedImageFormat.Jpeg), "foto.jpg", etag)).ShouldBe("too_small");
        var staff = (await _api.GetAsync($"/api/v1/manage/staff/{_mert}", _token)).Body;
        (staff.TryGetProperty("photoUrl", out var photo) && photo.ValueKind != JsonValueKind.Null).ShouldBeFalse("hatalı yükleme fotoğraf yazmaz");
    }

    [Fact]
    public async Task Upload_StaleIfMatch_Returns412_WithoutIfMatch_Returns428()
    {
        var etag = await ETagAsync(_mert);
        (await _api.WriteAsync(HttpMethod.Patch, $"/api/v1/manage/staff/{_mert}", new { title = "Kuaför" }, _token, etag)).Status.ShouldBe(200);

        (await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", etag)).Status.ShouldBe(412);
        (await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", ifMatch: null)).Status.ShouldBe(428);
        (await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, _token, IfMatch(etag))).Status.ShouldBe(412);
        (await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, _token)).Status.ShouldBe(428);
    }

    [Fact]
    public async Task StaffRole_OthersPhotoIsNotFound_OwnPhotoIsAllowed()
    {
        var mert = (await _api.SignInAsync(MertPhone)).Body.GetProperty("accessToken").GetString()!;
        var defneETag = await ETagAsync(_defne);

        (await UploadAsync(_defne, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", defneETag, mert)).Status.ShouldBe(404, "başkasının fotoğrafı");
        (await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_defne), null, mert, IfMatch(defneETag))).Status.ShouldBe(404);

        var own = await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", await ETagAsync(_mert), mert);
        own.Status.ShouldBe(200, own.Text);
        own.Json.GetProperty("photoUrl").GetString()!.ShouldStartWith(PublicPrefix);
        var removed = await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, mert, IfMatch(own.Header("ETag")));
        removed.Status.ShouldBe(200, removed.Text);
        (removed.Json.TryGetProperty("photoUrl", out var cleared) && cleared.ValueKind != JsonValueKind.Null).ShouldBeFalse();
    }

    [Fact]
    public async Task BranchManager_OtherBranchStaffIsNotFound_OwnBranchStaffIsAllowed()
    {
        var kadikoy = await PostIdAsync(_token, "/api/v1/manage/branches", new { name = "Kadıköy", addressLine = "Cad. 1", district = "Kadıköy", city = "İstanbul" });
        var can = await PostIdAsync(_token, "/api/v1/manage/staff",
            new { fullName = "Can Yücel", role = "Staff", calendarColor = "#2F5D8A", branchIds = new[] { kadikoy }, sendInvite = false });
        var manager = await _api.AddMemberAndSignInAsync(_token, "+905383333333", "BranchManager", kadikoy);
        var mertETag = await ETagAsync(_mert);

        (await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", mertETag, manager)).Status.ShouldBe(404);
        (await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, manager, IfMatch(mertETag))).Status.ShouldBe(404);
        (await UploadAsync(can, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", await ETagAsync(can), manager)).Status.ShouldBe(200);
    }

    [Fact]
    public async Task AnotherBrandsStaff_IsNotFound()
    {
        var kaan = await _api.SignupAsync("+905330000001", "Berber Kaan");
        var etag = await ETagAsync(_mert);

        (await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", etag, kaan)).Status.ShouldBe(404);
        (await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, kaan, IfMatch(etag))).Status.ShouldBe(404);
        (await UploadAsync("0193a8f0-0000-7000-8000-0000000000ff", Image(400, 400, SKEncodedImageFormat.Png), "foto.png", etag)).Status.ShouldBe(404);
    }

    [Fact]
    public async Task Delete_ClearsPhotoUrl_RemovesFile_IsIdempotent()
    {
        var uploaded = await UploadAsync(_mert, Image(400, 400, SKEncodedImageFormat.Png), "foto.png", await ETagAsync(_mert));
        var photoUrl = uploaded.Json.GetProperty("photoUrl").GetString()!;

        var deleted = await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, _token, IfMatch(uploaded.Header("ETag")));

        deleted.Status.ShouldBe(200);
        (deleted.Json.TryGetProperty("photoUrl", out var cleared) && cleared.ValueKind != JsonValueKind.Null).ShouldBeFalse();
        (await PublicGetAsync(photoUrl)).Status.ShouldBe(404);
        var again = await _api.SendRawAsync(HttpMethod.Delete, PhotoPath(_mert), null, _token, IfMatch(deleted.Header("ETag")));
        again.Status.ShouldBe(200, "fotoğraf yoksa da 200");
    }

    [Theory]
    [InlineData("0193A8F0000070008000000000000001.png")]
    [InlineData("0193a8f0000070008000000000000001.gif")]
    [InlineData("..%2F..%2Fappsettings.json")]
    [InlineData("0193a8f0000070008000000000000001.jpg.jpg")]
    [InlineData("0193a8f0000070008000000000000001.jpg")]
    public async Task PublicGet_BadOrUnknownName_Returns404(string fileName)
    {
        (await PublicGetAsync(PublicPrefix + fileName)).Status.ShouldBe(404);
    }

    private static string PhotoPath(string staffId) => $"/api/v1/manage/staff/{staffId}/photo";

    private static string? PhotoOf(List<JsonElement> items, string idProperty, string id)
    {
        var item = items.Single(i => string.Equals(i.GetProperty(idProperty).GetString(), id, StringComparison.Ordinal));
        return item.TryGetProperty("photoUrl", out var photo) && photo.ValueKind != JsonValueKind.Null ? photo.GetString() : null;
    }

    private async Task<string?> ETagAsync(string staffId) => (await _api.GetAsync($"/api/v1/manage/staff/{staffId}", _token)).ETag;

    private Task<ManageApi.RawResponse> UploadAsync(string staffId, byte[] bytes, string fileName, string? ifMatch, string? token = null)
    {
        var form = new MultipartFormDataContent();
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        form.Add(content, "photo", fileName);
        return _api.SendRawAsync(HttpMethod.Put, PhotoPath(staffId), form, token ?? _token, IfMatch(ifMatch));
    }

    private Task<ManageApi.RawResponse> PublicGetAsync(string url) =>
        _api.SendRawAsync(HttpMethod.Get, new Uri(url).PathAndQuery, null, token: null);

    private async Task<string> PostIdAsync(string token, string path, object body)
    {
        var result = await _api.SendAsync(HttpMethod.Post, path, body, token,
            new Dictionary<string, string>(StringComparer.Ordinal) { ["Idempotency-Key"] = $"0193a8f0-0000-7000-8000-{++_requests:D12}" });
        result.Status.ShouldBe(201, $"{path}: {result.Body}");
        return result.Body.GetProperty("id").GetString()!;
    }

    private static string Error(ManageApi.RawResponse response)
    {
        response.Status.ShouldBe(400);
        response.Json.GetProperty("code").GetString().ShouldBe("validation_failed");
        return response.Json.GetProperty("errors").GetProperty("photo")[0].GetString()!;
    }

    private static Dictionary<string, string>? IfMatch(string? etag) =>
        etag is null ? null : new(StringComparer.Ordinal) { ["If-Match"] = etag };

    private static byte[] Image(int width, int height, SKEncodedImageFormat format)
    {
        using var bitmap = new SKBitmap(width, height);
        bitmap.Erase(new SKColor(180, 60, 40));
        using var data = bitmap.Encode(format, 90);
        return data.ToArray();
    }
}
