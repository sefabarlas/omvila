using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// owner.unanswered_requests (brif C10, T-147): dün onay süresi dolduğu için iptal olan talepler işletme e-postasına, marka ve gün
/// başına bir kez (<see cref="OwnerEmailOnce"/>). Müşteri adı "Ad S." (Customers.Contracts <see cref="ICustomerDirectory"/>);
/// kart bulunamazsa satır "Müşteri" yazar. İşletme e-postası yoksa gönderilmez.
/// </summary>
internal sealed class EmailUnansweredRequests(
    IDbSession session, IBrandBilling brands, ICustomerDirectory customers, OwnerEmailOnce once, IEmailSender email, IOptions<EmailOptions> options)
    : IIntegrationEventHandler<UnansweredRequestsDigestReady>
{
    public async Task HandleAsync(UnansweredRequestsDigestReady integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        await session.SetTenantAsync(TenantScope.ForBrand(e.BrandId), ct);
        var brand = await brands.GetProfileAsync(e.BrandId, ct);
        if (e.Requests.Count == 0 || string.IsNullOrWhiteSpace(brand?.Email) || DateTimeZoneProviders.Tzdb.GetZoneOrNull(e.TimeZoneId) is not { } zone
            || !await once.TryClaimAsync(e.BrandId, NotificationEvents.OwnerUnansweredRequests, e.Day, ct))
        {
            return;
        }

        var names = await customers.GetDisplayInfoAsync(e.BrandId, [.. e.Requests.Select(r => r.BrandCustomerId).Distinct()], ct);
        var rows = e.Requests
            .Select(r => new UnansweredRequestRow(
                names.TryGetValue(r.BrandCustomerId, out var c) ? StaffText.ShortName(c.FullName) : "Müşteri",
                string.Join(", ", r.ServiceNames),
                r.StartUtc.InZone(zone).LocalDateTime))
            .ToList();
        await email.SendAsync(EmailTemplates.UnansweredRequests(brand.Email, brand.Name, e.Day, rows, new Uri(options.Value.PanelBaseUrl, UriKind.Absolute)), ct);
    }
}
