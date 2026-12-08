using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Customers.Domain;

namespace Omvila.Modules.Customers.Infrastructure;

/// <summary>
/// Customers'ın imha payı (T-169 E4): onaylanmadan süresi dolan CSV önizlemesinin satırları (ad, telefon, not) silinir.
/// Özet sayılar ve satır hata kodları kalır (kişisel veri taşımaz); onaylama yine 409 <c>hold_expired</c> döner.
/// </summary>
internal sealed class CustomersRecordPurger(CustomersDbContext db) : IExpiredRecordPurger
{
    public string Name => "Customers";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct) =>
        await db.CustomerImports
            .Where(i => i.Status != CustomerImportStatus.Committed && i.ExpiresUtc <= now && i.RowsJson != null)
            .ExecuteUpdateAsync(s => s.SetProperty(i => i.RowsJson, (string?)null), ct);
}
