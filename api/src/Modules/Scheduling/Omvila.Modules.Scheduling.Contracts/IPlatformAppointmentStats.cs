using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>
/// Platform paneli randevu sayıları (Markalar "Bu ay randevu", marka detayı online oranı, aktivasyon hunisi). Platform okuma
/// servisidir (ADR-0006): yalnız admin yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Yalnız sayı döner.
/// </summary>
public interface IPlatformAppointmentStats
{
    /// <summary>Başlangıcı [from, to) aralığında olan, taslak ve iptal dışındaki randevuların marka başına sayısı.</summary>
    /// <param name="from">Aralık başı.</param>
    /// <param name="to">Aralık sonu (dahil değil).</param>
    /// <param name="brandIds">Markalar; null = bütün markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, PlatformAppointmentCount>> CountAsync(
        Instant from, Instant to, IReadOnlyCollection<Guid>? brandIds, CancellationToken ct);

    /// <summary>Verilen markalardan en az bir online randevu (taslak dışında) almış olanlar.</summary>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> GetBrandsWithOnlineAppointmentAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct);

    /// <summary>Verilen markalardan en az bir randevu almış olanlar (taslak hariç, iptal dahil).</summary>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> GetBrandsWithAppointmentAsync(IReadOnlyCollection<Guid> brandIds, CancellationToken ct);

    /// <summary>Markanın ilk randevusunun ve ilk online randevusunun oluşturulduğu anlar (taslak hariç, iptal dahil).</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<PlatformFirstAppointments> GetFirstAppointmentsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Başlangıcı gelmemiş onaylı randevular ve onay (veya kapora) bekleyen talepler.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="now">Şimdi.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<PlatformOpenAppointments> CountOpenAsync(Guid brandId, Instant now, CancellationToken ct);

    /// <summary>
    /// Askıdayken saati geçen ve Onaylandı kalan randevular (K4): MarkNoShows'un askı nedeniyle atladıklarıyla aynı küme. Marka
    /// açılınca salon gelenleri "Geldi" ile işaretler.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="suspendedUtc">Askıya alındığı an.</param>
    /// <param name="now">Şimdi.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int> CountUnmarkedSinceAsync(Guid brandId, Instant suspendedUtc, Instant now, CancellationToken ct);
}
