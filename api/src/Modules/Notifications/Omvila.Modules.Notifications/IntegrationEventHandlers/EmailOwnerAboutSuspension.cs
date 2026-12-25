using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Askı e-postaları (bildirimler.md owner.brand_suspended, owner.brand_reopened; dilim-13 kabul kriteri 10): geçiş başına bir e-posta,
/// alıcı işletme e-postası (yoksa gönderilmez). Bildirim tercihlerine bakmaz; salona yazılan notu taşır, iç neden olayda yoktur.
/// </summary>
internal sealed class EmailOwnerAboutSuspension(IDbSession session, IBrandBilling brands, IEmailSender email, IOptions<EmailOptions> options)
    : IIntegrationEventHandler<BrandSuspended>, IIntegrationEventHandler<BrandReopened>
{
    public Task HandleAsync(BrandSuspended integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return SendAsync(
            e.BrandId, (to, name) => SuspensionEmailTemplates.Suspended(to, name, e.SuspendedOn, e.MessageToBrand, e.SubscriptionPaused, Panel()), ct);
    }

    public Task HandleAsync(BrandReopened integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return SendAsync(
            e.BrandId,
            (to, name) => SuspensionEmailTemplates.Reopened(to, name, e.ReopenedOn, e.TrialDaysLeft, e.OnlineBookingOpen, e.UnmarkedAppointmentCount, Panel()),
            ct);
    }

    private async Task SendAsync(Guid brandId, Func<string, string, EmailMessage> build, CancellationToken ct)
    {
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        if (await brands.GetProfileAsync(brandId, ct) is { Email: { } to } brand && !string.IsNullOrWhiteSpace(to))
        {
            await email.SendAsync(build(to, brand.Name), ct);
        }
    }

    private Uri Panel() => new(options.Value.PanelBaseUrl, UriKind.Absolute);
}
