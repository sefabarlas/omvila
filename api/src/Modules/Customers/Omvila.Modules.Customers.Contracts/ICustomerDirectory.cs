using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Contracts;

/// <summary>
/// Müşteri dizini: diğer modüllerin (Scheduling, Sales) müşteriyle ilgili senkron ihtiyaçları (mimari.md § Modüller arası
/// iletişim: "Randevu oluşurken ICustomerDirectory.EnsureBrandCustomer"). Çağıranın transaction'ında ve markanın kiracı
/// bağlamında çalışır. Başka markanın kartı bulunamaz (null / not_found).
/// </summary>
public interface ICustomerDirectory
{
    /// <summary>
    /// Telefonla global kişiyi bulur veya oluşturur, markada kartı yoksa açar. Mevcut kişinin adı veya başka markadaki
    /// verisi değişmez ve döndürülmez. Eşzamanlı çağrılar aynı kişide buluşur (telefon benzersiz).
    /// </summary>
    /// <param name="request">İstek.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<EnsuredBrandCustomer> EnsureBrandCustomerAsync(EnsureBrandCustomerRequest request, CancellationToken ct);

    /// <summary>
    /// Telefonsuz kişi ve markada kartını açar (kapıda sıradan telefonsuz başlatılan müşteri; alan-modeli.md § WalkInTicket,
    /// T-86 W6). Kişi telefonla bulunamaz; her çağrı yeni kişi açar.
    /// </summary>
    /// <param name="brandId">Marka (kiracı bağlamıyla aynı olmalı).</param>
    /// <param name="fullName">Ad.</param>
    /// <param name="source">Kartın ilk kanalı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<EnsuredBrandCustomer> CreateWithoutPhoneAsync(Guid brandId, string fullName, CustomerSource source, CancellationToken ct);

    /// <summary>Markadaki kartların görünen bilgisi; bulunmayan kimlikler sonuçta yer almaz.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerIds">Kart kimlikleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, CustomerDisplayInfo>> GetDisplayInfoAsync(Guid brandId, IReadOnlyCollection<Guid> brandCustomerIds, CancellationToken ct);

    /// <summary>
    /// Randevu e-postalarının alıcısı (bildirimler.md appointment.*.email; T-149): kartın bağlı olduğu kişinin e-postası (müşteri
    /// uygulaması profili veya içe aktarma). Kart etkin değilse (birleşmiş, anonim) veya e-posta yoksa null. Adres salona gösterilmez.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerId">Kart.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<string?> GetAppointmentEmailAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct);

    /// <summary>Sayaçları günceller (tamamlanan ziyaret, iptal, gelmeme). Kart yoksa not_found.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="brandCustomerId">Kart.</param>
    /// <param name="change">Fark.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Result> ApplyCountersAsync(Guid brandId, Guid brandCustomerId, CustomerCounterChange change, CancellationToken ct);

    /// <summary>
    /// Telefonun bu markadaki kartında salonun gördüğü ad (kartın adı, yoksa kişinin adı; "Tekrar hoş geldiniz, Ayşe").
    /// Markada kart yoksa null: kişi başka markada kayıtlı olsa da ad döndürülmez.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="phone">Doğrulanmış telefon.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<string?> FindBrandDisplayNameAsync(Guid brandId, PhoneNumber phone, CancellationToken ct);

    /// <summary>Telefonun bu markadaki kartı; kart yoksa null (başka markadaki kayıt sayılmaz).</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="phone">Doğrulanmış telefon.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Guid?> FindBrandCustomerIdAsync(Guid brandId, PhoneNumber phone, CancellationToken ct);

    /// <summary>Rıza satırı ekler (online randevuda aydınlatma metni ve kampanya izni).</summary>
    /// <param name="entry">Rıza.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task RecordConsentAsync(ConsentEntry entry, CancellationToken ct);
}
