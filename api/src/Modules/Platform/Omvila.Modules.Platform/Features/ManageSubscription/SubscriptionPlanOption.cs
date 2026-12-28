using System.Text.Json.Serialization;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.ManageSubscription;

/// <summary>Sözleşme SubscriptionPlanOption (PlanSec).</summary>
internal sealed record SubscriptionPlanOption(
    string Code,
    string Name,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? Description,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Money? MonthlyPrice,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Money? YearlyPrice,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Money? MonthlyTotal,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Money? YearlyTotal,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? StaffLimit,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? IncludedBranchCount,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] Money? ExtraBranchPrice,
    bool StaffLimitExceeded,
    bool BranchLimitExceeded);
