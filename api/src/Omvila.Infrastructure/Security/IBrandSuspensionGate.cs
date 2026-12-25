namespace Omvila.Infrastructure.Security;

/// <summary>
/// Salon yüzeyinin askı denetimi (api-kurallari.md § Askıdaki marka; T-189). Durum her istekte veritabanından okunur: askıya alma,
/// erişim jetonunun süresi beklenmeden etkili olur. İsteğin transaction'ında ve markanın kiracı bağlamında çağrılır.
/// </summary>
public interface IBrandSuspensionGate
{
    /// <param name="brandId">Jetondaki marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<bool> IsSuspendedAsync(Guid brandId, CancellationToken ct);
}
