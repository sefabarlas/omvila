using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;

namespace Omvila.Modules.Notifications;

/// <summary><see cref="IUserAppDataEraser"/>: markanın bağlamında yalnız o markanın satırları görünür (RLS).</summary>
internal sealed class UserAppDataEraser(NotificationsDbContext db) : IUserAppDataEraser
{
    // Kural: sözleşme manageDeleteAccount (uygulama cihazları silinir); T-179
    public async Task EraseAsync(Guid brandId, Guid userId, CancellationToken ct)
    {
        await db.Devices.Where(d => d.BrandId == brandId && d.OwnerType == Device.UserOwner && d.OwnerId == userId).ExecuteDeleteAsync(ct);
        await db.InAppNotifications.Where(n => n.BrandId == brandId && n.UserId == userId).ExecuteDeleteAsync(ct);
        await db.NotificationPreferences.Where(p => p.BrandId == brandId && p.UserId == userId).ExecuteDeleteAsync(ct);
    }
}
