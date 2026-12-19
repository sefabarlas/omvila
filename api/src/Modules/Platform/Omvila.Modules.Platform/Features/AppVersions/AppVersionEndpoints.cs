using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.AppVersions.AppVersionViews;

namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>
/// Mobil sürüm kuralı (sözleşme public-app, admin-app-versions; T-182). Uygulama kuralı girişsiz okur; panelde görme platform.app-versions.view
/// (bütün platform rolleri), kaydetme platform.app-versions.manage (yalnız Yönetici). Her kayıt denetime yazılır (Update, AppVersionPolicy).
/// </summary>
internal static class AppVersionEndpoints
{
    public static void Map(IEndpointRouteBuilder app)
    {
        // Üyeliksiz: uygulama açılışta, girişten önce de okur; kötüye kullanım public yüzeyin IP başına sınırıyla kesilir.
        app.MapApiGroup("/api/v1/public/app-version-policies")
            .MapGet("/{app}/{platform}", GetAsync)
            .WithName("publicGetAppVersionPolicy")
            .AllowAnonymous()
            .WithMetadata(AppVersionGateExemption.Instance);

        var admin = app.MapApiGroup("/api/v1/admin", Audiences.Admin);
        admin.MapGet("/app-version-policies", ListAsync).WithName("adminListAppVersionPolicies").RequireAdminPermission(AdminPermissions.AppVersionsView);
        admin.MapPut("/app-version-policies/{app}/{platform}", UpdateAsync).WithName("adminUpdateAppVersionPolicy")
            .RequireAdminPermission(AdminPermissions.AppVersionsManage).RequireIfMatch();
        admin.MapGet("/app-version-policies/{app}/{platform}/impact", ImpactAsync).WithName("adminGetAppVersionImpact")
            .RequireAdminPermission(AdminPermissions.AppVersionsView);
    }

    private static async Task<IResult> GetAsync(
        string app, string platform, HttpContext http, AppVersionPolicyBook book, IOptions<PlatformOptions> options, CancellationToken ct)
    {
        if (Parse(app, platform) is { IsSuccess: false } invalid)
        {
            return invalid.Error.ToProblem();
        }

        var (a, p) = Parse(app, platform).Value;
        http.Response.Headers.CacheControl = $"public, max-age={options.Value.AppVersions.CacheSeconds}";
        return TypedResults.Ok(await book.GetAsync(a, p, ct));
    }

    private static async Task<IResult> ListAsync(AppVersionPolicyBook book, CancellationToken ct) =>
        TypedResults.Ok(await book.ListAsync(ct));

    private static async Task<IResult> UpdateAsync(
        string app,
        string platform,
        AdminAppVersionPolicyUpdate body,
        HttpContext http,
        AppVersionPolicyBook book,
        AppVersionGateCache cache,
        IAuditLog audit,
        CancellationToken ct)
    {
        var parsed = Parse(app, platform);
        if (!parsed.IsSuccess)
        {
            return parsed.Error.ToProblem();
        }

        var (a, p) = parsed.Value;
        var updated = await book.UpdateAsync(a, p, body, http.GetIfMatchVersion(), AdminActor.UserId(http), ct);
        if (!updated.IsSuccess)
        {
            return updated.Error.ToProblem();
        }

        var (view, version, id, changes) = updated.Value;
        await audit.WriteAsync(AdminActor.Entry(http, null, AuditAction.Update, "AppVersionPolicy", id, changes), ct);
        // Bu süreçteki 426 denetimi yeni değeri hemen görsün; yanıt bittikten sonra da boşaltılır ki commit öncesi okunan eski değer kalmasın.
        cache.Invalidate();
        http.Response.OnCompleted(() =>
        {
            cache.Invalidate();
            return Task.CompletedTask;
        });
        return VersionedResults.Versioned(http, version, view);
    }

    private static async Task<IResult> ImpactAsync(string app, string platform, string? minimumVersion, AppVersionPolicyBook book, CancellationToken ct)
    {
        var parsed = Parse(app, platform);
        if (!parsed.IsSuccess)
        {
            return parsed.Error.ToProblem();
        }

        var (a, p) = parsed.Value;
        return (await book.ImpactAsync(a, p, minimumVersion, ct)).ToHttp(r => TypedResults.Ok(r));
    }

    /// <summary>Yol değerleri sözleşmedeki adlarla birebir (büyük/küçük harf duyarlı; sayı kabul edilmez).</summary>
    private static Result<(MobileApp App, MobilePlatform Platform)> Parse(string app, string platform)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var parsedApp = Enum.GetValues<MobileApp>().Cast<MobileApp?>().FirstOrDefault(v => string.Equals(v.ToString(), app, StringComparison.Ordinal));
        if (parsedApp is null)
        {
            errors["app"] = ["invalid_format"];
        }

        if (!AppVersionPolicy.TryParsePlatform(platform, out var parsedPlatform))
        {
            errors["platform"] = ["invalid_format"];
        }

        return errors.Count > 0 ? Error.Validation(errors) : (parsedApp!.Value, parsedPlatform);
    }
}
