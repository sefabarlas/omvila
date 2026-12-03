using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.AspNetCore.Routing;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Idempotency;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.LaunchNotifications;

/// <summary>
/// "Yakında yayında" sayfasının "Haber al" formu (publicCreateLaunchNotification, T-153). Aynı adres ikinci kez gelirse yine 204
/// döner, satır eklenmez (adresin kayıtlı olup olmadığı dışarı sızmaz; ilk onay kaydı korunur). Onay anı, metin sürümü ve istek IP'si
/// onayın ispatı için saklanır. Adres ve IP günlüğe yazılmaz.
/// </summary>
internal static class LaunchNotificationEndpoints
{
    public const string RateLimitPolicy = "public-launch-ip";

    public static void Map(IEndpointRouteBuilder app) =>
        // Üyeliksiz: açılış öncesi tanıtım sitesinden herkes kayıt bırakabilir; kötüye kullanım IP başına saatlik sınırla kesilir.
        app.MapApiGroup("/api/v1/public/launch-notifications")
            .MapPost(string.Empty, CreateAsync)
            .WithName("publicCreateLaunchNotification")
            .AllowAnonymous()
            .RequireIdempotencyKey()
            .RequireRateLimiting(RateLimitPolicy);

    /// <summary>IP başına sınır (LaunchNotificationMaxPerIpPerHour); 429 yanıtını Identity'deki ortak OnRejected yazar.</summary>
    public static IServiceCollection AddLaunchNotificationRateLimiting(this IServiceCollection services) =>
        services.AddRateLimiter(options => options.AddPolicy(RateLimitPolicy, http =>
        {
            var limit = http.RequestServices.GetRequiredService<IOptions<PlatformOptions>>().Value.LaunchNotificationMaxPerIpPerHour;
            return RateLimitPartition.GetFixedWindowLimiter(
                http.Connection.RemoteIpAddress?.ToString() ?? "unknown",
                _ => new FixedWindowRateLimiterOptions { PermitLimit = limit, Window = TimeSpan.FromHours(1), QueueLimit = 0 });
        }));

    private static async Task<IResult> CreateAsync(
        LaunchNotificationCreateBody? body, HttpContext http, PlatformDbContext db, IIdGenerator ids, IClock clock, CancellationToken ct)
    {
        var email = LaunchNotification.Normalize(body?.Email);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        if (LaunchNotification.ValidateEmail(email) is { } emailError)
        {
            errors["email"] = [emailError];
        }

        if (LaunchNotification.ValidateConsentVersion(body?.ConsentVersion) is { } versionError)
        {
            errors["consentVersion"] = [versionError];
        }

        if (body?.Consent != true)
        {
            errors["consent"] = ["required"];
        }

        if (errors.Count > 0)
        {
            return Error.Validation(errors).ToProblem();
        }

        var ip = http.Connection.RemoteIpAddress;
        var entry = LaunchNotification.Create(
            ids.New(), email, clock.GetCurrentInstant(), body?.ConsentVersion, (ip?.IsIPv4MappedToIPv6 == true ? ip.MapToIPv4() : ip)?.ToString());
        await db.Database.ExecuteSqlAsync($"""
            INSERT INTO platform.launch_notifications (id, email, consented_utc, consent_version, consent_ip)
            VALUES ({entry.Id}, {entry.Email}, {entry.ConsentedUtc}, {entry.ConsentVersion}, {entry.ConsentIp})
            ON CONFLICT (email) DO NOTHING
            """, ct);
        return TypedResults.NoContent();
    }
}
