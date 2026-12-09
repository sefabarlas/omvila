using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Customers.Domain;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Customers.Infrastructure;

/// <summary><see cref="ICustomerVisitIntervals"/>: ziyaret günleri Scheduling.Contracts'tan toplu okunur, kural <see cref="UsualVisitInterval"/>.</summary>
internal sealed class CustomerVisitIntervals(CustomersDbContext db, CustomerRegistry registry, IAppointmentQueries appointments)
    : ICustomerVisitIntervals
{
    private const int BatchSize = 500;

    public async Task RecomputeAsync(Guid brandId, Guid brandCustomerId, CancellationToken ct)
    {
        var card = await registry.ResolveMergedAsync(
            await db.BrandCustomers.SingleOrDefaultAsync(b => b.Id == brandCustomerId && b.BrandId == brandId, ct), ct);
        if (card is null || !card.IsActive)
        {
            return;
        }

        await ApplyAsync(brandId, [card], ct);
        await db.SaveChangesAsync(ct);
    }

    public async Task<int> RecomputeBrandAsync(Guid brandId, CancellationToken ct)
    {
        // Ziyaret sayacı eşiğin altındaki kart hesaplanmaz; önceden değeri olan kart (ör. geri alınmış ziyaret) boşaltılır.
        var cards = await db.BrandCustomers
            .Where(b => b.BrandId == brandId && b.MergedIntoId == null && b.AnonymizedUtc == null
                && (b.VisitCount >= PlatformDefaults.RebookMinVisits || b.UsualVisitIntervalDays != null))
            .OrderBy(b => b.Id)
            .ToListAsync(ct);
        foreach (var batch in cards.Chunk(BatchSize))
        {
            await ApplyAsync(brandId, batch, ct);
        }

        await db.SaveChangesAsync(ct);
        return cards.Count;
    }

    private async Task ApplyAsync(Guid brandId, IReadOnlyCollection<BrandCustomer> cards, CancellationToken ct)
    {
        var days = await appointments.GetRecentVisitDaysAsync(
            brandId, [.. cards.Select(c => c.Id)], PlatformDefaults.RebookIntervalSampleSize, ct);
        foreach (var card in cards)
        {
            card.RecomputeUsualVisitInterval(days.TryGetValue(card.Id, out var visitDays) ? visitDays : []);
        }
    }
}
