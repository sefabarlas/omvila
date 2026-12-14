using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.Modules.Notifications.Jobs;

namespace Omvila.Modules.Notifications;

internal sealed class CustomerMessageStatus(NotificationsDbContext db) : ICustomerMessageStatus
{
    // Kural: acik-sorular.md T-176 (8) (f), T-177 (a)
    public async Task<IReadOnlyDictionary<Guid, string>> GetUndeliveredAsync(
        Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct)
    {
        var ids = appointmentIds.ToList();
        var settled = await ToCustomer(brandId)
            .Where(m => m.ReferenceType == NotificationReference.Appointment && m.ReferenceId != null && ids.Contains(m.ReferenceId.Value)
                && (m.Status == NotificationStatus.Sent || m.Status == NotificationStatus.Failed
                    || (m.Status == NotificationStatus.Skipped && m.FailureReason == DispatchNotifications.InsufficientCredits)))
            .Select(m => new { Id = m.ReferenceId!.Value, m.EventCode, m.Status, m.ScheduledUtc, m.CreatedUtc })
            .ToListAsync(ct);
        return settled
            .GroupBy(m => m.Id)
            .Select(g => g.OrderByDescending(m => m.ScheduledUtc).ThenByDescending(m => m.CreatedUtc).First())
            .Where(m => m.Status != NotificationStatus.Sent)
            .ToDictionary(m => m.Id, m => m.EventCode);
    }

    public async Task<CustomerLastNotification?> GetLastAsync(Guid brandId, string phoneE164, CancellationToken ct)
    {
        var last = await ToCustomer(brandId)
            .Where(m => m.RecipientPhone == phoneE164 && m.Status == NotificationStatus.Sent && m.ChannelUsed != null)
            .OrderByDescending(m => m.ScheduledUtc)
            .Select(m => new { m.ChannelUsed, m.DeliveredUtc, m.ScheduledUtc })
            .FirstOrDefaultAsync(ct);
        return last is null ? null : new CustomerLastNotification(last.ChannelUsed!, last.DeliveredUtc is null ? "Sent" : "Delivered", last.ScheduledUtc);
    }

    // Telefonu olan satır müşterinindir: işletme kullanıcısına push ve e-posta satırlarında telefon yoktur.
    private IQueryable<NotificationMessage> ToCustomer(Guid brandId) =>
        db.Outbox.AsNoTracking().Where(m => m.BrandId == brandId && m.RecipientPhone != null);
}
