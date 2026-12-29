namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Hizmet pasifleştirilmeden önceki denetim (alan-modeli.md § Service "Pasifleştirme"; B8). Çağıranın kiracı bağlamında çalışır.
/// </summary>
public interface IServiceUsageQueries
{
    /// <summary>Hizmetin satıştaki paketlerde, müşterilerin kalan seanslarında ve sadakat kartında kullanımı.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="serviceId">Hizmet.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<ServiceUsage> GetAsync(Guid brandId, Guid serviceId, CancellationToken ct);
}
