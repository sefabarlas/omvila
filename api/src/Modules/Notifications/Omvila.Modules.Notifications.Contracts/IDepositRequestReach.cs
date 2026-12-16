namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Kapora isteği (deposit.awaiting) müşteriye ulaştı mı (durum-makinesi.md A5 istisnası, T-177). Markanın kiracı bağlamında,
/// çağıranın transaction'ında okunur.
/// </summary>
public interface IDepositRequestReach
{
    /// <summary>
    /// Verilen randevulardan kapora isteği en az bir kanaldan ulaşmış olanlar. WhatsApp'ta teslim bilgisi aranır; SMS'te
    /// sağlayıcının kabulü yeter, çünkü teslim edilemeyen SMS zaten Failed olur. Mesaj yazılmadıysa veya sonucu henüz belli
    /// değilse randevu dönmez.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="appointmentIds">Randevular.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlySet<Guid>> GetReachedAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct);
}
