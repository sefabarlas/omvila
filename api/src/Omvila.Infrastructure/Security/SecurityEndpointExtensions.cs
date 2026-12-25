using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;

namespace Omvila.Infrastructure.Security;

public static class SecurityEndpointExtensions
{
    /// <summary>Uç bir izin ister (roller-yetkiler.md § Uygulama kuralları 1). Yoksa 403.</summary>
    public static RouteHandlerBuilder RequirePermission(this RouteHandlerBuilder builder, string permission) =>
        builder
            .WithMetadata(new PermissionMetadata(permission))
            .RequireAuthorization(policy => policy.AddRequirements(new PermissionRequirement(permission)))
            .ProducesProblem(StatusCodes.Status403Forbidden);

    /// <summary>
    /// Uç marka askıdayken de açıktır (T-189). Yalnız api-kurallari.md § Askıdaki marka listesindeki uçlarda kullanılır; rol ve izin
    /// kuralları değişmez.
    /// </summary>
    public static RouteHandlerBuilder AllowWhileSuspended(this RouteHandlerBuilder builder) =>
        builder.WithMetadata(new AllowedWhileSuspendedMetadata());

    /// <summary>
    /// Admin ucu bir platform izni ister (roller-yetkiler.md § Platform rolleri; jetondaki platform_role). Yoksa 403. Uç
    /// "/api/v1/admin" grubunda (aud=admin) eşlenir; izin metadata'sı işaretsiz uç denetiminde (EndpointAudit) sayılır.
    /// </summary>
    public static RouteHandlerBuilder RequireAdminPermission(this RouteHandlerBuilder builder, string permission) =>
        builder
            .WithMetadata(new PermissionMetadata(permission))
            .RequireAuthorization(policy => policy.AddRequirements(new AdminPermissionRequirement(permission)))
            .ProducesProblem(StatusCodes.Status403Forbidden);

    /// <summary>
    /// Uç yalnız verilen yüzeylerin geçerli oturumunu ister, izin istemez (ör. çıkış). Birden çok yüzey verilirse (ör. rezervasyon
    /// jetonu veya müşteri uygulaması jetonu; sözleşmede iki security seçeneği) uç her birini kabul eder. Her şema kendi aud değeriyle doğrular; jeton yalnız birinde geçer.
    /// </summary>
    public static RouteHandlerBuilder RequireAuthenticated(this RouteHandlerBuilder builder, string audience, params string[] otherAudiences)
    {
        ArgumentNullException.ThrowIfNull(otherAudiences);
        var schemes = string.Join(',', [audience, .. otherAudiences]);
        return builder
            .WithMetadata(new AuthenticatedOnlyMetadata(schemes))
            .RequireAuthorization(new AuthorizeAttribute { AuthenticationSchemes = schemes });
    }
}
