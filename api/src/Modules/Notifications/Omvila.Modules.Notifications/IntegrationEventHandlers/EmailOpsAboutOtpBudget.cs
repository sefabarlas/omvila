using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Platform geneli OTP SMS bütçesi alarmını OMVILA ekibine e-postayla iletir (T-167). Tekrarı Identity önler (pencere ve düzey
/// başına pencere süresinde bir olay); işleyici aynı olay için ikinci kez çağrılmaz. <c>Platform:OpsAlertEmail</c> boşsa
/// e-posta gitmez: alarm Identity'nin Critical günlüğündedir.
/// </summary>
internal sealed class EmailOpsAboutOtpBudget(IEmailSender email, IOptions<OpsAlertOptions> options)
    : IIntegrationEventHandler<OtpBudgetAlertRaised>
{
    public async Task HandleAsync(OtpBudgetAlertRaised integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var to = options.Value.OpsAlertEmail;
        if (string.IsNullOrWhiteSpace(to))
        {
            return;
        }

        await email.SendAsync(OpsEmailTemplates.OtpBudget(to, integrationEvent), ct);
    }
}
