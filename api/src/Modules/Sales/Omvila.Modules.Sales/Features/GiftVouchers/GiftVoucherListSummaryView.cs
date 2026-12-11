using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Features.GiftVouchers;

/// <summary>Sözleşme GiftVoucherListSummary (HediyeCekleri üst blokları).</summary>
internal sealed record GiftVoucherListSummaryView(
    int ActiveCount, Money ActiveBalance, int SoldThisMonthCount, Money SoldThisMonthAmount, int ExpiringSoonCount, Money RedeemedThisMonth);
