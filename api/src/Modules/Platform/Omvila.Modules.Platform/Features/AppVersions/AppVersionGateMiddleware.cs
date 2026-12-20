using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Platform.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>
/// Mobil sürüm denetimi (api-kurallari.md § Mobil sürüm denetimi, T-183). X-App-Version ve X-App-Platform gelen /manage, /me ve /public isteğinde
/// sürüm, yüzeyin uygulamasının (Business / Customer) en düşük sürümünden eskiyse istek işlenmeden 426 app_update_required döner
/// (meta.minimumVersion, meta.storeUrl). Başlıksız (web) veya ayrıştırılamayan başlıklı istek denetlenmez; publicGetAppVersionPolicy muaftır.
/// Oturum açıldıktan sonra çalışır (UseOmvilaDbSession); transaction'sız uçlara (sağlık, dev sayfası) dokunmaz.
/// </summary>
internal sealed class AppVersionGateMiddleware(RequestDelegate next)
{
    public const string VersionHeader = "X-App-Version";

    public const string PlatformHeader = "X-App-Platform";

    public async Task InvokeAsync(HttpContext context, IDbSession session, AppVersionGateCache cache, IOptions<PlatformOptions> options)
    {
        if (!session.IsActive
            || context.GetEndpoint()?.Metadata.GetMetadata<AppVersionGateExemption>() is not null
            || AppVersionPolicy.AppForPath(context.Request.Path.Value ?? string.Empty) is not { } app
            || !AppVersionPolicy.TryParsePlatform(context.Request.Headers[PlatformHeader].ToString(), out var platform)
            || !AppVersion.TryParseInstalled(context.Request.Headers[VersionHeader].ToString(), out var installed))
        {
            await next(context);
            return;
        }

        var book = context.RequestServices.GetRequiredService<AppVersionPolicyBook>();
        var minimum = await cache.GetMinimumAsync(app, platform, book, context.RequestAborted);
        if (!AppVersionPolicy.Blocks(minimum, installed))
        {
            await next(context);
            return;
        }

        var meta = new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["minimumVersion"] = minimum.ToString(),
            ["storeUrl"] = options.Value.AppVersions.For(app, platform).StoreUrl,
        };
        await Error.UpgradeRequired(meta).ToProblem().ExecuteAsync(context);
    }
}
