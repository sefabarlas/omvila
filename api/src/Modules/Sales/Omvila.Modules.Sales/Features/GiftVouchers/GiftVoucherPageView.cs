using System.Text.Json.Serialization;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherPage. nextCursor zorunludur: son sayfada açıkça null yazılır.</summary>
internal sealed record GiftVoucherPageView(IReadOnlyList<GiftVoucherSummaryView> Items, [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] string? NextCursor, GiftVoucherListSummaryView Summary);
