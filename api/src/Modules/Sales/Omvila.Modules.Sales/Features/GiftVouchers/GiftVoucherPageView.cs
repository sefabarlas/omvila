namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherPage.</summary>
internal sealed record GiftVoucherPageView(IReadOnlyList<GiftVoucherSummaryView> Items, string? NextCursor, GiftVoucherListSummaryView Summary);
