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
using Omvila.Modules.Tenancy.Features.PublicImages;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Tenancy.Features.ManageEndpointSupport;

namespace Omvila.Modules.Tenancy.Features.BrandLogo;

/// <summary>
/// Marka logosu (T-159; sözleşme manageUploadBrandLogo, manageDeleteBrandLogo, publicGetBrandLogo). Yükleme resmi yeniden
/// kodlar ve her seferinde yeni dosya kimliği üretir; logoUrl herkese açık uca gider ve yanıt değişmez kabul edilir.
/// Yeni yüklemede eski dosya silinmez (önbellekteki sayfalar kırılmasın; temizlik ayrı iş), kaldırmada silinir.
/// </summary>
internal static class BrandLogoEndpoints
{
    // Kural: T-159 (2): PNG/JPG, ≤ 2 MB, iki kenar ≥ 400 px, uzun kenar ≤ 1024 px.
    internal static readonly PublicImageFiles Logos = new(
        "brand-logos",
        "logo",
        new ImageLimits(PlatformDefaults.BrandLogoMaxBytes, PlatformDefaults.BrandLogoMinSidePixels, PlatformDefaults.BrandLogoMaxSidePixels));

    public static void Map(IEndpointRouteBuilder app)
    {
        var manage = app.MapApiGroup("/api/v1/manage/brand", Audiences.Manage);
        manage.MapPut("/logo", UploadAsync).WithName("manageUploadBrandLogo")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch().WithMetadata(Logos.BodyLimit);
        manage.MapDelete("/logo", DeleteAsync).WithName("manageDeleteBrandLogo")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();

        // Logo rezervasyon sayfasında, uygulamalarda ve e-postada üyeliksiz gösterilir (ürün kuralı 7); adres tahmin edilemez.
        app.MapApiGroup("/api/v1/public/brand-logos")
            .MapGet("/{fileName}", (string fileName, HttpContext http, IFileStorage files, CancellationToken ct) => Logos.ServeAsync(fileName, http, files, ct))
            .WithName("publicGetBrandLogo").AllowAnonymous();
    }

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

        var image = await Logos.ReadAsync(http, ct);
        if (!image.IsSuccess)
        {
            return image.Error.ToProblem();
        }

        brand.SetLogo(await Logos.SaveAsync(image.Value, files, ids.New(), options.Value, ct));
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
        await Logos.DeleteAsync(previous, files, ct);
        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }
}
