using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Notifications.Domain;

namespace Omvila.Modules.Notifications.Infrastructure;

/// <summary>
/// Arşivlenen markada Notifications'ın payı (kisisel-veri-envanteri.md § 7 E5): bekleyen bildirim iptal olur; bütün bildirimlerin
/// alıcı telefonu, değerleri ve metni silinir (satır, durum ve kontör sayacı kalır, <see cref="NotificationsRecordPurger"/> gibi);
/// panel ve müşteri uygulaması bildirimleri ile markanın işletme cihazları silinir.
/// </summary>
internal sealed class NotificationsArchivedBrandPurger(NotificationsDbContext db) : IArchivedBrandPurger
{
    private const string EmptyPayload = "{}";

    public string Name => "Notifications";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        await db.Outbox
            .Where(m => m.BrandId == brandId && m.Status == NotificationStatus.Pending)
            .ExecuteUpdateAsync(s => s.SetProperty(m => m.Status, NotificationStatus.Cancelled), ct);
        var cleared = await db.Outbox
            .Where(m => m.BrandId == brandId && (m.RecipientPhone != null || m.RenderedBody != null || m.Payload != EmptyPayload))
            .ExecuteUpdateAsync(
                s => s.SetProperty(m => m.RecipientPhone, (string?)null).SetProperty(m => m.RenderedBody, (string?)null).SetProperty(m => m.Payload, EmptyPayload),
                ct);
        return cleared
            + await db.InAppNotifications.Where(n => n.BrandId == brandId).ExecuteDeleteAsync(ct)
            + await db.CustomerNotifications.Where(n => n.BrandId == brandId).ExecuteDeleteAsync(ct)
            + await db.Devices.Where(d => d.BrandId == brandId).ExecuteDeleteAsync(ct);
    }
}
