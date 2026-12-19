using NodaTime;

namespace Omvila.Modules.Platform.Features.AppVersions;

/// <summary>Sürüm kuralı uçlarının kayıtları (sözleşme public-app, admin-app-versions; T-182).</summary>
internal static class AppVersionViews
{
    /// <summary>Sözleşme AppVersionPolicy.</summary>
    public sealed record AppVersionPolicyView(string App, string Platform, string MinimumVersion, string RecommendedVersion, string StoreUrl);

    /// <summary>Sözleşme AdminAppVersionPolicy.</summary>
    public sealed record AdminAppVersionPolicy(
        string App,
        string Platform,
        string MinimumVersion,
        string RecommendedVersion,
        int DevicesBelowRecommended,
        Instant? UpdatedAtUtc,
        string? UpdatedByName,
        string Version);

    /// <summary>Sözleşme AdminAppVersionPolicyList.</summary>
    public sealed record AdminAppVersionPolicyList(IReadOnlyList<AdminAppVersionPolicy> Items, int DeviceWindowDays);

    /// <summary>Sözleşme AdminAppVersionPolicyUpdate.</summary>
    public sealed record AdminAppVersionPolicyUpdate(string? MinimumVersion, string? RecommendedVersion, bool? StoreAvailabilityConfirmed);

    /// <summary>Sözleşme AdminAppVersionImpact.</summary>
    public sealed record AdminAppVersionImpact(string MinimumVersion, int DevicesBelow, int DeviceWindowDays);
}
