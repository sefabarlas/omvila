namespace Omvila.Modules.Customers.Contracts;

/// <summary>
/// Olağan ziyaret aralığının yeniden hesabı (dilim-07-tekrar-randevu.md § Olağan aralık): ziyaret günleri Scheduling'den
/// (<c>IAppointmentQueries.GetRecentVisitDaysAsync</c>) okunur, sonuç kartta saklanır. Çağıranın transaction'ında ve markanın
/// kiracı bağlamında çalışır.
/// </summary>
public interface ICustomerVisitIntervals
{
    /// <summary>Kartın aralığını yeniden hesaplar; arşiv kartı kalan karta çözülür, anonim veya bulunmayan kart atlanır.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerId">Müşteri kartı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task RecomputeAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct);

    /// <summary>Markanın bütün etkin kartlarını yeniden hesaplar (geri doldurma, demo verisi); güncellenen kart sayısını döner.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int> RecomputeBrandAsync(Guid brandId, CancellationToken ct);
}
