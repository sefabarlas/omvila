using System.Net.Http.Headers;
using System.Text.Json;
using Omvila.SharedKernel;
using Omvila.TestKit;
using SkiaSharp;

namespace Omvila.Api.IntegrationTests;

// Kural: T-165 (salon galerisi), sözleşme manageAddBrandGalleryPhoto / manageReorderBrandGallery / manageDeleteBrandGalleryPhoto /
// publicGetGalleryPhoto / publicGetBrand.gallery, sureler-ve-ayarlar.md GalleryMaxPhotos, guvenlik-kvkk.md § Dosya yükleme.
[Trait("Category", "Integration")]
[Collection(PostgresTests.Name)]
public sealed class BrandGalleryTests(PostgresFixture db) : IAsyncLifetime
{
    private const string GalleryPath = "/api/v1/manage/brand/gallery";
    private const string PublicPrefix = "https://api.omvila.com/api/v1/public/gallery-photos/";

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
    public async Task NewBrand_HasEmptyGallery()
    {
        var brand = (await _api.GetAsync("/api/v1/manage/brand", _token)).Body;

        brand.GetProperty("gallery").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task Add_AppendsPhoto_PublicGetServesReencodedImage_Immutable_PublicBrandListsGallery()
    {
        var etag = await ETagAsync();

        var first = await AddAsync(Image(1600, 1200, SKEncodedImageFormat.Jpeg), etag);
        var second = await AddAsync(Image(800, 600, SKEncodedImageFormat.Png), first.Header("ETag"));

        second.Status.ShouldBe(200);
        var gallery = second.Json.GetProperty("gallery");
        gallery.GetArrayLength().ShouldBe(2);
        var url = gallery[0].GetProperty("url").GetString()!;
        url.ShouldStartWith(PublicPrefix);
        url.ShouldEndWith($"{Guid.Parse(gallery[0].GetProperty("id").GetString()!):N}.jpg");
        gallery[1].GetProperty("url").GetString()!.ShouldEndWith(".png");
        second.Header("ETag").ShouldBe($"W/\"{second.Json.GetProperty("version").GetString()}\"");

        var file = await PublicGetAsync(url);
        file.Status.ShouldBe(200);
        file.ContentType.ShouldBe("image/jpeg");
        file.Header("Cache-Control").ShouldBe("public, max-age=31536000, immutable");
        using var decoded = SKBitmap.Decode(file.Body);
        decoded.Width.ShouldBe(1024);
        decoded.Height.ShouldBe(768);

        var slug = second.Json.GetProperty("slug").GetString()!;
        var publicBrand = await _api.SendRawAsync(HttpMethod.Get, $"/api/v1/public/brands/{slug}", null, token: null);
        publicBrand.Json.GetProperty("gallery").EnumerateArray().Select(p => p.GetProperty("url").GetString())
            .ShouldBe(gallery.EnumerateArray().Select(p => p.GetProperty("url").GetString()));
    }

    [Fact]
    public async Task Add_ValidationCodes_WriteNothing()
    {
        var etag = await ETagAsync();

        Error(await _api.SendRawAsync(HttpMethod.Post, GalleryPath, new MultipartFormDataContent(), _token, IfMatch(etag))).ShouldBe("required");
        Error(await AddAsync([0x89, .. "PNG\r\n\u001a\n"u8, .. new byte[(2 * 1024 * 1024) + 1]], etag)).ShouldBe("too_large");
        Error(await _api.SendRawAsync(HttpMethod.Post, GalleryPath, ManageApi.OversizedForm(6 * 1024 * 1024), _token, IfMatch(etag))).ShouldBe("too_large", "gövde sınırı formdan önce");
        Error(await AddAsync([.. "GIF89a"u8, .. new byte[64]], etag)).ShouldBe("invalid_format");
        Error(await AddAsync(Image(533, 399, SKEncodedImageFormat.Jpeg), etag)).ShouldBe("too_small");
        (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("gallery").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task Add_WhenGalleryIsFull_ReturnsLimitReached()
    {
        var etag = await ETagAsync();
        for (var i = 0; i < PlatformDefaults.GalleryMaxPhotos; i++)
        {
            var added = await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), etag);
            added.Status.ShouldBe(200);
            etag = added.Header("ETag");
        }

        Error(await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), etag)).ShouldBe("limit_reached");
        (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("gallery").GetArrayLength().ShouldBe(PlatformDefaults.GalleryMaxPhotos);
    }

    [Fact]
    public async Task Reorder_AppliesOrder_InvalidListIs400()
    {
        var (ids, etag) = await AddThreeAsync();

        var reordered = await _api.WriteAsync(HttpMethod.Put, GalleryPath + "/order", new { photoIds = new[] { ids[2], ids[0], ids[1] } }, _token, etag);

        reordered.Status.ShouldBe(200);
        reordered.Body.GetProperty("gallery").EnumerateArray().Select(p => p.GetProperty("id").GetString()).ShouldBe([ids[2], ids[0], ids[1]]);
        (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("gallery")[0].GetProperty("id").GetString().ShouldBe(ids[2]);

        var invalid = await _api.WriteAsync(HttpMethod.Put, GalleryPath + "/order", new { photoIds = new[] { ids[0], ids[1] } }, _token, reordered.ETag);
        invalid.Status.ShouldBe(400);
        invalid.Body.GetProperty("errors").GetProperty("photoIds")[0].GetString().ShouldBe("invalid");
    }

    [Fact]
    public async Task Delete_RemovesPhotoAndFile_UnknownIs404()
    {
        var (ids, etag) = await AddThreeAsync();
        var url = (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("gallery")[1].GetProperty("url").GetString()!;

        var deleted = await _api.SendRawAsync(HttpMethod.Delete, $"{GalleryPath}/{ids[1]}", null, _token, IfMatch(etag));

        deleted.Status.ShouldBe(200);
        deleted.Json.GetProperty("gallery").EnumerateArray().Select(p => p.GetProperty("id").GetString()).ShouldBe([ids[0], ids[2]]);
        (await PublicGetAsync(url)).Status.ShouldBe(404);
        (await _api.SendRawAsync(HttpMethod.Delete, $"{GalleryPath}/{ids[1]}", null, _token, IfMatch(deleted.Header("ETag")))).Status.ShouldBe(404);
    }

    [Fact]
    public async Task StaleIfMatch_Returns412_WithoutIfMatch_Returns428()
    {
        var (ids, etag) = await AddThreeAsync();
        (await _api.WriteAsync(HttpMethod.Patch, "/api/v1/manage/brand", new { name = "Kuaför Defne Kaya" }, _token, etag)).Status.ShouldBe(200);

        (await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), etag)).Status.ShouldBe(412);
        (await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), ifMatch: null)).Status.ShouldBe(428);
        (await _api.WriteAsync(HttpMethod.Put, GalleryPath + "/order", new { photoIds = ids }, _token, etag)).Status.ShouldBe(412);
        (await _api.SendRawAsync(HttpMethod.Delete, $"{GalleryPath}/{ids[0]}", null, _token, IfMatch(etag))).Status.ShouldBe(412);
    }

    [Fact]
    public async Task StaffRole_IsForbidden()
    {
        var (ids, _) = await AddThreeAsync();
        var staff = await _api.AddMemberAndSignInAsync(_token, "+905382741905", "Staff", _merkez);
        var etag = (await _api.GetAsync("/api/v1/manage/brand", staff)).ETag;

        (await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), etag, staff)).Status.ShouldBe(403);
        (await _api.WriteAsync(HttpMethod.Put, GalleryPath + "/order", new { photoIds = ids }, staff, etag)).Status.ShouldBe(403);
        (await _api.SendRawAsync(HttpMethod.Delete, $"{GalleryPath}/{ids[0]}", null, staff, IfMatch(etag))).Status.ShouldBe(403);
    }

    [Fact]
    public async Task OtherBrandsPhoto_IsNotFound()
    {
        var (ids, _) = await AddThreeAsync();
        var other = await _api.SignupAsync("+905332228810", "Berber Kemal");
        var etag = (await _api.GetAsync("/api/v1/manage/brand", other)).ETag;

        (await _api.SendRawAsync(HttpMethod.Delete, $"{GalleryPath}/{ids[0]}", null, other, IfMatch(etag))).Status.ShouldBe(404);
        (await _api.GetAsync("/api/v1/manage/brand", _token)).Body.GetProperty("gallery").GetArrayLength().ShouldBe(3);
    }

    [Theory]
    [InlineData("0193A8F0000070008000000000000001.jpg")]
    [InlineData("..%2F..%2Fappsettings.json")]
    [InlineData("0193a8f0000070008000000000000001.jpg")]
    public async Task PublicGet_BadOrUnknownName_Returns404(string fileName)
    {
        (await PublicGetAsync(PublicPrefix + fileName)).Status.ShouldBe(404);
    }

    private async Task<(string[] Ids, string? ETag)> AddThreeAsync()
    {
        var etag = await ETagAsync();
        ManageApi.RawResponse last = null!;
        for (var i = 0; i < 3; i++)
        {
            last = await AddAsync(Image(400, 400, SKEncodedImageFormat.Jpeg), etag);
            last.Status.ShouldBe(200);
            etag = last.Header("ETag");
        }

        return ([.. last.Json.GetProperty("gallery").EnumerateArray().Select(p => p.GetProperty("id").GetString()!)], etag);
    }

    private async Task<string?> ETagAsync() => (await _api.GetAsync("/api/v1/manage/brand", _token)).ETag;

    private Task<ManageApi.RawResponse> AddAsync(byte[] bytes, string? ifMatch, string? token = null)
    {
        var form = new MultipartFormDataContent();
        var content = new ByteArrayContent(bytes);
        content.Headers.ContentType = new MediaTypeHeaderValue("image/jpeg");
        form.Add(content, "photo", "galeri.jpg");
        return _api.SendRawAsync(HttpMethod.Post, GalleryPath, form, token ?? _token, IfMatch(ifMatch));
    }

    private Task<ManageApi.RawResponse> PublicGetAsync(string url) =>
        _api.SendRawAsync(HttpMethod.Get, new Uri(url).PathAndQuery, null, token: null);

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
        bitmap.Erase(new SKColor(20, 133, 122));
        using var data = bitmap.Encode(format, 90);
        return data.ToArray();
    }
}
