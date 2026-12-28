using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Domain;

/// <summary>Markanın etkin personel ve şube sayısının plana sığıp sığmadığı (sözleşme adminChangePlan ve manageSelectPlan).</summary>
internal static class PlanLimits
{
    public static bool StaffExceeded(Plan plan, int staffCount)
    {
        ArgumentNullException.ThrowIfNull(plan);
        return plan.StaffLimit is { } limit && staffCount > limit;
    }

    /// <summary>Ek şube ücretli planda şube sınırı yoktur (ek şube faturalanır).</summary>
    public static bool BranchExceeded(Plan plan, int branchCount)
    {
        ArgumentNullException.ThrowIfNull(plan);
        return plan.IncludedBranchCount is { } included && plan.ExtraBranchPriceMinor is null && branchCount > included;
    }

    // Kural: sözleşme adminChangePlan, manageSelectPlan — sınır aşılıyorsa 409 plan_limit_exceeded
    public static Error? Check(Plan plan, int staffCount, int branchCount) =>
        StaffExceeded(plan, staffCount) || BranchExceeded(plan, branchCount)
            ? Error.Conflict(ErrorCodes.PlanLimitExceeded, new Dictionary<string, object?>(StringComparer.Ordinal)
            {
                ["staffCount"] = staffCount,
                ["staffLimit"] = plan.StaffLimit,
                ["branchCount"] = branchCount,
                ["includedBranchCount"] = plan.IncludedBranchCount,
            })
            : null;
}
