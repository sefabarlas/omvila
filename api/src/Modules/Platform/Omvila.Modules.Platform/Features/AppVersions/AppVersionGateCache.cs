using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>
/// 426 denetiminin en düşük sürümleri: her mobil istekte veritabanına gitmemek için Platform:AppVersions:CacheSeconds kadar bellekte tutulur
/// (0 = her istekte okunur). Panelde kayıt bu süreçteki önbelleği hemen boşaltır; diğer süreçler en geç bu sürede yeni değeri görür.
/// </summary>
internal sealed class AppVersionGateCache(IClock clock, IOptions<PlatformOptions> options)
{
    private Snapshot? _snapshot;

    public async ValueTask<AppVersion> GetMinimumAsync(MobileApp app, MobilePlatform platform, AppVersionPolicyBook book, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(book);
        var now = clock.GetCurrentInstant();
        var snapshot = Volatile.Read(ref _snapshot);
        if (snapshot is null || now < snapshot.LoadedUtc || now - snapshot.LoadedUtc >= Duration.FromSeconds(options.Value.AppVersions.CacheSeconds))
        {
            snapshot = new Snapshot(await book.GetMinimumsAsync(ct), now);
            Volatile.Write(ref _snapshot, snapshot);
        }

        return snapshot.Minimums[(app, platform)];
    }

    public void Invalidate() => Volatile.Write(ref _snapshot, null);

    private sealed record Snapshot(IReadOnlyDictionary<(MobileApp App, MobilePlatform Platform), AppVersion> Minimums, Instant LoadedUtc);
}
