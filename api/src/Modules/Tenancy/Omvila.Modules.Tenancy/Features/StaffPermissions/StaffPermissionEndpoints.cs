using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Domain;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Tenancy.Features.ManageEndpointSupport;

namespace Omvila.Modules.Tenancy.Features.StaffPermissions;

/// <summary>
/// Ayarlar → Roller "Personele ek yetkiler" (sözleşme manageGetStaffPermissionSettings / manageUpdateStaffPermissionSettings;
/// S-07, T-162). Değerler marka ayarları satırında; sürüm o satırın xmin'idir. Değişiklik denetime yazılır. İzinlerin uygulanışı
/// Scheduling (iptal, kapora) ve Identity'dedir (oturum izin listesi).
/// </summary>
internal static class StaffPermissionEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        var group = app.MapApiGroup("/api/v1/manage/brand/staff-permissions", Audiences.Manage);
        group.MapGet(string.Empty, GetAsync).WithName("manageGetStaffPermissionSettings").RequirePermission(Permissions.Settings.Roles);
        group.MapPut(string.Empty, UpdateAsync).WithName("manageUpdateStaffPermissionSettings")
            .RequirePermission(Permissions.Settings.Roles).RequireIfMatch();
    }

    private static async Task<IResult> GetAsync(HttpContext http, ITenantContext tenant, TenancyDbContext db, CancellationToken ct)
    {
        var brandId = BrandOf(tenant);
        var settings = await db.BrandSettings.AsNoTracking().SingleAsync(s => s.BrandId == brandId, ct);
        return Versioned(http, settings.Version, Response(settings));
    }

    private static async Task<IResult> UpdateAsync(
        StaffPermissionSettingsUpdate body,
        HttpContext http,
        ITenantContext tenant,
        TenancyDbContext db,
        IAuditLog audit,
        CancellationToken ct)
    {
        var brandId = BrandOf(tenant);
        var settings = await db.BrandSettings.SingleAsync(s => s.BrandId == brandId, ct);
        if (!Matches(db, settings, settings.Version, http.GetIfMatchVersion()))
        {
            return Error.PreconditionFailed().ToProblem();
        }

        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (body?.StaffCanCancelOwnAppointments is null)
        {
            errors["staffCanCancelOwnAppointments"] = ["required"];
        }

        if (body?.StaffCanMarkDeposit is null)
        {
            errors["staffCanMarkDeposit"] = ["required"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors).ToProblem();
        }

        var previous = (settings.StaffCanCancelOwnAppointments, settings.StaffCanMarkDeposit);
        settings.ApplyStaffPermissions(body!.StaffCanCancelOwnAppointments!.Value, body.StaffCanMarkDeposit!.Value);
        db.Entry(settings).State = EntityState.Modified;
        await db.SaveChangesAsync(ct);

        var userId = Guid.TryParse(http.User.FindFirst(OmvilaClaims.Subject)?.Value, out var id) ? id : (Guid?)null;
        await audit.WriteAsync(
            new AuditEntry(
                brandId,
                AuditActorType.User,
                userId,
                AuditAction.Update,
                "StaffPermissionSettings",
                brandId,
                new Dictionary<string, object?>(StringComparer.Ordinal)
                {
                    ["previousStaffCanCancelOwnAppointments"] = previous.StaffCanCancelOwnAppointments,
                    ["staffCanCancelOwnAppointments"] = settings.StaffCanCancelOwnAppointments,
                    ["previousStaffCanMarkDeposit"] = previous.StaffCanMarkDeposit,
                    ["staffCanMarkDeposit"] = settings.StaffCanMarkDeposit,
                },
                http.Connection.RemoteIpAddress?.ToString(),
                http.Request.Headers.UserAgent.ToString() is { Length: > 0 } ua ? ua : null),
            ct);

        return Versioned(http, settings.Version, Response(settings));
    }

    private static StaffPermissionSettingsResponse Response(BrandSettings s) =>
        new(s.StaffCanCancelOwnAppointments, s.StaffCanMarkDeposit, ETagVersion.Format(s.Version));
}
