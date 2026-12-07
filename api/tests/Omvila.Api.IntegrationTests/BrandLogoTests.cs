using System.Net.Http.Headers;
using System.Text.Json;
using Omvila.TestKit;
using SkiaSharp;

namespace Omvila.Api.IntegrationTests;

// Kural: T-159 (marka logosu), sözleşme manageUploadBrandLogo / manageDeleteBrandLogo / publicGetBrandLogo,
// guvenlik-kvkk.md § Dosya yükleme (≤ 2 MB, PNG/JPG içerikten, yeniden kodlama), api-kurallari.md § Eşzamanlı düzenleme.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class BrandLogoTests(PostgresFixture db) : IAsyncLifetime
{
    private const string LogoPath = "/api/v1/manage/brand/logo";
    private const string PublicPrefix = "https://api.omvila.com/api/v1/public/brand-logos/";

    private OmvilaApiFactory _factory = null!;
    private ManageApi _api = null!;
    private string _token = null!;
    private string _merkez = null!;

    public async ValueTask InitializeAsync()
    {
        await ManageApi.ResetAsync(db);
        _factory = new OmvilaApiFactory(db);
        _api = new ManageApi(_factory, db);
        _token = await _api.SignupAsync("+905324187705", "Kuaför Defne");
        var session = (await _api.GetAsync("/api/v1/manage/session", _token)).Body;
        _merkez = session.GetProperty("branches")[0].GetProperty("id").GetString()!;
    }

    public async ValueTask DisposeAsync() => await _factory.DisposeAsync();

    [Fact]
    public async Task Upload_SetsLogoUrl_PublicGetServesReencodedImage_Immutable()
    {
        var etag = await ETagAsync();

        var result = await UploadAsync(Image(1600, 800, SKEncodedImageFormat.Png), "logo.png", etag);

        result.Status.ShouldBe(200);
        var logoUrl = result.Json.GetProperty("logoUrl").GetString()!;
        logoUrl.ShouldStartWith(PublicPrefix);
        logoUrl.ShouldMatch("[0-9a-f]{32}\\.png$");
        var newETag = result.Header("ETag");
        newETag.ShouldBe($"W/\"{result.Json.GetProperty("version").GetString()}\"");
        string.Equals(newETag, etag, StringComparison.Ordinal).ShouldBeFalse();
        (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("logoUrl").GetString().ShouldBe(logoUrl);

        var file = await PublicGetAsync(logoUrl);
        file.Status.ShouldBe(200);
        file.ContentType.ShouldBe("image/png");
        file.Header("Cache-Control").ShouldBe("public, max-age=31536000, immutable");
        file.Header("X-Content-Type-Options").ShouldBe("nosniff");
        using var decoded = SKBitmap.Decode(file.Body);
        decoded.Width.ShouldBe(1024);
        decoded.Height.ShouldBe(512);
    }

    [Fact]
    public async Task Upload_JpegNamedPng_IsDetectedFromContent_NewUploadGetsNewAddress_OldFileStays()
    {
        var first = await UploadAsync(Image(400, 400, SKEncodedImageFormat.Png), "logo.png", await ETagAsync());
        var firstUrl = first.Json.GetProperty("logoUrl").GetString()!;

        var second = await UploadAsync(Image(500, 400, SKEncodedImageFormat.Jpeg), "logo.png", first.Header("ETag"));

        second.Status.ShouldBe(200);
        var secondUrl = second.Json.GetProperty("logoUrl").GetString()!;
        secondUrl.ShouldEndWith(".jpg");
        string.Equals(secondUrl, firstUrl, StringComparison.Ordinal).ShouldBeFalse();
        (await PublicGetAsync(secondUrl)).ContentType.ShouldBe("image/jpeg");
        (await PublicGetAsync(firstUrl)).Status.ShouldBe(200, "T-159 (3): eski dosya hemen silinmez");
    }

    [Fact]
    public async Task Upload_ValidationCodes()
    {
        var etag = await ETagAsync();

        Error(await _api.SendRawAsync(HttpMethod.Put, LogoPath, new MultipartFormDataContent(), _token, IfMatch(etag))).ShouldBe("required");
        Error(await UploadAsync([0x89, .. "PNG\r\n\u001a\n"u8, .. new byte[(2 * 1024 * 1024) + 1]], "logo.png", etag)).ShouldBe("too_large");
        Error(await _api.SendRawAsync(HttpMethod.Put, LogoPath, ManageApi.OversizedForm(6 * 1024 * 1024), _token, IfMatch(etag))).ShouldBe("too_large", "gövde sınırı formdan önce");
        Error(await UploadAsync([.. "GIF89a"u8, .. new byte[64]], "logo.png", etag)).ShouldBe("invalid_format");
        Error(await UploadAsync(Image(400, 399, SKEncodedImageFormat.Png), "logo.png", etag)).ShouldBe("too_small");
        var brand = (await _api.GetAsync("/api/v1/manage/brand", _token)).Body;
        (brand.TryGetProperty("logoUrl", out var logo) && logo.ValueKind != JsonValueKind.Null).ShouldBeFalse("hatalı yükleme logo yazmaz");
    }

    [Fact]
    public async Task Upload_StaleIfMatch_Returns412_WithoutIfMatch_Returns428()
    {
        var etag = await ETagAsync();
        (await _api.WriteAsync(HttpMethod.Patch, "/api/v1/manage/brand", new { name = "Kuaför Defne Kaya" }, _token, etag)).Status.ShouldBe(200);

        (await UploadAsync(Image(400, 400, SKEncodedImageFormat.Png), "logo.png", etag)).Status.ShouldBe(412);
        (await UploadAsync(Image(400, 400, SKEncodedImageFormat.Png), "logo.png", ifMatch: null)).Status.ShouldBe(428);
        (await _api.SendRawAsync(HttpMethod.Delete, LogoPath, null, _token, IfMatch(etag))).Status.ShouldBe(412);
    }

    [Fact]
    public async Task StaffRole_IsForbidden()
    {
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);
        var etag = (await _api.GetAsync("/api/v1/manage/brand", staff)).ETag;

        (await UploadAsync(Image(400, 400, SKEncodedImageFormat.Png), "logo.png", etag, staff)).Status.ShouldBe(403);
        (await _api.SendRawAsync(HttpMethod.Delete, LogoPath, null, staff, IfMatch(etag))).Status.ShouldBe(403);
    }

    [Fact]
    public async Task Delete_ClearsLogoUrl_RemovesFile_IsIdempotent()
    {
        var uploaded = await UploadAsync(Image(400, 400, SKEncodedImageFormat.Png), "logo.png", await ETagAsync());
        var logoUrl = uploaded.Json.GetProperty("logoUrl").GetString()!;

        var deleted = await _api.SendRawAsync(HttpMethod.Delete, LogoPath, null, _token, IfMatch(uploaded.Header("ETag")));

        deleted.Status.ShouldBe(200);
        (deleted.Json.TryGetProperty("logoUrl", out var cleared) && cleared.ValueKind != JsonValueKind.Null).ShouldBeFalse();
        (await PublicGetAsync(logoUrl)).Status.ShouldBe(404);
        var again = await _api.SendRawAsync(HttpMethod.Delete, LogoPath, null, _token, IfMatch(deleted.Header("ETag")));
        again.Status.ShouldBe(200, "logo yoksa da 200");
    }

    [Theory]
    [InlineData("0193A8F0000070008000000000000001.png")]
    [InlineData("0193a8f0000070008000000000000001.gif")]
    [InlineData("..%2F..%2Fappsettings.json")]
    [InlineData("0193a8f0000070008000000000000001.png.png")]
    [InlineData("0193a8f0000070008000000000000001.png")]
    public async Task PublicGet_BadOrUnknownName_Returns404(string fileName)
    {
        (await PublicGetAsync(PublicPrefix + fileName)).Status.ShouldBe(404);
    }

    private async Task<string?> ETagAsync() => (await _api.GetAsync("/api/v1/manage/brand", _token)).ETag;

    private Task<ManageApi.RawResponse> UploadAsync(byte[] bytes, string fileName, string? ifMatch, string? token = null)
    {
        var form = new MultipartFormDataContent();
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue("image/png");
        form.Add(content, "logo", fileName);
        return _api.SendRawAsync(HttpMethod.Put, LogoPath, form, token ?? _token, IfMatch(ifMatch));
    }

    private Task<ManageApi.RawResponse> PublicGetAsync(string url) =>
        _api.SendRawAsync(HttpMethod.Get, new Uri(url).PathAndQuery, null, token: null);

    private static string Error(ManageApi.RawResponse response)
    {
        response.Status.ShouldBe(400);
        response.Json.GetProperty("code").GetString().ShouldBe("validation_failed");
        return response.Json.GetProperty("errors").GetProperty("logo")[0].GetString()!;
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
