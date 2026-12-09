using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>
/// Randevu okuma (Customers modülü: müşteri kartı randevular sekmesi ve CustomerSummary.nextAppointmentUtc; Notifications:
/// bildirim metni; Sales: kasa satırı). Çağıranın
/// transaction'ında ve markanın kiracı bağlamında çalışır; başka markanın randevusu dönmez.
/// </summary>
public interface IAppointmentQueries
{
    /// <summary>
    /// Kartın randevuları, yeniden eskiye (başlangıç azalan, sonra kimlik). <paramref name="onlyStaffId"/> doluysa yalnız o
    /// personelin kalemi olan randevular (personel rolü "yalnız kendi randevuları"). İmleç bozuksa validation_failed.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerId">Müşteri kartı.</param>
    /// <param name="onlyStaffId">Personel kısıtı.</param>
    /// <param name="limit">Sayfa boyu (1–100).</param>
    /// <param name="cursor">Önceki sayfanın imleci.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Result<CustomerAppointmentPage>> ListForCustomerAsync(
        Guid brandId, Guid brandCustomerId, Guid? onlyStaffId, int limit, string? cursor, CancellationToken ct);

    /// <summary>
    /// Kartların yaklaşan ilk randevusu (onay bekleyen veya onaylı, başlangıcı <paramref name="fromUtc"/> veya sonrası).
    /// Tek sorgu; randevusu olmayan kart sonuçta yer almaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Kartlar.</param>
    /// <param name="fromUtc">Şimdi.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, Instant>> GetNextAppointmentsAsync(
        Guid brandId, IReadOnlyCollection<Guid> brandCustomerIds, Instant fromUtc, CancellationToken ct);

    /// <summary>
    /// Son sonuçlanan randevusu (Completed veya NoShow; başlangıca göre en yenisi) gelmedi olan kartlar ve o randevunun başlangıcı
    /// (sözleşme CustomerSummary.lastVisitNoShowOn, "Bugün (gelmedi)"). Tek sorgu; diğer kartlar sonuçta yer almaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Kartlar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, Instant>> GetLastNoShowsAsync(
        Guid brandId, IReadOnlyCollection<Guid> brandCustomerIds, CancellationToken ct);

    /// <summary>
    /// Kartların son <paramref name="count"/> ziyaret günü, yeniden eskiye (tekrar randevu, olağan aralık; dilim 7). Ziyaret =
    /// Completed randevunun şube yerel günü; aynı gündeki birden çok randevu tek gündür. Tek sorgu; ziyareti olmayan kart sonuçta
    /// yer almaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Kartlar.</param>
    /// <param name="count">Kart başına en çok gün (1 veya daha büyük).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, IReadOnlyList<LocalDate>>> GetRecentVisitDaysAsync(
        Guid brandId, IReadOnlyCollection<Guid> brandCustomerIds, int count, CancellationToken ct);

    /// <summary>
    /// Kartların son tamamlanan randevusu (başlangıca göre en yenisi, eşitlikte kimlik), hizmet adları ve personeli (tekrar zamanı
    /// listesi; dilim 7). Tek sorgu; tamamlanan randevusu olmayan kart sonuçta yer almaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Kartlar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, CustomerLastVisit>> GetLastVisitsAsync(
        Guid brandId, IReadOnlyCollection<Guid> brandCustomerIds, CancellationToken ct);

    /// <summary>Randevuların başlangıcı (paket seans kullanımlarının görünümü); markada olmayanlar yer almaz.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentIds">Randevular.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, Instant>> GetStartTimesAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct);

    /// <summary>
    /// Paket seans kullanımlarının randevu bilgisi, kalem kimliğine göre (toplu; markada olmayan kalem sonuçta yer almaz). Gelmedi
    /// bilgisi "Seans geri ver" için (T-164).
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentItemIds">Randevu kalemleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, PackageUsageContext>> GetPackageUsageContextsAsync(
        Guid brandId, IReadOnlyCollection<Guid> appointmentItemIds, CancellationToken ct);

    /// <summary>Bildirim metni için randevu bilgisi; randevu markada yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentId">Randevu.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<AppointmentNotificationInfo?> GetNotificationInfoAsync(Guid brandId, Guid appointmentId, CancellationToken ct);

    /// <summary>Tahsilat satırları için randevu bilgisi (toplu, tek sorgu); markada olmayan randevu sonuçta yer almaz.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentIds">Randevular.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, AppointmentPaymentContext>> GetPaymentContextsAsync(
        Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct);

    /// <summary>
    /// Ödemelerim "Salon onayı bekleniyor" satırları (sözleşme meListPayments, MePaymentStatus AwaitingConfirmation): müşterinin bütün
    /// markalarda "Havaleyi yaptım" dediği, salonun henüz "Kapora geldi" demediği ve hâlâ onay bekleyen randevular. Platform
    /// bağlamında yalnız global müşteri kimliğiyle süzülür; oturumun önceki bağlamı geri yüklenir.
    /// </summary>
    /// <param name="customerId">Global müşteri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<ReportedDepositInfo>> ListReportedDepositsAsync(Guid customerId, CancellationToken ct);

    /// <summary>
    /// "Salonlarım" son personeli (sözleşme MeBrand.lastStaffId, YRPersonel "· son randevunuz onunla"): müşterinin her markadaki en son
    /// gelinen veya tamamlanan (CheckedIn, Completed) randevusunun, iptal edilmemiş ilk kalemindeki personel; anahtar marka. Personeli
    /// atanmamış veya böyle randevusu olmayan marka sonuçta yer almaz. Platform bağlamında yalnız global müşteri kimliğiyle süzülür;
    /// oturumun önceki bağlamı geri yüklenir.
    /// </summary>
    /// <param name="customerId">Global müşteri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, Guid>> GetLastVisitStaffAsync(Guid customerId, CancellationToken ct);

    /// <summary>Prim satırları için randevu kalemi bilgisi (toplu, tek sorgu; anahtar kalem kimliği); markada olmayan kalem yer almaz.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentItemIds">Randevu kalemleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, AppointmentItemContext>> GetItemContextsAsync(
        Guid brandId, IReadOnlyCollection<Guid> appointmentItemIds, CancellationToken ct);

    /// <summary>
    /// Personelin [<paramref name="fromUtc"/>, <paramref name="toUtc"/>) aralığında başlayan ve sonuçlanmış veya gelmiş randevuları
    /// (Completed, NoShow, CheckedIn; iptal edilmemiş bir kalemi bu personelde olanlar), başlangıca göre artan. Kişisel prim özeti
    /// (randevu sayısı, gelmedi oranı, "bitince eklenecek") içindir.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffId">Personel.</param>
    /// <param name="fromUtc">Aralık başı.</param>
    /// <param name="toUtc">Aralık sonu (hariç).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<StaffAppointmentOutcome>> ListStaffOutcomesAsync(
        Guid brandId, Guid staffId, Instant fromUtc, Instant toUtc, CancellationToken ct);

    /// <summary>
    /// Personelin takvim aktarımı için randevuları (Google Takvim, K7): başlangıcı aralıkta olan, taslak olmayan ve personelin
    /// en az bir kalemi olan randevular (iptal edilenler dahil: takvimden silinir). Saat ve hizmetler yalnız personelin kalemlerinden.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffId">Personel.</param>
    /// <param name="fromUtc">Aralık başı.</param>
    /// <param name="toUtc">Aralık sonu (hariç).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<StaffCalendarAppointment>> ListForStaffCalendarAsync(
        Guid brandId, Guid staffId, Instant fromUtc, Instant toUtc, CancellationToken ct);

    /// <summary>
    /// Raporların randevuları (Raporlar ve prim): [<paramref name="fromUtc"/>, <paramref name="toUtc"/>) aralığında başlayan,
    /// taslak ve iptal dışı randevular ve iptal edilmemiş kalemleri, başlangıca göre artan. Tek sorgu.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchIds">Şubeler; null = markanın bütün şubeleri.</param>
    /// <param name="fromUtc">Aralık başı.</param>
    /// <param name="toUtc">Aralık sonu (hariç).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<ReportAppointment>> ListForReportAsync(
        Guid brandId, IReadOnlyCollection<Guid>? branchIds, Instant fromUtc, Instant toUtc, CancellationToken ct);
}
