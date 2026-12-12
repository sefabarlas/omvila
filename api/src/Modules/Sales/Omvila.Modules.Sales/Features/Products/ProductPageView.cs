using System.Text.Json.Serialization;

namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductPage. nextCursor zorunludur: son sayfada açıkça null yazılır.</summary>
internal sealed record ProductPageView(IReadOnlyList<ProductSummaryView> Items, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor, ProductListSummaryView Summary);
