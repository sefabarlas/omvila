using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// OMVILA ekibine iş bildirimleri (T-180; bildirimler.md § OMVILA ekibine iş bildirimleri): yeni işletme kaydı ve onay kuyruğuna
/// düşen işler (havale bildirimi, SMS başlığı başvurusu, işletmeyi kapatma talebi). Alıcı <c>Platform:OpsAlertEmail</c>; boşsa
/// e-posta gitmez. İşletmeye giden e-postalardan ayrı işleyicidir (outbox işleyici başına bir kez çalıştırır). Sahibin adı ve
/// telefonu yalnız kayıt e-postasına yazılır, günlüğe yazılmaz. Gönderim hatası istisna olarak yeniden denetilir.
/// </summary>
internal sealed class EmailOpsAboutTeamEvents(
    IDbSession session, IBrandBilling brands, IBrandOwnerDirectory owners, IEmailSender email, IOptions<OpsAlertOptions> options)
    : IIntegrationEventHandler<BrandSignedUp>, IIntegrationEventHandler<PaymentNoticeSubmitted>,
      IIntegrationEventHandler<SmsSenderRequested>, IIntegrationEventHandler<BrandClosureRequested>
{
    private const string QueuePath = "onay";

    public async Task HandleAsync(BrandSignedUp integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (Recipient() is not { } to)
        {
            return;
        }

        // Sahip bilgisi markalar üstüdür: platform okuma servisi (ADR-0006).
        await session.SetTenantAsync(TenantScope.Platform, ct);
        var ownersById = await owners.GetOwnersAsync([integrationEvent.BrandId], ct);
        await email.SendAsync(
            OpsEmailTemplates.BrandSignedUp(
                to,
                integrationEvent,
                IndustryNames.For(integrationEvent.IndustryCode),
                ownersById.GetValueOrDefault(integrationEvent.BrandId),
                options.Value.AdminLink($"markalar/{integrationEvent.BrandId}")),
            ct);
    }

    public async Task HandleAsync(PaymentNoticeSubmitted integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (Recipient() is not { } to)
        {
            return;
        }

        var link = integrationEvent.NoticeId == Guid.Empty
            ? options.Value.AdminLink(QueuePath)
            : options.Value.AdminLink($"onay/havale/{integrationEvent.NoticeId}");
        await email.SendAsync(
            OpsEmailTemplates.PaymentNoticeSubmitted(to, await BrandNameAsync(integrationEvent.BrandId, ct), integrationEvent, link), ct);
    }

    public async Task HandleAsync(SmsSenderRequested integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (Recipient() is not { } to)
        {
            return;
        }

        await email.SendAsync(
            OpsEmailTemplates.SmsSenderRequested(
                to, await BrandNameAsync(integrationEvent.BrandId, ct), integrationEvent.Name, options.Value.AdminLink(QueuePath)),
            ct);
    }

    public async Task HandleAsync(BrandClosureRequested integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (Recipient() is not { } to)
        {
            return;
        }

        await email.SendAsync(
            OpsEmailTemplates.BrandClosureRequested(
                to, await BrandNameAsync(integrationEvent.BrandId, ct), integrationEvent, options.Value.AdminLink(QueuePath)),
            ct);
    }

    private string? Recipient() => string.IsNullOrWhiteSpace(options.Value.OpsAlertEmail) ? null : options.Value.OpsAlertEmail;

    private async Task<string> BrandNameAsync(Guid brandId, CancellationToken ct)
    {
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        return (await brands.GetProfileAsync(brandId, ct))?.Name ?? string.Empty;
    }
}
