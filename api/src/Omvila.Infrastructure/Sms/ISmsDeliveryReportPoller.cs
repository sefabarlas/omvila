using NodaTime;

namespace Omvila.Infrastructure.Sms;

/// <summary>
/// Teslim raporunu web kancasıyla değil sorguyla veren sağlayıcının rapor kaynağı (Mutlucell, T-03). Web kancalı veya kapalı
/// sağlayıcıda sorgu yoktur (<see cref="NoSmsDeliveryReportPoller"/>). PollSmsDeliveries işi çağırır.
/// </summary>
public interface ISmsDeliveryReportPoller
{
    /// <summary>
    /// <paramref name="from"/> ile <paramref name="to"/> arasında gönderilen mesajların sonuçlanmış raporları (teslim edildi veya
    /// edilemedi); bekleyen mesaj listede yoktur. Sağlayıcı sorgu desteklemiyorsa veya sorgu o an yapılamadıysa null.
    /// </summary>
    /// <param name="from">En eski açık mesajın gönderim anı.</param>
    /// <param name="to">Sorgu anı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<SmsDeliveryReport>?> GetSettledReportsAsync(Instant from, Instant to, CancellationToken ct);
}
