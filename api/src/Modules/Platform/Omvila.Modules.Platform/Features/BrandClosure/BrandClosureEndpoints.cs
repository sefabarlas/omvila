using System.Security.Claims;
using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.AdminApprovals.AdminApprovalViews;

namespace Omvila.Modules.Platform.Features.BrandClosure;

/// <summary>
/// İşletmeyi kapatma talebi uçları (R1, T-179). Sahip: manageGetBrandClosureTerms, manageGetBrandClosureRequest, manageRequestBrandClosure (subscription.manage; kod
/// Identity.Contracts <see cref="IOwnAccountCodes"/> ile). Platform: adminCompleteBrandClosure, adminRejectBrandClosure
/// (platform.brands.manage, If-Match). Her yazım denetime yazılır.
/// </summary>
internal static partial class BrandClosureEndpoints
{
    private const string Entity = nameof(BrandClosureRequest);
    private const int MessageMin = 3;

    public static void Map(IEndpointRouteBuilder app)
    {
        app.MapApiGroup("/api/v1/manage/brand/closure-terms", Audiences.Manage)
            .MapGet(string.Empty, (BrandClosures closures) => TypedResults.Ok(closures.Terms()))
            .WithName("manageGetBrandClosureTerms").RequirePermission(Permissions.Subscription.Manage).AllowWhileSuspended();

        var manage = app.MapApiGroup("/api/v1/manage/brand/closure-request", Audiences.Manage);
        manage.MapGet(string.Empty, GetAsync).WithName("manageGetBrandClosureRequest").RequirePermission(Permissions.Subscription.Manage).AllowWhileSuspended();
        manage.MapPost(string.Empty, RequestAsync).WithName("manageRequestBrandClosure").RequirePermission(Permissions.Subscription.Manage).AllowWhileSuspended();

        var admin = app.MapApiGroup("/api/v1/admin/brand-closure-requests", Audiences.Admin);
        admin.MapPost("/{requestId:guid}/complete", CompleteAsync).WithName("adminCompleteBrandClosure")
            .RequireAdminPermission(AdminPermissions.BrandsManage).RequireIfMatch();
        admin.MapPost("/{requestId:guid}/reject", RejectAsync).WithName("adminRejectBrandClosure")
            .RequireAdminPermission(AdminPermissions.BrandsManage).RequireIfMatch();
    }

    private static async Task<IResult> GetAsync(ITenantContext tenant, BrandClosures closures, CancellationToken ct) =>
        await closures.GetPendingAsync(tenant.RequireBrandId(), ct) is { } pending ? TypedResults.Ok(pending) : Error.NotFound().ToProblem();

    // Kural: sözleşme manageRequestBrandClosure (kod doğrulanır, talep yazılır, denetim Create BrandClosureRequest)
    private static async Task<IResult> RequestAsync(
        AccountDeletionCode body, HttpContext http, ITenantContext tenant, IOwnAccountCodes codes, BrandClosures closures, IAuditLog audit,
        CancellationToken ct)
    {
        if (body.OtpId is not { } otpId)
        {
            return Error.Validation("otpId", "required").ToProblem();
        }

        if (body.Code is null || !SixDigits().IsMatch(body.Code))
        {
            return Error.Validation("code", "invalid_format").ToProblem();
        }

        if (!Guid.TryParse(http.User.FindFirstValue(OmvilaClaims.Subject), out var userId))
        {
            return Error.Unauthorized().ToProblem();
        }

        var verified = await codes.VerifyAsync(userId, otpId, body.Code, ct);
        if (!verified.IsSuccess)
        {
            return verified.Error.ToProblem();
        }

        var brandId = tenant.RequireBrandId();
        var created = await closures.RequestAsync(brandId, userId, ct);
        if (!created.IsSuccess)
        {
            return created.Error.ToProblem();
        }

        await audit.WriteAsync(
            new AuditEntry(
                brandId, AuditActorType.User, userId, AuditAction.Create, Entity, created.Value.Id,
                new Dictionary<string, object?>(StringComparer.Ordinal) { ["status"] = created.Value.Status },
                http.Connection.RemoteIpAddress?.ToString(), http.Request.Headers.UserAgent.ToString()),
            ct);
        return TypedResults.Created((Uri?)null, created.Value);
    }

    private static async Task<IResult> CompleteAsync(Guid requestId, HttpContext http, BrandClosures closures, IAuditLog audit, CancellationToken ct) =>
        await ResultAsync(http, audit, await closures.CompleteAsync(requestId, http.GetIfMatchVersion(), AdminActor.UserId(http), ct), ct);

    // Kural: sözleşme adminRejectBrandClosure — message zorunlu, 3–300.
    private static async Task<IResult> RejectAsync(
        Guid requestId, RejectionRequest? body, HttpContext http, BrandClosures closures, IAuditLog audit, CancellationToken ct)
    {
        var message = body?.Message?.Trim();
        if (string.IsNullOrEmpty(message))
        {
            return Error.Validation("message", "required").ToProblem();
        }

        if (message.Length is < MessageMin or > BrandClosureRequest.MessageMaxLength)
        {
            return Error.Validation("message", "out_of_range").ToProblem();
        }

        return await ResultAsync(http, audit, await closures.RejectAsync(requestId, message, http.GetIfMatchVersion(), AdminActor.UserId(http), ct), ct);
    }

    private static async Task<IResult> ResultAsync(
        HttpContext http, IAuditLog audit, Result<(BrandClosureRequest Request, AdminBrandClosureSummary Summary)> result, CancellationToken ct)
    {
        if (!result.IsSuccess)
        {
            return result.Error.ToProblem();
        }

        var (request, summary) = result.Value;
        var changes = AdminActor.Changes();
        changes["status"] = summary.Status;
        changes["subscriptionStatus"] = summary.SubscriptionStatus;
        await audit.WriteAsync(AdminActor.Entry(http, request.BrandId, AuditAction.Update, Entity, request.Id, changes), ct);
        http.Response.Headers.ETag = summary.Version;
        return TypedResults.Ok(summary);
    }

    /// <summary>Sözleşme AccountDeletionConfirm.</summary>
    private sealed record AccountDeletionCode(Guid? OtpId, string? Code);

    /// <summary>Sözleşme AdminBrandClosureRejection.</summary>
    private sealed record RejectionRequest(string? Message);

    [GeneratedRegex(@"^\d{6}$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex SixDigits();
}
