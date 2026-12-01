using NodaTime;
using Omvila.Modules.Customers.Domain;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Scheduling.Contracts;

namespace Omvila.Modules.Customers.Features.Customers;

/// <summary>
/// CustomerSummary'nin başka modüllerden gelen alanları, toplu ve modül sözleşmeleri üzerinden: yaklaşan randevu ve son ziyaretin
/// gelmedi günü (Scheduling <see cref="IAppointmentQueries"/>), "Paketli" sistem etiketi (Sales <see cref="ICustomerPackageBadges"/>;
/// alan-modeli.md § Tag, T-137).
/// </summary>
internal sealed class CustomerSummaryDetails(IAppointmentQueries appointments, ICustomerPackageBadges packages, IClock clock)
{
    public async Task<IReadOnlyList<CustomerSummaryResponse>> FillAsync(
        Guid brandId, IReadOnlyList<CustomerSummaryResponse> items, CustomerViewContext view, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(items);
        ArgumentNullException.ThrowIfNull(view);
        if (items.Count == 0)
        {
            return items;
        }

        var ids = items.Select(i => i.Id).ToList();
        var next = await appointments.GetNextAppointmentsAsync(brandId, ids, clock.GetCurrentInstant(), ct);
        var noShows = await appointments.GetLastNoShowsAsync(brandId, ids, ct);
        var withPackage = await packages.ListCustomersWithActivePackageAsync(brandId, ids, ct);
        return [.. items.Select(i => i with
        {
            NextAppointmentUtc = next.TryGetValue(i.Id, out var at) ? at : i.NextAppointmentUtc,
            LastVisitNoShowOn = noShows.TryGetValue(i.Id, out var noShow) ? noShow.InZone(view.Zone).Date : null,
            Tags = withPackage.Contains(i.Id) ? CustomerSegments.WithPackageTag(i.Tags) : i.Tags,
        })];
    }
}
