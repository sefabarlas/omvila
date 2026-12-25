using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.Modules.Platform.Contracts;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Askıdan önce yazılıp sessiz saat yüzünden bekleyen personel ve sahip push'ları düşer (durum-makinesi.md § 10 Sistem işleri; T-189).
/// Askıdayken yenisi yazılmaz (<see cref="NotificationOutbox"/>). Müşteri mesajları ve hatırlatmalar değişmez (K5).
/// </summary>
internal sealed class CancelStaffPushOnSuspension(IDbSession session, NotificationsDbContext db) : IIntegrationEventHandler<BrandSuspended>
{
    public async Task HandleAsync(BrandSuspended integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var brandId = integrationEvent.BrandId;
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        await db.Outbox
            .Where(m => m.BrandId == brandId && m.Status == NotificationStatus.Pending && m.RecipientType == Device.UserOwner)
            .ExecuteUpdateAsync(set => set.SetProperty(m => m.Status, NotificationStatus.Cancelled), ct);
    }
}
