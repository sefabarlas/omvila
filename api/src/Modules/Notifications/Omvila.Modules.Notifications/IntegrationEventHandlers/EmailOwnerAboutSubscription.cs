using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Abonelik e-postaları (bildirimler.md § E-posta): owner.trial_ending, owner.subscription_payment_failed ve yaşam döngüsü (T-143:
/// salt okunur, salt okunurdan önceki son gün, iptal, arşivden önce uyarı). Alıcı işletmenin
/// e-postasıdır (AyarlarIsletme); yoksa gönderilmez. Gönderim hatası istisna olarak işleyiciyi yeniden denetir (outbox geri çekilmesi).
/// Günler OMVILA'nın faturalama takviminde (Europe/Istanbul).
/// </summary>
internal sealed class EmailOwnerAboutSubscription(
    IDbSession session, IBrandBilling brands, IEmailSender email, IOptions<EmailOptions> options, IClock clock)
    : IIntegrationEventHandler<SubscriptionTrialEnding>, IIntegrationEventHandler<SubscriptionPastDue>, IIntegrationEventHandler<SubscriptionReadOnly>,
      IIntegrationEventHandler<SubscriptionReadOnlySoon>, IIntegrationEventHandler<SubscriptionCancelled>, IIntegrationEventHandler<SubscriptionArchiveSoon>,
      IIntegrationEventHandler<BrandClosureRequested>, IIntegrationEventHandler<BrandClosureRejected>
{
    // Kural: bildirimler.md owner.brand_closure_requested — alıcı talep anındaki işletme e-postası (yoksa gönderilmez).
    public async Task HandleAsync(BrandClosureRequested integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (string.IsNullOrWhiteSpace(integrationEvent.NotifyEmail))
        {
            return;
        }

        await session.SetTenantAsync(TenantScope.ForBrand(integrationEvent.BrandId), ct);
        var name = (await brands.GetProfileAsync(integrationEvent.BrandId, ct))?.Name ?? string.Empty;
        await email.SendAsync(
            EmailTemplates.BrandClosureRequested(integrationEvent.NotifyEmail, name, integrationEvent.RequestedUtc, integrationEvent.ArchiveAfterDays), ct);
    }

    public Task HandleAsync(BrandClosureRejected integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(integrationEvent.BrandId, (to, name) => EmailTemplates.BrandClosureRejected(to, name, integrationEvent.Message, Panel()), ct);
    }

    public async Task HandleAsync(SubscriptionTrialEnding integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (await RecipientAsync(integrationEvent.BrandId, ct) is not { } brand)
        {
            return;
        }

        var daysLeft = Math.Max(1, Period.DaysBetween(Today(), integrationEvent.TrialEndsOn));
        await email.SendAsync(
            EmailTemplates.TrialEnding(
                brand.Email!,
                brand.Name,
                integrationEvent.PlanSelected ? integrationEvent.PlanName : null,
                integrationEvent.TrialDays,
                integrationEvent.TrialEndsOn,
                daysLeft,
                integrationEvent.PastDueGraceDays,
                Panel()),
            ct);
    }

    public async Task HandleAsync(SubscriptionPastDue integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        if (await RecipientAsync(integrationEvent.BrandId, ct) is not { } brand)
        {
            return;
        }

        var today = Today();
        var graceDay = Math.Max(1, Period.DaysBetween(integrationEvent.PastDueSince, today) + 1);
        await email.SendAsync(
            EmailTemplates.PaymentFailed(
                brand.Email!, brand.Name, integrationEvent.PlanSelected ? integrationEvent.PlanName : null, integrationEvent.PeriodStart, today, integrationEvent.ReadOnlyOn, graceDay, Panel()),
            ct);
    }

    public Task HandleAsync(SubscriptionReadOnly integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        return SendAsync(
            e.BrandId,
            (to, name) => EmailTemplates.ReadOnly(to, name, Today(), e.CancelsOn, e.TransferCode, e.AccountHolderName, e.Iban, e.MatchBusinessDays, Panel()),
            ct);
    }

    public Task HandleAsync(SubscriptionReadOnlySoon integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(
            integrationEvent.BrandId,
            (to, name) => EmailTemplates.ReadOnlySoon(to, name, Today(), integrationEvent.ReadOnlyOn, integrationEvent.TransferCode, Panel()),
            ct);
    }

    public Task HandleAsync(SubscriptionCancelled integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(
            integrationEvent.BrandId, (to, name) => EmailTemplates.Cancelled(to, name, integrationEvent.ArchivesOn, Panel(), integrationEvent.OnRequest), ct);
    }

    public Task HandleAsync(SubscriptionArchiveSoon integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        return SendAsync(integrationEvent.BrandId, (to, name) => EmailTemplates.ArchiveSoon(to, name, Today(), integrationEvent.ArchivesOn, Panel()), ct);
    }

    private async Task SendAsync(Guid brandId, Func<string, string, EmailMessage> build, CancellationToken ct)
    {
        if (await RecipientAsync(brandId, ct) is { } brand)
        {
            await email.SendAsync(build(brand.Email!, brand.Name), ct);
        }
    }

    private async Task<BrandBillingProfile?> RecipientAsync(Guid brandId, CancellationToken ct)
    {
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        var brand = await brands.GetProfileAsync(brandId, ct);
        return string.IsNullOrWhiteSpace(brand?.Email) ? null : brand;
    }

    private LocalDate Today() =>
        clock.GetCurrentInstant().InZone(DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).Date;

    private Uri Panel() => new(options.Value.PanelBaseUrl, UriKind.Absolute);
}
