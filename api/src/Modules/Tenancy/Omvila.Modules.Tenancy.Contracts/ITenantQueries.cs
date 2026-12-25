namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Marka ve şube okuma (oturum özeti). Markanın kiracı bağlamında çağrılır.</summary>
public interface ITenantQueries
{
    /// <param name="brandId">Marka.</param>
    /// <param name="branchIds">Kapsam: null = bütün etkin şubeler (Owner), dolu = yalnız bu şubeler.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<TenantSummary?> GetSummaryAsync(Guid brandId, IReadOnlyCollection<Guid>? branchIds, CancellationToken ct);

    /// <summary>Markanın geçmiş ve süren askı süreleri, eskiden yeniye (MarkNoShows; K4). Süren askının sonu null'dır.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<BrandSuspensionPeriod>> GetSuspensionPeriodsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Verilen kimliklerden markanın etkin personeline ait olanlar.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffIds">Denetlenecek personel kimlikleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> GetActiveStaffIdsAsync(Guid brandId, IReadOnlyCollection<Guid> staffIds, CancellationToken ct);

    /// <summary>Şube markaya ait mi (etkin olmasa da).</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Şube.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<bool> BranchExistsAsync(Guid brandId, Guid branchId, CancellationToken ct);

    /// <summary>Müşteri modülünün kullandığı marka ayarları; marka yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandCustomerSettings?> GetCustomerSettingsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Kapora çözümünün marka ayarları (sureler-ve-ayarlar.md § Kapora); marka yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandDepositSettings?> GetDepositSettingsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Personele ek yetkiler (Ayarlar → Roller; T-162); marka satırı yoksa ikisi de kapalı.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandStaffPermissions> GetStaffPermissionsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Şubenin IANA saat dilimi; şube markada yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="branchId">Şube.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<string?> GetBranchTimeZoneAsync(Guid brandId, Guid branchId, CancellationToken ct);

    /// <summary>Randevu uçlarının marka ayarları; marka yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandAppointmentSettings?> GetAppointmentSettingsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Bildirim ayarları (hatırlatma zamanları, değerlendirme daveti, ana şube saat dilimi); marka yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandNotificationSettings?> GetNotificationSettingsAsync(Guid brandId, CancellationToken ct);

    /// <summary>
    /// "Müşteri mesajlarını WhatsApp ile gönder" anahtarı (H-07 K3; satır yoksa true). Etkin kanal ayrıca platformun açık kanallarına
    /// bağlıdır (<c>MessageChannels.ForBrand</c>).
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<bool> AllowsCustomerWhatsAppAsync(Guid brandId, CancellationToken ct);

    /// <summary>İşlem kayıtlarını saklama süresi (yıl; sureler-ve-ayarlar.md TransactionRetentionYears); marka yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int?> GetTransactionRetentionYearsAsync(Guid brandId, CancellationToken ct);

    /// <summary>Markanın personel kartları (etkin olmasa da; geçmiş randevularda ad görünür). Bulunmayan kimlikler yer almaz.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffIds">Personel kimlikleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, StaffCard>> GetStaffCardsAsync(Guid brandId, IReadOnlyCollection<Guid> staffIds, CancellationToken ct);

    /// <summary>
    /// Personelin "Hizmet primi" oranı (Staff.ServiceCommissionPercent, 0–100); etkin olmasa da döner, bulunmayan kimlikler yer almaz.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffIds">Personel kimlikleri.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, decimal>> GetServiceCommissionPercentsAsync(Guid brandId, IReadOnlyCollection<Guid> staffIds, CancellationToken ct);

    /// <summary>
    /// Personelin "Paket satış primi" oranı (Staff.SaleCommissionPercent, 0–100); personel etkin değilse veya şubede etkin
    /// çalışmıyorsa null (paket satışında "Satan personel").
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffId">Personel.</param>
    /// <param name="branchId">Satış şubesi.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<decimal?> GetBranchSellerCommissionPercentAsync(Guid brandId, Guid staffId, Guid branchId, CancellationToken ct);

    /// <summary>Verilen personelin [<paramref name="fromUtc"/>, <paramref name="toUtc"/>) aralığına değen izinleri, başlangıca göre sıralı.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="staffIds">Personel kimlikleri.</param>
    /// <param name="fromUtc">Aralık başı.</param>
    /// <param name="toUtc">Aralık sonu (hariç).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<StaffTimeOffDetail>> GetTimeOffsAsync(
        Guid brandId, IReadOnlyCollection<Guid> staffIds, NodaTime.Instant fromUtc, NodaTime.Instant toUtc, CancellationToken ct);
}
