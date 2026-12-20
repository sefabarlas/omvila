using System.Security.Claims;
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
using Omvila.Modules.Tenancy.Features.PublicImages;
using Omvila.Modules.Tenancy.Features.Staff;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.StaffPhoto;

/// <summary>
/// Personel fotoğrafı (T-160; sözleşme manageUploadStaffPhoto, manageDeleteStaffPhoto, publicGetStaffPhoto). Kurallar marka
/// logosuyla aynı (T-159): yeniden kodlama, her yüklemede yeni dosya kimliği, herkese açık ve değişmez adres. Yeni yüklemede
/// eski dosya silinmez, kaldırmada silinir. Yetki: staff.manage (şube yöneticisi kendi şubelerindeki personel) veya çağıranın
/// kendi personel kaydı (ürün sahibi kararı); ikisi de değilse 404 (kiracı içinde varlık sızdırılmaz).
/// </summary>
internal static class StaffPhotoEndpoints
{
    // Kural: T-160 (2): PNG/JPG, ≤ 2 MB, iki kenar ≥ 400 px, uzun kenar ≤ 1024 px.
    internal static readonly PublicImageFiles Photos = new(
        "staff-photos",
        "photo",
        new ImageLimits(PlatformDefaults.StaffPhotoMaxBytes, PlatformDefaults.StaffPhotoMinSidePixels, PlatformDefaults.StaffPhotoMaxSidePixels));

    public static void Map(IEndpointRouteBuilder app)
    {
        // İzin uç düzeyinde değil, kayıtta denetlenir (staff.manage veya kendi kaydı; FindEditableAsync). Oturum yine zorunlu.
        var manage = app.MapApiGroup("/api/v1/manage/staff", Audiences.Manage);
        manage.MapPut("/{staffId:guid}/photo", UploadAsync).WithName("manageUploadStaffPhoto")
            .RequireAuthenticated(Audiences.Manage).RequireIfMatch().WithMetadata(Photos.BodyLimit);
        manage.MapDelete("/{staffId:guid}/photo", DeleteAsync).WithName("manageDeleteStaffPhoto")
            .RequireAuthenticated(Audiences.Manage).RequireIfMatch();

        // Fotoğraf rezervasyon sayfasında ve uygulamalarda üyeliksiz gösterilir (ürün kuralı 7); adres tahmin edilemez.
        app.MapApiGroup("/api/v1/public/staff-photos")
            .MapGet("/{fileName}", (string fileName, HttpContext http, IFileStorage files, CancellationToken ct) => Photos.ServeAsync(fileName, http, files, ct))
            .WithName("publicGetStaffPhoto").AllowAnonymous();
    }

    private static async Task<IResult> UploadAsync(
        Guid staffId,
        HttpContext http,
        ITenantContext tenant,
        TenancyDbContext db,
        StaffReader reader,
        IPermissionResolver permissions,
        IFileStorage files,
        IIdGenerator ids,
        IOptions<FileStorageOptions> options,
        CancellationToken ct)
    {
        var staff = await FindEditableAsync(tenant.RequireBrandId(), staffId, http.User, db, reader, permissions, ct);
        if (staff is null)
        {
            return Error.NotFound().ToProblem();
        }

        if (!db.MatchesVersion(staff, staff.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var image = await Photos.ReadAsync(http, ct);
        if (!image.IsSuccess)
        {
            return image.Error.ToProblem();
        }

        staff.SetPhoto(await Photos.SaveAsync(image.Value, files, ids.New(), options.Value, ct));
        await db.SaveChangesAsync(ct);
        return VersionedResults.Versioned(http, staff.Version, await reader.DetailAsync(staff, http.User, ct));
    }

    private static async Task<IResult> DeleteAsync(
        Guid staffId,
        HttpContext http,
        ITenantContext tenant,
        TenancyDbContext db,
        StaffReader reader,
        IPermissionResolver permissions,
        IFileStorage files,
        CancellationToken ct)
    {
        var staff = await FindEditableAsync(tenant.RequireBrandId(), staffId, http.User, db, reader, permissions, ct);
        if (staff is null)
        {
            return Error.NotFound().ToProblem();
        }

        if (!db.MatchesVersion(staff, staff.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var previous = staff.RemovePhoto();
        await db.SaveChangesAsync(ct);
        await Photos.DeleteAsync(previous, files, ct);
        return VersionedResults.Versioned(http, staff.Version, await reader.DetailAsync(staff, http.User, ct));
    }

    /// <summary>
    /// Fotoğrafı değiştirilebilecek personel (izlenen): çağıranın kendi kaydı (jetondaki staff_id) veya staff.manage ile şube
    /// kapsamındaki personel (StaffReader.FindAsync, diğer personel uçlarıyla aynı). Değilse veya markada yoksa null (404).
    /// </summary>
    private static async Task<Domain.Staff?> FindEditableAsync(
        Guid brandId, Guid staffId, ClaimsPrincipal user, TenancyDbContext db, StaffReader reader, IPermissionResolver permissions, CancellationToken ct)
    {
        if (Guid.TryParse(user.FindFirst(OmvilaClaims.StaffId)?.Value, out var own) && own == staffId)
        {
            return await db.Staff.SingleOrDefaultAsync(s => s.Id == staffId && s.BrandId == brandId, ct);
        }

        var role = user.FindFirst(OmvilaClaims.Role)?.Value;
        return role is not null && permissions.Resolve(role, Permissions.Staff.Manage) is not null
            ? await reader.FindAsync(brandId, staffId, user, track: true, ct)
            : null;
    }
}
