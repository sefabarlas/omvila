using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.AppVersions.AppVersionViews;

namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>
/// Sürüm kuralları (publicGetAppVersionPolicy, adminListAppVersionPolicies, adminUpdateAppVersionPolicy, adminGetAppVersionImpact; T-182).
/// Satır yoksa değerler Platform:AppVersions varsayılanıdır ve sürüm W/"0"'dır; ilk kayıt satırı açar. Mağaza adresi her zaman yapılandırmadan.
/// </summary>
internal sealed class AppVersionPolicyBook(
    PlatformDbContext db,
    IOptions<PlatformOptions> options,
    IPlatformDeviceVersions devices,
    IUserNameDirectory names,
    IClock clock,
    IIdGenerator ids)
{
    /// <summary>Listede satır sırası: uygulama, sonra platform.</summary>
    public static readonly IReadOnlyList<(MobileApp App, MobilePlatform Platform)> All =
    [
        (MobileApp.Customer, MobilePlatform.iOS),
        (MobileApp.Customer, MobilePlatform.Android),
        (MobileApp.Business, MobilePlatform.iOS),
        (MobileApp.Business, MobilePlatform.Android),
    ];

    private AppVersionOptions Settings => options.Value.AppVersions;

    public async Task<AppVersionPolicyView> GetAsync(MobileApp app, MobilePlatform platform, CancellationToken ct)
    {
        var row = await FindAsync(app, platform, tracking: false, ct);
        var (minimum, recommended) = Effective(row, app, platform);
        return new AppVersionPolicyView(app.ToString(), platform.ToString(), minimum.ToString(), recommended.ToString(), Settings.For(app, platform).StoreUrl);
    }

    /// <summary>426 denetiminin okuduğu en düşük sürümler (dört satır).</summary>
    public async Task<IReadOnlyDictionary<(MobileApp App, MobilePlatform Platform), AppVersion>> GetMinimumsAsync(CancellationToken ct)
    {
        var rows = await db.AppVersionPolicies.AsNoTracking().ToListAsync(ct);
        return All.ToDictionary(
            k => k,
            k => Effective(rows.SingleOrDefault(r => r.App == k.App && r.Platform == k.Platform), k.App, k.Platform).Minimum);
    }

    public async Task<AdminAppVersionPolicyList> ListAsync(CancellationToken ct)
    {
        var rows = await db.AppVersionPolicies.AsNoTracking().ToListAsync(ct);
        var people = await NamesAsync(rows, ct);
        var items = new List<AdminAppVersionPolicy>(All.Count);
        foreach (var (app, platform) in All)
        {
            items.Add(await AdminViewAsync(rows.SingleOrDefault(r => r.App == app && r.Platform == platform), app, platform, people, ct));
        }

        return new AdminAppVersionPolicyList(items, Settings.DeviceWindowDays);
    }

    /// <summary>"Sürüm kuralını düzenle": doğrula → If-Match → satırı aç veya değiştir. Denetim girdisi çağırana döner.</summary>
    public async Task<Result<(AdminAppVersionPolicy View, uint Version, Guid Id, Dictionary<string, object?> Changes)>> UpdateAsync(
        MobileApp app, MobilePlatform platform, AdminAppVersionPolicyUpdate body, uint expectedVersion, Guid userId, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(body);
        var row = await FindAsync(app, platform, tracking: true, ct);
        var (currentMinimum, currentRecommended) = Effective(row, app, platform);
        var checkedVersions = AppVersionPolicy.Check(body.MinimumVersion, body.RecommendedVersion, body.StoreAvailabilityConfirmed, currentMinimum);
        if (!checkedVersions.IsSuccess)
        {
            return checkedVersions.Error;
        }

        if (row is null ? expectedVersion != 0 : !db.MatchesVersion(row, row.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var (minimum, recommended) = checkedVersions.Value;
        if (row is null)
        {
            row = AppVersionPolicy.Create(ids.New(), app, platform, currentMinimum, currentRecommended);
            db.AppVersionPolicies.Add(row);
        }

        row.Change(minimum, recommended, userId, clock.GetCurrentInstant());
        await db.SaveChangesAsync(ct);
        var changes = new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["app"] = app.ToString(),
            ["platform"] = platform.ToString(),
            ["minimumVersion"] = new[] { currentMinimum.ToString(), minimum.ToString() },
            ["recommendedVersion"] = new[] { currentRecommended.ToString(), recommended.ToString() },
        };
        var people = await NamesAsync([row], ct);
        return (await AdminViewAsync(row, app, platform, people, ct), row.Version, row.Id, changes);
    }

    public async Task<Result<AdminAppVersionImpact>> ImpactAsync(MobileApp app, MobilePlatform platform, string? minimumVersion, CancellationToken ct)
    {
        if (!AppVersion.TryParse(minimumVersion, out var minimum))
        {
            return Error.Validation("minimumVersion", string.IsNullOrEmpty(minimumVersion) ? "required" : "invalid_format");
        }

        return new AdminAppVersionImpact(minimum.ToString(), await CountOlderAsync(app, platform, minimum, ct), Settings.DeviceWindowDays);
    }

    private async Task<AdminAppVersionPolicy> AdminViewAsync(
        AppVersionPolicy? row, MobileApp app, MobilePlatform platform, IReadOnlyDictionary<Guid, UserNameInfo> people, CancellationToken ct)
    {
        var (minimum, recommended) = Effective(row, app, platform);
        var by = row?.UpdatedByUserId is { } id && people.TryGetValue(id, out var person) ? person.FullName : null;
        return new AdminAppVersionPolicy(
            app.ToString(),
            platform.ToString(),
            minimum.ToString(),
            recommended.ToString(),
            await CountOlderAsync(app, platform, recommended, ct),
            row?.UpdatedUtc,
            by,
            ETagVersion.Format(row?.Version ?? 0));
    }

    private Task<int> CountOlderAsync(MobileApp app, MobilePlatform platform, AppVersion version, CancellationToken ct) =>
        devices.CountOlderThanAsync(
            app.ToString(), platform.ToString(), version.Major, version.Minor, version.Patch,
            clock.GetCurrentInstant() - Duration.FromDays(Settings.DeviceWindowDays), ct);

    private async Task<IReadOnlyDictionary<Guid, UserNameInfo>> NamesAsync(IEnumerable<AppVersionPolicy> rows, CancellationToken ct)
    {
        var userIds = rows.Select(r => r.UpdatedByUserId).OfType<Guid>().Distinct().ToList();
        return userIds.Count == 0 ? new Dictionary<Guid, UserNameInfo>() : await names.GetAsync(userIds, ct);
    }

    private Task<AppVersionPolicy?> FindAsync(MobileApp app, MobilePlatform platform, bool tracking, CancellationToken ct)
    {
        var query = tracking ? db.AppVersionPolicies : db.AppVersionPolicies.AsNoTracking();
        return query.SingleOrDefaultAsync(p => p.App == app && p.Platform == platform, ct);
    }

    private (AppVersion Minimum, AppVersion Recommended) Effective(AppVersionPolicy? row, MobileApp app, MobilePlatform platform)
    {
        var defaults = Settings.For(app, platform);
        return row is not null && AppVersion.TryParse(row.MinimumVersion, out var min) && AppVersion.TryParse(row.RecommendedVersion, out var rec)
            ? (min, rec)
            : (defaults.Minimum, defaults.Recommended);
    }
}
