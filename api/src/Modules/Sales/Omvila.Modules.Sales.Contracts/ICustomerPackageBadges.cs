namespace Omvila.Modules.Sales.Contracts;

/// <summary>
/// Müşteri uygulaması "Salonlarım" rozeti ("Fön paketiniz var"; sözleşme MeBrandPackageBadge). Müşteri bağlamından çağrılır;
/// okuma platform bağlamında yapılır, oturumun önceki bağlamı geri yüklenir. Yalnız verilen kartların paketleri okunur.
/// </summary>
public interface ICustomerPackageBadges
{
    /// <summary>Kart başına Active ve kalan seansı olan paketler (son kullanım gününe göre artan); paketi olmayan kart yer almaz.</summary>
    /// <param name="brandCustomerIds">Müşterinin markalardaki kartları.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, IReadOnlyList<PackageBadge>>> ListActiveAsync(IReadOnlyCollection<Guid> brandCustomerIds, CancellationToken ct);

    /// <summary>
    /// Panel müşteri listesi "Paketli" sistem etiketi ve "Paketi olan" süzgeci (alan-modeli.md § Tag; sozluk.md § Müşteri listesi
    /// filtreleri): markada Active ve kalan seansı olan en az bir paketi bulunan kartlar. Çağıranın kiracı bağlamında çalışır.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Bakılacak kartlar; null = markanın bütün kartları.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> ListCustomersWithActivePackageAsync(Guid brandId, IReadOnlyCollection<Guid>? brandCustomerIds, CancellationToken ct);
}
