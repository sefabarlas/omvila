using System.Text.Json.Serialization;

namespace Omvila.Modules.Sales.Features.Packages;

/// <summary>Sözleşme CustomerPackagePage. nextCursor zorunludur: son sayfada açıkça null yazılır.</summary>
internal sealed record CustomerPackagePageView(IReadOnlyList<CustomerPackageView> Items, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor);
