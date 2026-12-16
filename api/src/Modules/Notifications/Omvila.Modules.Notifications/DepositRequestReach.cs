using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;

namespace Omvila.Modules.Notifications;

internal sealed class DepositRequestReach(NotificationsDbContext db) : IDepositRequestReach
{
    // Kural: durum-makinesi.md A5 istisnası (T-177)
    public async Task<IReadOnlySet<Guid>> GetReachedAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct)
    {
        var ids = appointmentIds.ToList();
        var reached = await db.Outbox.AsNoTracking()
            .Where(m => m.BrandId == brandId && m.EventCode == NotificationEvents.DepositAwaiting
                && m.ReferenceType == NotificationReference.Appointment && m.ReferenceId != null && ids.Contains(m.ReferenceId.Value)
                && m.Status == NotificationStatus.Sent
                && (m.DeliveredUtc != null || m.ChannelUsed != NotificationMessage.WhatsAppChannel))
            .Select(m => m.ReferenceId!.Value)
            .ToListAsync(ct);
        return reached.ToHashSet();
    }
}
