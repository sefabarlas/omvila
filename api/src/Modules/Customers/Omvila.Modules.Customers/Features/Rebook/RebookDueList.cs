using System.Text.Json.Serialization;

namespace Omvila.Modules.Customers.Features.Rebook;

/// <summary>Sözleşme manageListRebookDueCustomers yanıtı. nextCursor zorunludur: son sayfada açıkça null yazılır.</summary>
internal sealed record RebookDueList(
    IReadOnlyList<RebookDueCustomer> Items,
    [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor,
    int Total);
