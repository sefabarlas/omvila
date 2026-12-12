namespace Omvila.Modules.Scheduling.Features.Completion;

/// <summary>Sözleşme ProductLineRequest ("Ürünler" satırı; C3).</summary>
/// <param name="ProductId">Ürün.</param>
/// <param name="Quantity">Adet.</param>
internal sealed record ProductLineRequest(Guid? ProductId, int? Quantity);
