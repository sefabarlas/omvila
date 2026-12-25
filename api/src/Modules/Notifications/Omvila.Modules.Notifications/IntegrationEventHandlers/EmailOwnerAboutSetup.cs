using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Integrations.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Kurulum ve bağlantı e-postaları (T-148): owner.welcome (brif C1; işletme e-postası ilk kez girilince, marka başına bir kez;
/// deneme bitişi Platform.Contracts <see cref="ISubscriptionQueries"/>) ve owner.calendar_disconnected (brif C11; personelin
/// Google Takvim bağlantısı koptuğunda; personel adı Identity.Contracts <see cref="IUserNameDirectory"/>). Alıcı işletme e-postası.
/// </summary>
internal sealed class EmailOwnerAboutSetup(
    IDbSession session,
    IBrandBilling brands,
    ITenantQueries tenants,
    ISubscriptionQueries subscriptions,
    IUserNameDirectory users,
    OwnerEmailOnce once,
    IBrandSuspensionGate suspension,
    IEmailSender email,
    IOptions<EmailOptions> options) : IIntegrationEventHandler<BrandEmailAdded>, IIntegrationEventHandler<CalendarLinkDisconnected>
{
    public async Task HandleAsync(BrandEmailAdded integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        await session.SetTenantAsync(TenantScope.ForBrand(e.BrandId), ct);
        var brand = await brands.GetProfileAsync(e.BrandId, ct);
        if (string.IsNullOrWhiteSpace(brand?.Email) || !await once.TryClaimOnceAsync(e.BrandId, NotificationEvents.OwnerWelcome, ct))
        {
            return;
        }

        var banner = await subscriptions.GetBannerAsync(e.BrandId, ct);
        var trialEndsOn = string.Equals(banner?.Status, "Trialing", StringComparison.Ordinal) ? banner?.TrialEndsOn : null;
        await email.SendAsync(EmailTemplates.Welcome(brand.Email, brand.Name, e.BookingUrl, e.Steps, trialEndsOn, Panel()), ct);
    }

    public async Task HandleAsync(CalendarLinkDisconnected integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var e = integrationEvent;
        await session.SetTenantAsync(TenantScope.ForBrand(e.BrandId), ct);
        var brand = await brands.GetProfileAsync(e.BrandId, ct);
        // Kural: durum-makinesi.md § 10 Sistem işleri (askıda sahip bildirimi gitmez)
        if (string.IsNullOrWhiteSpace(brand?.Email) || await suspension.IsSuspendedAsync(e.BrandId, ct))
        {
            return;
        }

        var zoneId = (await tenants.GetNotificationSettingsAsync(e.BrandId, ct))?.TimeZoneId ?? PlatformDefaults.DefaultTimeZoneId;

        // Kullanıcı adı servisi yalnız platform bağlamında okunur (ADR-0006); ad için kısa süre platforma geçilir.
        await session.SetTenantAsync(TenantScope.Platform, ct);
        var names = await users.GetAsync([e.UserId], ct);
        await session.SetTenantAsync(TenantScope.ForBrand(e.BrandId), ct);
        var staffName = names.TryGetValue(e.UserId, out var user) && !string.IsNullOrWhiteSpace(user.FullName) ? user.FullName : "Personel";
        var since = e.DisconnectedUtc.InZone(DateTimeZoneProviders.Tzdb.GetZoneOrNull(zoneId) ?? DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).LocalDateTime;
        await email.SendAsync(EmailTemplates.CalendarDisconnected(brand.Email, brand.Name, staffName, e.AccountEmailMasked, since, Panel()), ct);
    }

    private Uri Panel() => new(options.Value.PanelBaseUrl, UriKind.Absolute);
}
