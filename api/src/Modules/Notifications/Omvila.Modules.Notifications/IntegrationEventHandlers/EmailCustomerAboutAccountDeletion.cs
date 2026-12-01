using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>customer.account_deleted.email (brif D5, T-150): uygulamadan hesap silmenin özeti, OMVILA adına, bir kez (olay bir kez yazılır).</summary>
internal sealed class EmailCustomerAboutAccountDeletion(IEmailSender email) : IIntegrationEventHandler<CustomerAccountDeleted>
{
    public Task HandleAsync(CustomerAccountDeleted integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        var day = e.DeletedUtc.InZone(DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).Date;
        return email.SendAsync(CustomerEmailTemplates.AccountDeleted(e.Email, day, e.BrandCount, e.CancelledAppointments), ct);
    }
}
