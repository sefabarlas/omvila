namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Müşteriye giden mesajların sonucu ("Müşteriye ulaşılamadı" şeridi ve müşteri kartı "Son bildirim"; T-177). Markanın kiracı
/// bağlamında okunur.
/// </summary>
public interface ICustomerMessageStatus
{
    /// <summary>
    /// Sonucu belli olan son müşteri mesajı ulaşmamış randevular ve o mesajın olay kodu. SMS kapalı olduğu için hiç denenmeyen
    /// mesaj sayılmaz; kontör yetmediği için gönderilmeyen sayılır.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentIds">Randevular.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, string>> GetUndeliveredAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct);

    /// <summary>Markanın bu numaraya gönderdiği son bildirim (e-posta hariç); yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="phoneE164">Müşterinin telefonu.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<CustomerLastNotification?> GetLastAsync(Guid brandId, string phoneE164, CancellationToken ct);
}
