namespace Omvila.Modules.Sales.Features.Loyalty;

/// <summary>Sözleşme LoyaltyAdjustmentRequest (SadakatDuzelt: "Damga ekle" / "Damga geri al").</summary>
internal sealed record LoyaltyAdjustmentWriteRequest(string? Direction, int? Count, string? Reason)
{
    public const string Add = "Add";
    public const string Remove = "Remove";
}
