using NodaTime;

namespace Omvila.Infrastructure.Retention;

/// <summary>
/// Arşivlenen markanın verisini anonimleştiren veya silen modül katkısı (kisisel-veri-envanteri.md § 7 E5; veri işleme eki
/// varsayım 5; sureler-ve-ayarlar.md ArchivedBrandDeletionDays). Platform'un <c>PurgeArchivedBrandData</c> işi arşivden
/// ArchivedBrandDeletionDays sonra her katkıyı markanın kiracı bağlamında, aynı transaction'da bir kez çağırır. Her modül yalnız
/// kendi tablolarına dokunur (modül sınırı); işlem tutarları kalır, kişiyle bağ ve serbest metin gider. Kayıt
/// <see cref="RetentionServiceCollectionExtensions.AddArchivedBrandPurger{TPurger}"/>.
/// </summary>
public interface IArchivedBrandPurger
{
    /// <summary>Kararlı ad (denetim kaydında sayıyla yazılır).</summary>
    string Name { get; }

    /// <summary>Anonimleştirilen, boşaltılan veya silinen satır sayısını döner.</summary>
    /// <param name="brandId">Arşivlenen marka.</param>
    /// <param name="now">Şimdi (IClock).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct);
}
