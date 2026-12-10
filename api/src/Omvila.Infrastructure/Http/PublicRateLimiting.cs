using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.RateLimiting;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Http.Cors;

namespace Omvila.Infrastructure.Http;

/// <summary>
/// Üyeliksiz public yüzeye IP başına cömert sınır (A3 bulgu 14). Genel sınır yüzeyin her isteğine uygulanır (küresel sınırlayıcı,
/// yalnız <see cref="ApiSurface.Public"/> ön eki); hesabı pahalı müsaitlik uçları ayrıca <see cref="AvailabilityPolicy"/> taşır.
/// Mobil operatörlerin ortak IP'si (CGNAT) yüzünden sınırlar bir kişinin değil bir IP'nin ihtiyacına göre seçilir. IPv6 /64 önekiyle
/// sayılır (<see cref="ClientIpPartition"/>); 429 rate_limited + Retry-After yanıtını Identity'deki ortak OnRejected yazar.
/// </summary>
public static class PublicRateLimiting
{
    public const string AvailabilityPolicy = "public-availability-ip";

    public static IServiceCollection AddPublicRateLimiting(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<PublicRateLimitOptions>()
            .Bind(configuration.GetSection(PublicRateLimitOptions.Section))
            .Validate(o => o.IsValid(), "RateLimit ayarları eksik veya geçersiz (appsettings \"RateLimit\").")
            .ValidateOnStart();
        return services.AddRateLimiter(options =>
        {
            options.GlobalLimiter = PartitionedRateLimiter.Create<HttpContext, string>(http =>
                IsPublic(http.Request.Path)
                    ? PerIpPerMinute(http, "public:", o => o.PublicMaxPerIpPerMinute)
                    : RateLimitPartition.GetNoLimiter(string.Empty));
            options.AddPolicy(AvailabilityPolicy, http => PerIpPerMinute(http, "availability:", o => o.PublicAvailabilityMaxPerIpPerMinute));
        });
    }

    private static bool IsPublic(PathString path) => path.StartsWithSegments(ApiSurface.Public.PathPrefix, StringComparison.OrdinalIgnoreCase);

    private static RateLimitPartition<string> PerIpPerMinute(HttpContext http, string prefix, Func<PublicRateLimitOptions, int> limit)
    {
        var settings = http.RequestServices.GetRequiredService<IOptions<PublicRateLimitOptions>>().Value;
        if (settings.IsExempt(http.Connection.RemoteIpAddress))
        {
            return RateLimitPartition.GetNoLimiter("exempt");
        }

        var permits = limit(settings);
        return RateLimitPartition.GetFixedWindowLimiter(
            prefix + ClientIpPartition.Key(http.Connection.RemoteIpAddress),
            _ => new FixedWindowRateLimiterOptions { PermitLimit = permits, Window = TimeSpan.FromMinutes(1), QueueLimit = 0 });
    }
}
