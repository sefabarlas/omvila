namespace Omvila.Modules.Sales.Features.Packages;

/// <summary>Sözleşme PackageTransferRequest ("Paketi devret"; T-164).</summary>
internal sealed record PackageTransferRequest(Guid? ToBrandCustomerId);
