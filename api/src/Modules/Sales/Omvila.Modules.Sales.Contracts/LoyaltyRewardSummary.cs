using System.Text.Json.Serialization;
using NodaTime;

namespace Omvila.Modules.Sales.Contracts;

/// <summary>Sözleşme LoyaltyRewardSummary: kullanılabilir hediye hakkı ("1 hediye hakkınız var · Fön").</summary>
public sealed record LoyaltyRewardSummary(
    string ServiceName,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] LocalDate? ExpiresOn);
