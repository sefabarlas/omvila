using Microsoft.EntityFrameworkCore;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Infrastructure;

namespace Omvila.Modules.Scheduling.IntegrationEventHandlers;

/// <summary>
/// İşletmeye onay bildirimi yazılınca (Notifications <see cref="AppointmentStaffNotified"/>) randevu geçmişine
/// "İşletmeye bildirim gönderildi" anı kaydedilir (<see cref="AppointmentStaffNotification"/>; ilk bildirim kalır). Kendi
/// transaction'ında, markanın kiracı bağlamında; randevu satırına (ve sürümüne) dokunmaz.
/// </summary>
internal sealed class RecordStaffNotification(SchedulingDbContext db, IDbSession session) : IIntegrationEventHandler<AppointmentStaffNotified>
{
    public async Task HandleAsync(AppointmentStaffNotified integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        await session.SetTenantAsync(TenantScope.ForBrand(integrationEvent.BrandId), ct);
        var exists = await db.AppointmentStaffNotifications.AnyAsync(n => n.AppointmentId == integrationEvent.AppointmentId, ct);
        if (exists || !await db.Appointments.AnyAsync(a => a.Id == integrationEvent.AppointmentId, ct))
        {
            return;
        }

        db.AppointmentStaffNotifications.Add(
            AppointmentStaffNotification.Record(integrationEvent.BrandId, integrationEvent.AppointmentId, integrationEvent.NotifiedUtc));
        await db.SaveChangesAsync(ct);
    }
}
