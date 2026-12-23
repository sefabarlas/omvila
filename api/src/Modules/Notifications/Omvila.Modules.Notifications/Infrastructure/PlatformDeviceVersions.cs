using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Infrastructure;

/// <summary><see cref="IPlatformDeviceVersions"/>: platform bağlamında bütün markaların ve müşterilerin cihazları görünür (RLS is_platform).</summary>
internal sealed class PlatformDeviceVersions(NotificationsDbContext db, ITenantContext tenant) : IPlatformDeviceVersions
{
    public async Task<int> CountOlderThanAsync(
        string app, string platform, int major, int minor, int patch, Instant seenSinceUtc, CancellationToken ct)
    {
        RequirePlatformScope();

        // Kural: sözleşme AppVersion (üç sayı, karşılaştırma sayısal). Biçime uymayan sürüm (geliştirme derlemesi, eski kayıt) dizi dönüşümüne
        // girmez: CASE önce biçimi denetler, NULL karşılaştırması satırı dışarıda bırakır. "+derleme" eki varsa atılır.
        return await db.Database.SqlQuery<int>($$"""
            SELECT count(*)::int AS "Value"
            FROM notifications.devices
            WHERE app = {{app}} AND platform = {{platform}} AND is_active AND last_seen_utc >= {{seenSinceUtc}}
              AND (CASE WHEN split_part(app_version, '+', 1) ~ '^[0-9]{1,4}\.[0-9]{1,4}\.[0-9]{1,4}$'
                        THEN string_to_array(split_part(app_version, '+', 1), '.')::int[] END) < ARRAY[{{major}}, {{minor}}, {{patch}}]
            """).SingleAsync(ct);
    }

    public async Task<IReadOnlyList<PlatformBrandDevice>> ListBrandDevicesAsync(Guid brandId, Instant seenSinceUtc, CancellationToken ct)
    {
        RequirePlatformScope();
        return await db.Devices.AsNoTracking()
            .Where(d => d.BrandId == brandId && d.IsActive && d.LastSeenUtc >= seenSinceUtc)
            .OrderByDescending(d => d.LastSeenUtc).ThenBy(d => d.Id)
            .Select(d => new PlatformBrandDevice(d.OwnerId, d.Platform.ToString(), d.AppVersion, d.LastSeenUtc))
            .ToListAsync(ct);
    }

    private void RequirePlatformScope()
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }
    }
}
