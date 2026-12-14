using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Scheduling.Domain;

namespace Omvila.Modules.Scheduling.Features.Approvals;

/// <summary>
/// "Müşteriye ulaşılamadı" (sözleşme UndeliveredMessage; T-177). Kapora isteği hiçbir kanaldan ulaşmadıysa randevu otomatik iptal
/// olmaz (A5 istisnası): teslim edilemediği kesinse hemen, belirsizse tutma süresi dolunca (<see cref="HoldExpiry"/>) gösterilir.
/// </summary>
internal sealed class UndeliveredMessages(ICustomerMessageStatus messages, IDepositRequestReach reach)
{
    public async Task<IReadOnlyDictionary<Guid, UndeliveredMessageView>> GetAsync(
        Guid brandId, IReadOnlyCollection<Appointment> appointments, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(appointments);
        var result = new Dictionary<Guid, UndeliveredMessageView>();
        if (appointments.Count == 0)
        {
            return result;
        }

        var undelivered = await messages.GetUndeliveredAsync(brandId, [.. appointments.Select(a => a.Id)], ct);
        var deposits = appointments.Where(a => a.DisplayStatus == DisplayStatus.DepositPending).Select(a => a.Id).ToList();
        var reached = deposits.Count == 0 ? new HashSet<Guid>() : await reach.GetReachedAsync(brandId, deposits, ct);
        foreach (var appointment in appointments)
        {
            var failed = undelivered.GetValueOrDefault(appointment.Id);
            var unreachedDeposit = appointment.DisplayStatus == DisplayStatus.DepositPending && !reached.Contains(appointment.Id)
                && (appointment.HoldExpiresUtc is null || string.Equals(failed, NotificationEvents.DepositAwaiting, StringComparison.Ordinal));
            if (unreachedDeposit)
            {
                result[appointment.Id] = new UndeliveredMessageView(NotificationEvents.DepositAwaiting, AutoCancelDisabled: true);
            }
            else if (failed is not null)
            {
                result[appointment.Id] = new UndeliveredMessageView(failed, AutoCancelDisabled: false);
            }
        }

        return result;
    }
}
