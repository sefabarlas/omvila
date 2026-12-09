namespace Omvila.Modules.Sales.Domain;

/// <summary>Sadakat kartı kuralının biçim denetiminden geçmiş girdisi (AyarlarSadakat).</summary>
internal sealed record LoyaltyProgramDraft(
    bool IsEnabled,
    int StampTarget,
    Guid? RewardServiceId,
    LoyaltyEligibleScope EligibleScope,
    IReadOnlyList<Guid> EligibleServiceIds,
    int? RewardValidityDays);
