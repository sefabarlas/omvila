using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Notifications.Infrastructure;

namespace Omvila.Modules.Notifications;

/// <summary>
/// İşletme e-postasını marka, olay ve gün başına bir kez göndermek için damga alır (T-144): satır yazılabildiyse true. Damga
/// işleyicinin transaction'ındadır; gönderim düşerse rollback damgayı da geri alır, yeniden denemede tekrar alınır.
/// </summary>
internal sealed class OwnerEmailOnce(NotificationsDbContext db, IClock clock)
{
    public async Task<bool> TryClaimAsync(Guid brandId, string eventCode, LocalDate day, CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var inserted = await db.Database.ExecuteSqlAsync(
            $"INSERT INTO notifications.owner_email_sends (brand_id, event_code, sent_on, created_utc) VALUES ({brandId}, {eventCode}, {day}, {now}) ON CONFLICT DO NOTHING",
            ct);
        return inserted == 1;
    }
}
