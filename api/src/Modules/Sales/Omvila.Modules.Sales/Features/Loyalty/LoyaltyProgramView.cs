using System.Text.Json.Serialization;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Sözleşme LoyaltyProgram (AyarlarSadakat).</summary>
internal sealed record LoyaltyProgramView(
    bool Configured,
    bool IsEnabled,
    int StampTarget,
    int StampTargetMin,
    int StampTargetMax,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LoyaltyServiceRefView? RewardService,
    string EligibleScope,
    IReadOnlyList<Guid> EligibleServiceIds,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? RewardValidityDays,
    string Version)
{
    /// <summary>Kural hiç kaydedilmediyse formun varsayılanları; sürüm W/"0" (ilk PUT bununla gönderilir).</summary>
    public static LoyaltyProgramView Missing(uint version) => new(
        false, false, PlatformDefaults.LoyaltyDefaultStampTarget, PlatformDefaults.LoyaltyStampTargetMin, PlatformDefaults.LoyaltyStampTargetMax,
        null, nameof(LoyaltyEligibleScope.AllServices), [], null, ETagVersion.Format(version));

    public static LoyaltyProgramView From(LoyaltyProgram program, string? rewardServiceName)
    {
        ArgumentNullException.ThrowIfNull(program);
        return new(
            true, program.IsEnabled, program.StampTarget, PlatformDefaults.LoyaltyStampTargetMin, PlatformDefaults.LoyaltyStampTargetMax,
            program.RewardServiceId is { } id && rewardServiceName is not null ? new LoyaltyServiceRefView(id, rewardServiceName) : null,
            program.EligibleScope.ToString(), program.EligibleServiceIds, program.RewardValidityDays, ETagVersion.Format(program.Version));
    }
}
