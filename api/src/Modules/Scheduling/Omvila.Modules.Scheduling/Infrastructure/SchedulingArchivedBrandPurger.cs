using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;

namespace Omvila.Modules.Scheduling.Infrastructure;

/// <summary>
/// Arşivlenen markada Scheduling'in payı (kisisel-veri-envanteri.md § 7 E5): karta bağlı olmayan kapıda sıra biletleri (ad, telefon)
/// silinir. Randevu, seri, bekleme kaydı ve karta bağlı bilet kartın anonimleşmesiyle (<see cref="CustomerDataParticipant"/>) gider.
/// </summary>
internal sealed class SchedulingArchivedBrandPurger(SchedulingDbContext db) : IArchivedBrandPurger
{
    public string Name => "Scheduling";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct) =>
        await db.WalkInTickets.Where(t => t.BrandId == brandId && t.BrandCustomerId == null).ExecuteDeleteAsync(ct);
}
