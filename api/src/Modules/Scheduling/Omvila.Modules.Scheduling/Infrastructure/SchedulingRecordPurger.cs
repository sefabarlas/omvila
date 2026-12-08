using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.SharedKernel;

namespace Omvila.Modules.Scheduling.Infrastructure;

/// <summary>
/// Scheduling'in imha payı (T-169 E2): müşteri kartına bağlanmamış kapıda sıra bileti (ad, telefon) sıra gününden
/// WalkInTicketRetentionDays sonra silinir. Karta bağlı bilet kartla birlikte anonimleşir (<see cref="CustomerDataParticipant"/>).
/// </summary>
internal sealed class SchedulingRecordPurger(SchedulingDbContext db) : IExpiredRecordPurger
{
    public string Name => "Scheduling";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var cutoff = now.InUtc().Date.PlusDays(-PlatformDefaults.WalkInTicketRetentionDays);
        return await db.WalkInTickets.Where(t => t.BrandCustomerId == null && t.QueueDate < cutoff).ExecuteDeleteAsync(ct);
    }
}
