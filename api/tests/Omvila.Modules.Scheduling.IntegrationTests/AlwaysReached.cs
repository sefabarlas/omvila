using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Scheduling.IntegrationTests;

internal sealed class AlwaysReached : IDepositRequestReach
{
    public Task<IReadOnlySet<Guid>> GetReachedAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct) =>
        Task.FromResult<IReadOnlySet<Guid>>(appointmentIds.ToHashSet());
}
