using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.IntegrationEventHandlers;

/// <summary>
/// A11 → olağan ziyaret aralığı (dilim-07-tekrar-randevu.md § Olağan aralık): tamamlanan randevudan sonra kartın aralığı randevu
/// geçmişinden yeniden hesaplanır. Olay commit'ten sonra işlendiği için tamamlanan randevu sorguda görünür.
/// </summary>
internal sealed class RecomputeUsualVisitInterval(IDbSession session, ICustomerVisitIntervals intervals) : IIntegrationEventHandler<AppointmentCompleted>
{
    public async Task HandleAsync(AppointmentCompleted integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        await session.SetTenantAsync(TenantScope.ForBrand(integrationEvent.BrandId), ct);
        await intervals.RecomputeAsync(integrationEvent.BrandId, integrationEvent.BrandCustomerId, ct);
    }
}
