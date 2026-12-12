using Omvila.Modules.Sales.Features.Packages;

namespace Omvila.Modules.Sales.Features.ProductSales;

/// <summary>Sözleşme CompletionPayment (yöntem ve tutar).</summary>
internal sealed record ProductPaymentRequest(string? Method, MoneyInput? Amount);
