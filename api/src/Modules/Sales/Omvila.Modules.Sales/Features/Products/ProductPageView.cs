namespace Omvila.Modules.Sales.Features.Products;

/// <summary>Sözleşme ProductPage.</summary>
internal sealed record ProductPageView(IReadOnlyList<ProductSummaryView> Items, string? NextCursor, ProductListSummaryView Summary);
