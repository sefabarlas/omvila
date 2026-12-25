using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Security;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// owner.credits_low e-postası (bildirimler.md § E-posta "Kontör eşiğin altına inince (push ile birlikte)"): yalnız eşik altına
/// inişte (<see cref="SmsCreditsLow"/>; yetersiz kontörle atlanan her SMS'te değil). İşlenene kadar bakiye eşiğin üstüne
/// çıktıysa veya işletme e-postası yoksa gönderilmez. Push ve bildirim paneli <see cref="NotifyCreditsLow"/>'dadır.
/// owner.credits_exhausted (brif C8, T-144): kontör bittiği için SMS atlandığında (<see cref="SmsCreditsInsufficient"/>, bakiye 0),
/// marka başına günde en çok bir kez (<see cref="OwnerEmailOnce"/>, OMVILA takvimi). Askıdaki markada ikisi de gitmez (T-189).
/// </summary>
internal sealed class EmailCreditsLow(
    IDbSession session,
    IBrandBilling brands,
    ICreditLedger ledger,
    SmsUsage usage,
    OwnerEmailOnce once,
    IBrandSuspensionGate suspension,
    IClock clock,
    IEmailSender email,
    IOptions<EmailOptions> options)
    : IIntegrationEventHandler<SmsCreditsLow>, IIntegrationEventHandler<SmsCreditsInsufficient>
{
    public async Task HandleAsync(SmsCreditsInsufficient integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var brandId = integrationEvent.BrandId;
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        var brand = await brands.GetProfileAsync(brandId, ct);
        if (await ledger.GetBalanceAsync(brandId, ct) > 0 || string.IsNullOrWhiteSpace(brand?.Email) || await suspension.IsSuspendedAsync(brandId, ct))
        {
            return;
        }

        var today = clock.GetCurrentInstant().InZone(DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).Date;
        if (await once.TryClaimAsync(brandId, NotificationEvents.OwnerCreditsExhausted, today, ct))
        {
            await email.SendAsync(EmailTemplates.CreditsExhausted(brand.Email, brand.Name, new Uri(options.Value.PanelBaseUrl, UriKind.Absolute)), ct);
        }
    }

    public async Task HandleAsync(SmsCreditsLow integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var brandId = integrationEvent.BrandId;
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        var balance = Math.Max(0, await ledger.GetBalanceAsync(brandId, ct));
        var brand = await brands.GetProfileAsync(brandId, ct);
        if (balance >= PlatformDefaults.LowCreditThreshold || string.IsNullOrWhiteSpace(brand?.Email) || await suspension.IsSuspendedAsync(brandId, ct))
        {
            return;
        }

        var days = await usage.EstimateDaysLeftAsync(brandId, balance, ct);
        await email.SendAsync(
            EmailTemplates.CreditsLow(brand.Email, brand.Name, balance, days, new Uri(options.Value.PanelBaseUrl, UriKind.Absolute)), ct);
    }
}
