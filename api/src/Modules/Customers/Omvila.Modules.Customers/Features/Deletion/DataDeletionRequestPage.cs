using System.Text.Json.Serialization;

namespace Omvila.Modules.Customers.Features.Deletion;

/// <summary>Sözleşme DataDeletionRequestPage. nextCursor zorunludur: son sayfada açıkça null yazılır.</summary>
internal sealed record DataDeletionRequestPage(IReadOnlyList<DataDeletionRequestView> Items, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor);
