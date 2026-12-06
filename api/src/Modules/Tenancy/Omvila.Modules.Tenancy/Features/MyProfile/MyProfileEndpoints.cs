using System.Globalization;
using System.Security.Claims;
using System.Text.Json;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Tenancy.Domain;
using Omvila.Modules.Tenancy.Features.Brand;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.MyProfile;

/// <summary>
/// Profilim (T-160; sözleşme manageGetMyProfile, manageUpdateMyProfile): oturumdaki kullanıcının bu markadaki personel kaydı
/// (jetondaki staff_id). İzin gerekmez; kaydı yoksa 404. Ad kayıttaki kurallarla (T-130) hem personel kaydına hem kullanıcıya
/// yazılır; unvanı yalnız staff.manage değiştirir (yoksa 403; aynı unvanın gönderilmesi yok sayılır); telefon giriş numarasıdır, değişmez. Sürüm personel kaydınındır.
/// </summary>
internal static class MyProfileEndpoints
{
    private const int TitleMaxLength = 60;

    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/me/profile", Audiences.Manage);
        group.MapGet(string.Empty, GetAsync).WithName("manageGetMyProfile").RequireAuthenticated(Audiences.Manage);
        group.MapPatch(string.Empty, UpdateAsync).WithName("manageUpdateMyProfile").RequireAuthenticated(Audiences.Manage).RequireIfMatch();
    }

    private static async Task<IResult> GetAsync(
        HttpContext http, ITenantContext tenant, TenancyDbContext db, IUserProfiles users, IPermissionResolver permissions, CancellationToken ct)
    {
        var staff = await FindOwnAsync(tenant.RequireBrandId(), http.User, db, track: false, ct);
        return staff is null ? Error.NotFound().ToProblem() : await RespondAsync(http, staff, users, permissions, ct);
    }

    private static async Task<IResult> UpdateAsync(
        JsonElement body,
        HttpContext http,
        ITenantContext tenant,
        TenancyDbContext db,
        IUserProfiles users,
        IPermissionResolver permissions,
        CancellationToken ct)
    {
        var staff = await FindOwnAsync(tenant.RequireBrandId(), http.User, db, track: true, ct);
        if (staff is null)
        {
            return Error.NotFound().ToProblem();
        }

        if (!db.MatchesVersion(staff, staff.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var input = new JsonBody(body);

        // Unvan: manageUpdateStaff ile aynı okuma (kırpılır, boş/null temizler, en fazla 60).
        var title = input.String("title", staff.Title);
        if (input.Has("title") && !CanEditTitle(http.User, permissions))
        {
            // Üretilmiş istemci (Dart, T-113 (3)) title'ı her zaman gönderir: değişmeyen unvan yok sayılır, yalnız değiştirmek 403.
            if (!string.Equals(title, Normalize(staff.Title), StringComparison.Ordinal))
            {
                return Error.Forbidden().ToProblem();
            }

            title = staff.Title;
        }

        if (title?.Length > TitleMaxLength)
        {
            input.Errors["title"] = ["too_long"];
        }

        var fullName = ReadFullName(input, staff.FullName, users);
        if (!input.IsObject)
        {
            input.Errors["body"] = ["invalid_format"];
        }

        if (input.Errors.Count > 0)
        {
            return Error.Validation(input.Errors).ToProblem();
        }

        staff.Update(new StaffProfile(
            fullName, staff.DisplayName, title, staff.Bio, staff.CalendarColor, staff.ServiceCommissionPercent, staff.SaleCommissionPercent,
            staff.IsBookableOnline, staff.IsActive));
        db.Entry(staff).State = EntityState.Modified;
        await db.SaveChangesAsync(ct);
        if (input.Has("fullName"))
        {
            await users.RenameAsync(UserOf(http.User), fullName, ct);
        }

        return await RespondAsync(http, staff, users, permissions, ct);
    }

    private static async Task<IResult> RespondAsync(
        HttpContext http, Domain.Staff staff, IUserProfiles users, IPermissionResolver permissions, CancellationToken ct)
    {
        var phone = await users.GetPhoneAsync(UserOf(http.User), ct);
        if (phone is null)
        {
            return Error.NotFound().ToProblem();
        }

        return VersionedResults.Versioned(http, staff.Version, new MyProfileResponse(
            staff.Id, staff.FullName, staff.Title, staff.PhotoUrl, phone, CanEditTitle(http.User, permissions),
            staff.Version.ToString(CultureInfo.InvariantCulture)));
    }

    // Kendi kaydı: jetondaki staff_id bu markada olmalı; jetonda yoksa (personel kaydı olmayan kullanıcı) 404.
    private static async Task<Domain.Staff?> FindOwnAsync(Guid brandId, ClaimsPrincipal user, TenancyDbContext db, bool track, CancellationToken ct)
    {
        if (!Guid.TryParse(user.FindFirst(OmvilaClaims.StaffId)?.Value, out var staffId))
        {
            return null;
        }

        var query = track ? db.Staff : db.Staff.AsNoTracking();
        return await query.SingleOrDefaultAsync(s => s.Id == staffId && s.BrandId == brandId, ct);
    }

    // Ad: kayıttaki kurallar (T-130, Identity PersonName); gelmediyse mevcut ad.
    private static string ReadFullName(JsonBody input, string current, IUserProfiles users)
    {
        if (!input.Has("fullName"))
        {
            return current;
        }

        var raw = input.Raw("fullName");
        var fullName = current;
        var error = raw.ValueKind is JsonValueKind.String or JsonValueKind.Null
            ? users.ValidateFullName(raw.ValueKind == JsonValueKind.String ? raw.GetString() : null, out fullName)
            : "invalid_format";
        if (error is not null)
        {
            input.Errors["fullName"] = [error];
        }

        return fullName;
    }

    // JsonBody.String ile aynı biçim: kırpılır, boş metin null.
    private static string? Normalize(string? title) => string.IsNullOrWhiteSpace(title) ? null : title.Trim();

    private static bool CanEditTitle(ClaimsPrincipal user, IPermissionResolver permissions) =>
        user.FindFirst(OmvilaClaims.Role)?.Value is { } role && permissions.Resolve(role, Permissions.Staff.Manage) is not null;

    private static Guid UserOf(ClaimsPrincipal user) => Guid.Parse(user.FindFirst(OmvilaClaims.Subject)!.Value, CultureInfo.InvariantCulture);
}
