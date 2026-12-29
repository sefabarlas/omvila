using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Sözleşme LoyaltyProgramUpdate ("Değişiklikleri kaydet").</summary>
internal sealed record LoyaltyProgramWriteRequest(
    bool? IsEnabled,
    int? StampTarget,
    Guid? RewardServiceId,
    string? EligibleScope,
    IReadOnlyList<Guid>? EligibleServiceIds,
    int? RewardValidityDays)
{
    public const int MaxEligibleServices = 200;

    /// <summary>
    /// Biçim denetimi (400 validation_failed). Hizmetlerin markada etkin olması <paramref name="activeServiceIds"/> ile denetlenir
    /// (sözleşme manageUpdateLoyaltyProgram). <paramref name="keptServiceIds"/> kayıtlı kuralda olup sonradan pasifleşen hizmetlerdir
    /// (B8): damga veren hizmetlerde kalabilir; hediyede yalnız kural kapalıyken kalabilir.
    /// </summary>
    // Kural: dilim-08 kabul kriteri 1
    public LoyaltyProgramDraft? ToDraft(IReadOnlySet<Guid> activeServiceIds, IReadOnlySet<Guid> keptServiceIds, Dictionary<string, string[]> errors)
    {
        ArgumentNullException.ThrowIfNull(activeServiceIds);
        ArgumentNullException.ThrowIfNull(keptServiceIds);
        ArgumentNullException.ThrowIfNull(errors);
        if (IsEnabled is null)
        {
            errors["isEnabled"] = ["required"];
        }

        if (StampTarget is null)
        {
            errors["stampTarget"] = ["required"];
        }
        else if (StampTarget is < PlatformDefaults.LoyaltyStampTargetMin or > PlatformDefaults.LoyaltyStampTargetMax)
        {
            errors["stampTarget"] = ["out_of_range"];
        }

        if (RewardServiceId is { } reward ? !activeServiceIds.Contains(reward) && (IsEnabled != false || !keptServiceIds.Contains(reward)) : IsEnabled == true)
        {
            errors["rewardServiceId"] = [RewardServiceId is null ? "required" : "out_of_range"];
        }

        if (!Enum.TryParse<LoyaltyEligibleScope>(EligibleScope, ignoreCase: false, out var scope) || !Enum.IsDefined(scope))
        {
            errors["eligibleScope"] = ["required"];
        }

        var eligible = EligibleServiceIds ?? [];
        if (scope == LoyaltyEligibleScope.SelectedServices
            && (eligible.Count is 0 or > MaxEligibleServices || eligible.Any(id => !activeServiceIds.Contains(id) && !keptServiceIds.Contains(id))))
        {
            errors["eligibleServiceIds"] = [eligible.Count == 0 ? "required" : "out_of_range"];
        }

        if (RewardValidityDays is { } days && !PlatformDefaults.LoyaltyRewardValidityDayOptions.Contains(days))
        {
            errors["rewardValidityDays"] = ["out_of_range"];
        }

        return errors.Count > 0
            ? null
            : new LoyaltyProgramDraft(IsEnabled!.Value, StampTarget!.Value, RewardServiceId, scope, eligible, RewardValidityDays);
    }
}
