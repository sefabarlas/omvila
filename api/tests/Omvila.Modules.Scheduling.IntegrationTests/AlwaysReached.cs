using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Scheduling.IntegrationTests;

internal sealed class AlwaysReached : IDepositRequestReach, ICustomerMessageStatus
{
    public Task<IReadOnlySet<Guid>> GetReachedAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct) =>
        Task.FromResult<IReadOnlySet<Guid>>(appointmentIds.ToHashSet());

    public Task<IReadOnlyDictionary<Guid, string>> GetUndeliveredAsync(Guid brandId, IReadOnlyCollection<Guid> appointmentIds, CancellationToken ct) =>
        Task.FromResult<IReadOnlyDictionary<Guid, string>>(new Dictionary<Guid, string>());

    public Task<CustomerLastNotification?> GetLastAsync(Guid brandId, string phoneE164, CancellationToken ct) =>
        Task.FromResult<CustomerLastNotification?>(null);
}
