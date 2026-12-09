using System.Text.Json.Serialization;
using NodaTime;

namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Sözleşme CustomerLoyaltyReward: kullanılabilir hediye hakkı.</summary>
internal sealed record CustomerLoyaltyRewardView(
    Guid Id,
    Guid ServiceId,
    string ServiceName,
    Instant EarnedUtc,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LocalDate? ExpiresOn);
