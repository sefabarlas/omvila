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

namespace Omvila.Modules.Tenancy.Features.BrandGallery;

/// <summary>
/// Salon galerisi (T-165; sözleşme manageAddBrandGalleryPhoto, manageReorderBrandGallery, manageDeleteBrandGalleryPhoto,
/// publicGetGalleryPhoto). Galeri marka satırındadır: uçlar Brand döner, If-Match marka sürümüdür (logo ile aynı form sürümü).
/// Dosya kuralları logoyla aynı (PublicImageFiles); kaldırmada dosya kayıttan sonra, commit'ten önce silinir.
/// </summary>
internal static class BrandGalleryEndpoints
{
    private static PublicImageFiles Photos => GalleryPhotoFiles.Files;

    public static void Map(IEndpointRouteBuilder app)
    {
        var manage = app.MapApiGroup("/api/v1/manage/brand/gallery", Audiences.Manage);
        manage.MapPost("", AddAsync).WithName("manageAddBrandGalleryPhoto")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch().WithMetadata(Photos.BodyLimit);
        manage.MapPut("/order", ReorderAsync).WithName("manageReorderBrandGallery")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();
        manage.MapDelete("/{photoId:guid}", DeleteAsync).WithName("manageDeleteBrandGalleryPhoto")
            .RequirePermission(Permissions.Settings.Manage).RequireIfMatch();

        // Galeri rezervasyon sayfasındaki salon kartında üyeliksiz gösterilir (ürün kuralı 7); adres tahmin edilemez.
        app.MapApiGroup("/api/v1/public/gallery-photos")
            .MapGet("/{fileName}", (string fileName, HttpContext http, IFileStorage files, CancellationToken ct) => Photos.ServeAsync(fileName, http, files, ct))
            .WithName("publicGetGalleryPhoto").AllowAnonymous();
    }

    private static async Task<IResult> AddAsync(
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

        // Kural: sureler-ve-ayarlar.md GalleryMaxPhotos; dolu galeride dosya okunmaz ve kaydedilmez.
        if (!brand.GalleryHasRoom(PlatformDefaults.GalleryMaxPhotos))
        {
            return Error.Validation("photo", "limit_reached").ToProblem();
        }

        var image = await Photos.ReadAsync(http, ct);
        if (!image.IsSuccess)
        {
            return image.Error.ToProblem();
        }

        var id = ids.New();
        var url = await Photos.SaveAsync(image.Value, files, id, options.Value, ct);
        var added = brand.AddGalleryPhoto(id, url, PlatformDefaults.GalleryMaxPhotos);
        if (!added.IsSuccess)
        {
            await Photos.DeleteAsync(url.AbsoluteUri, files, ct);
            return added.Error.ToProblem();
        }

        await db.SaveChangesAsync(ct);
        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }

    private static async Task<IResult> ReorderAsync(
        HttpContext http, BrandGalleryOrderRequest request, ITenantContext tenant, TenancyDbContext db, CancellationToken ct)
    {
        var brand = await db.Brands.SingleAsync(b => b.Id == BrandOf(tenant), ct);
        if (!Matches(db, brand, brand.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var reordered = brand.ReorderGallery(request.PhotoIds ?? []);
        if (!reordered.IsSuccess)
        {
            return reordered.Error.ToProblem();
        }

        await db.SaveChangesAsync(ct);
        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }

    private static async Task<IResult> DeleteAsync(
        Guid photoId, HttpContext http, ITenantContext tenant, TenancyDbContext db, IFileStorage files, CancellationToken ct)
    {
        var brand = await db.Brands.SingleAsync(b => b.Id == BrandOf(tenant), ct);
        // Önce varlık: başka markanın (veya silinmiş) fotoğraf kimliği sürümden bağımsız 404'tür (ADR-0006).
        if (!brand.Gallery.Any(p => p.Id == photoId))
        {
            return Error.NotFound().ToProblem();
        }

        if (!Matches(db, brand, brand.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var previous = brand.RemoveGalleryPhoto(photoId)!;

        await db.SaveChangesAsync(ct);
        await Photos.DeleteAsync(previous, files, ct);
        return Versioned(http, brand.Version, BrandResponse.From(brand));
    }
}
