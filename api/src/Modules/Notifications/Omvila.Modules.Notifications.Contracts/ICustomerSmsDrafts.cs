namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Müşteri kartı "SMS gönder" (T-140; ürün sahibi kararı: şablondan seçmeli, serbest metin yok). Metin Notifications'taki
/// şablonlardan (bildirimler.md § Elle gönderilen SMS'ler) üretilir; uygun randevuyu ve yetkiyi çağıran (Scheduling) seçer.
/// İstek transaction'ı içinde, markanın kiracı bağlamında çağrılır.
/// </summary>
public interface ICustomerSmsDrafts
{
    /// <summary>
    /// Önizleme: gidecek metin (kapora metninde IBAN maskeli), harcanacak kontör ve sessiz saatte kaydırılacağı an. Randevu,
    /// SMS bağlantısı veya aktif kapora hesabı yoksa, müşteriye SMS yazılamıyorsa ya da sessiz saat sonrası randevu başlamış
    /// olacaksa null.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentId">Randevu.</param>
    /// <param name="kind">Şablon.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<CustomerSmsDraft?> DraftAsync(Guid brandId, Guid appointmentId, CustomerSmsKind kind, CancellationToken ct);

    /// <summary>
    /// Hatırlatma veya bağlantı SMS'ini outbox'a yazar (yalnız SMS; sessiz saatte 08:00'e kaydırılır, randevu iptal olur veya
    /// saati değişirse bekleyen satır düşer). Yazılamazsa null. Kapora hatırlatması bu yoldan değil, Scheduling'in "Hatırlat"
    /// akışıyla (AppointmentDepositReminded) gider; <see cref="CustomerSmsKind.DepositReminder"/> verilirse istisna.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentId">Randevu.</param>
    /// <param name="kind">Şablon (hatırlatma veya bağlantı).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<CustomerSmsDraft?> EnqueueAsync(Guid brandId, Guid appointmentId, CustomerSmsKind kind, CancellationToken ct);
}
