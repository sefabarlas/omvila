using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Files;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Tenancy.Features.Brand;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Tenancy.Features.ManageEndpointSupport;

namespace Omvila.Modules.Tenancy.Features.BrandLogo;

/// <summary>
/// Marka logosu (T-158; sözleşme manageUploadBrandLogo, manageDeleteBrandLogo, publicGetBrandLogo). Yükleme resmi yeniden
/// kodlar ve her seferinde yeni dosya kimliği üretir; logoUrl herkese açık uca gider ve yanıt değişmez kabul edilir.
/// Yeni yüklemede eski dosya silinmez (önbellekteki sayfalar kırılmasın; temizlik ayrı iş), kaldırmada silinir.
/// </summary>
internal static partial class BrandLogoEndpoints
{
    private const string Area = "brand-logos";
    private const string Field = "logo";
    private const string PublicPath = "api/v1/public/brand-logos/";

    public static void Map(IEndpointRouteBuilder app)
    {
        var manage = app.MapApiGroup("/api/v1/manage/brand", Audiences.Manage);
        manage.MapPut("/logo", UploadAsync).WithName("manageUploadBrandLogo")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();
        manage.MapDelete("/logo", DeleteAsync).WithName("manageDeleteBrandLogo")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();

        // Logo rezervasyon sayfasında, uygulamalarda ve e-postada üyeliksiz gösterilir (ürün kuralı 7); adres tahmin edilemez.
        app.MapApiGroup("/api/v1/public/brand-logos")
            .MapGet("/{fileName}", GetAsync).WithName("publicGetBrandLogo").AllowAnonymous();
    }

    // Çok parçalı form elle okunur: dosya bağlama (IFormFile parametresi) antiforgery ister; panel uçları jetonla korunur.
    private static async Task<IResult> UploadAsync(
        HttpContext http,
        ITenantContext tenant,
        TenancyDbContext db,
        IFileStorage files,
        IIdGenerator ids,
        IOptions<FileStorageOptions> options,
        CancellationToken ct)
    {
        var brand = await db.Brands.SingleAsync(b => b.Id == BrandOf(tenant), ct);
        if (!Matches(db, brand, brand.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var logo = await ReadLogoAsync(http, ct);
        if (logo is null || logo.Length == 0)
        {
            return Error.Validation(Field, "required").ToProblem();
        }

        if (logo.Length > PlatformDefaults.BrandLogoMaxBytes)
        {
            return Error.Validation(Field, "too_large").ToProblem();
        }

        byte[] bytes;
        await using (var stream = logo.OpenReadStream())
        using (var buffer = new MemoryStream((int)logo.Length))
        {
            await stream.CopyToAsync(buffer, ct);
            bytes = buffer.ToArray();
        }

        // Kural: T-158 (2): biçim içerikten, iki kenar ≥ 400 px, yeniden kodlama (meta veri atılır), uzun kenar ≤ 1024 px.
        var image = ImageReencoder.TryReencode(
            bytes, PlatformDefaults.BrandLogoMinSidePixels, PlatformDefaults.BrandLogoMaxSidePixels, out var error);
        if (image is null)
        {
            return Error.Validation(Field, error!).ToProblem();
        }

        var baseUrl = options.Value.PublicBaseUrl
            ?? throw new InvalidOperationException("Logo adresi için \"FileStorage:PublicBaseUrl\" ayarı gerekli.");
        using var content = new MemoryStream(image.Content, writable: false);
        var key = await files.SaveAsync(Area, ids.New(), image.Extension, content, ct);
        brand.SetLogo(new Uri(WithTrailingSlash(baseUrl), PublicPath + key[(Area.Length + 1)..]));
        await db.SaveChangesAsync(ct);
        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }

    private static async Task<IResult> DeleteAsync(
        HttpContext http, ITenantContext tenant, TenancyDbContext db, IFileStorage files, CancellationToken ct)
    {
        var brand = await db.Brands.SingleAsync(b => b.Id == BrandOf(tenant), ct);
        if (!Matches(db, brand, brand.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var previous = brand.RemoveLogo();
        await db.SaveChangesAsync(ct);
        var fileName = previous is null ? null : previous[(previous.LastIndexOf('/') + 1)..];
        if (fileName is not null && FileNamePattern().IsMatch(fileName))
        {
            await files.DeleteAsync($"{Area}/{fileName}", ct);
        }

        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }

    private static async Task<IResult> GetAsync(string fileName, HttpContext http, IFileStorage files, CancellationToken ct)
    {
        if (!FileNamePattern().IsMatch(fileName) || await files.OpenReadAsync($"{Area}/{fileName}", ct) is not { } stream)
        {
            return Error.NotFound().ToProblem();
        }

        // Her yükleme yeni adres üretir (T-158 (3)): içerik değişmez, uzun süre önbelleklenir.
        http.Response.Headers.CacheControl = "public, max-age=31536000, immutable";
        http.Response.Headers.XContentTypeOptions = "nosniff";
        return TypedResults.Stream(stream, fileName.EndsWith(".png", StringComparison.Ordinal) ? "image/png" : "image/jpeg");
    }

    private static async Task<IFormFile?> ReadLogoAsync(HttpContext http, CancellationToken ct)
    {
        if (!http.Request.HasFormContentType)
        {
            return null;
        }

        try
        {
            return (await http.Request.ReadFormAsync(ct)).Files.GetFile(Field);
        }
        catch (InvalidDataException)
        {
            // Boş veya bozuk çok parçalı gövde: dosya yok.
            return null;
        }
    }

    private static Uri WithTrailingSlash(Uri baseUrl) =>
        baseUrl.AbsoluteUri.EndsWith('/') ? baseUrl : new Uri(baseUrl.AbsoluteUri + "/");

    // Sözleşme publicGetBrandLogo fileName deseni (UUID v7 "N" biçimi + uzantı).
    [GeneratedRegex("^[0-9a-f]{32}\\.(png|jpg)$", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 100)]
    private static partial Regex FileNamePattern();
}
