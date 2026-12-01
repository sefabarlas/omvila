using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// owner.weekly_summary (brif C9, T-146): geçen haftanın ve önceki haftanın randevu sayıları (Scheduling.Contracts
/// <see cref="IAppointmentQueries.ListForReportAsync"/>; taslak ve iptal dışı) ve net tahsilatı (Sales.Contracts
/// <see cref="ICollectionQueries"/>, şube başına). Marka ve hafta başına bir kez (<see cref="OwnerEmailOnce"/>); işletme e-postası
/// yoksa veya gönderimden önce özet kapatıldıysa gönderilmez.
/// </summary>
internal sealed class EmailWeeklySummary(
    IDbSession session,
    ITenantQueries tenants,
    IBrandBilling brands,
    IAppointmentQueries appointments,
    ICollectionQueries collections,
    OwnerEmailOnce once,
    IEmailSender email,
    IOptions<EmailOptions> options) : IIntegrationEventHandler<BrandWeeklySummaryDue>
{
    public async Task HandleAsync(BrandWeeklySummaryDue integrationEvent, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(integrationEvent);
        var brandId = integrationEvent.BrandId;
        await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
        var settings = await tenants.GetNotificationSettingsAsync(brandId, ct);
        var brand = await brands.GetProfileAsync(brandId, ct);
        if (settings is not { WeeklySummaryEmailEnabled: true } || string.IsNullOrWhiteSpace(brand?.Email)
            || DateTimeZoneProviders.Tzdb.GetZoneOrNull(integrationEvent.TimeZoneId) is not { } zone)
        {
            return;
        }

        var weekStart = integrationEvent.WeekStart;
        if (!await once.TryClaimAsync(brandId, NotificationEvents.OwnerWeeklySummary, weekStart, ct))
        {
            return;
        }

        var branchIds = (await tenants.GetSummaryAsync(brandId, null, ct))?.Branches.Select(b => b.Id).ToList() ?? [];
        var current = await FiguresAsync(brandId, branchIds, zone, weekStart, ct);
        var previous = await FiguresAsync(brandId, branchIds, zone, weekStart.PlusDays(-7), ct);
        await email.SendAsync(
            EmailTemplates.WeeklySummary(brand.Email, brand.Name, weekStart, current, previous, new Uri(options.Value.PanelBaseUrl, UriKind.Absolute)), ct);
    }

    private async Task<WeeklyFigures> FiguresAsync(Guid brandId, IReadOnlyList<Guid> branchIds, DateTimeZone zone, LocalDate weekStart, CancellationToken ct)
    {
        var from = zone.AtStartOfDay(weekStart).ToInstant();
        var to = zone.AtStartOfDay(weekStart.PlusDays(7)).ToInstant();
        var rows = await appointments.ListForReportAsync(brandId, null, from, to, ct);
        long collected = 0;
        foreach (var branchId in branchIds)
        {
            collected += await collections.GetNetCollectedAsync(brandId, branchId, from, to, ct);
        }

        return new WeeklyFigures(
            rows.Count,
            rows.Count(r => string.Equals(r.Status, "Completed", StringComparison.Ordinal)),
            rows.Count(r => string.Equals(r.Status, "NoShow", StringComparison.Ordinal)),
            collected);
    }
}
