using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Notifications.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Infrastructure;

/// <summary>
/// Notifications'ın imha payı (T-169; sureler-ve-ayarlar.md § KVKK ve saklama): sonuçlanmış bildirim satırının alıcı telefonu,
/// değerleri ve metni OutboxRetentionDays sonra boşalır (satır, durum, kanal ve kontör sayacı kalır); panel ve müşteri
/// uygulaması bildirimleri NotificationInboxRetentionDays, pasif push cihazları son görülmeden InactiveDeviceRetentionDays
/// sonra silinir.
/// </summary>
internal sealed class NotificationsRecordPurger(NotificationsDbContext db) : IExpiredRecordPurger
{
    public string Name => "Notifications";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var outbox = now - Duration.FromDays(PlatformDefaults.OutboxRetentionDays);
        var inbox = now - Duration.FromDays(PlatformDefaults.NotificationInboxRetentionDays);
        var devices = now - Duration.FromDays(PlatformDefaults.InactiveDeviceRetentionDays);
        var cleared = await db.Outbox
            .Where(m => m.Status != NotificationStatus.Pending && m.CreatedUtc < outbox
                && (m.RecipientPhone != null || m.RenderedBody != null || m.Payload != EmptyPayload))
            .ExecuteUpdateAsync(
                s => s.SetProperty(m => m.RecipientPhone, (string?)null).SetProperty(m => m.RenderedBody, (string?)null).SetProperty(m => m.Payload, EmptyPayload),
                ct);
        return cleared
            + await db.InAppNotifications.Where(n => n.CreatedUtc < inbox).ExecuteDeleteAsync(ct)
            + await db.CustomerNotifications.Where(n => n.CreatedUtc < inbox).ExecuteDeleteAsync(ct)
            + await db.Devices.Where(d => !d.IsActive && d.LastSeenUtc < devices).ExecuteDeleteAsync(ct);
    }

    private const string EmptyPayload = "{}";
}
