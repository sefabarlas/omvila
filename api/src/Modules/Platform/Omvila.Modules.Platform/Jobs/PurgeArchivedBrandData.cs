using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Jobs;

/// <summary>
/// PurgeArchivedBrandData (kisisel-veri-envanteri.md § 7 E5, § 8; veri işleme eki varsayım 5; günlük, idempotent). Marka arşivlendikten
/// (<see cref="Domain.Subscription.BrandArchivedUtc"/>) ArchivedBrandDeletionDays sonra salonun müşteri ve personel verisi, ürün sahibi
/// kararıyla (2026-12-19) KVKK silmesiyle aynı yoldan anonimleşir: kayıtlı her <see cref="IArchivedBrandPurger"/> markanın kiracı
/// bağlamında çağrılır. İşlem tutarları anonim kalır; OMVILA'nın kendi abonelik, fatura ve denetim kayıtları ile rıza kayıtları (H-03)
/// dokunulmaz. Marka başına bir kez (<see cref="Domain.Subscription.BrandDataErasedUtc"/>) ve <c>AuditLog(Anonymize, Brand)</c>;
/// günlüğe yalnız sayı yazılır.
/// </summary>
internal sealed partial class PurgeArchivedBrandData(
    PlatformDbContext db,
    IDbSession session,
    IEnumerable<IArchivedBrandPurger> purgers,
    IAuditLog audit,
    IClock clock,
    IOptions<PlatformOptions> options,
    ILogger<PurgeArchivedBrandData> logger) : IPeriodicJob
{
    public string Key => "PurgeArchivedBrandData";

    // Kural: kisisel-veri-envanteri.md § 7 E5 (arşivden ArchivedBrandDeletionDays sonra anonimleştirme)
    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var days = options.Value.ArchivedBrandDeletionDays;
        var cutoff = now - Duration.FromDays(days);
        var due = await db.Subscriptions
            .Where(s => s.BrandArchivedUtc != null && s.BrandArchivedUtc <= cutoff && s.BrandDataErasedUtc == null)
            .ToListAsync(ct);
        foreach (var subscription in due.Where(s => s.IsDueForBrandDataErasure(now, days)))
        {
            var brandId = subscription.BrandId;
            await session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);
            var counts = new Dictionary<string, object?>(StringComparer.Ordinal);
            foreach (var purger in purgers)
            {
                counts[purger.Name] = await purger.PurgeAsync(brandId, now, ct);
            }

            await session.SetTenantAsync(TenantScope.Platform, ct);
            subscription.MarkBrandDataErased(now);
            counts["reason"] = "ArchivedBrandDeletion";
            await audit.WriteAsync(new AuditEntry(brandId, AuditActorType.System, null, AuditAction.Anonymize, "Brand", brandId, counts), ct);
            LogErased(logger, brandId);
        }

        await db.SaveChangesAsync(ct);
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Customer and staff data of archived brand {BrandId} anonymized")]
    private static partial void LogErased(ILogger logger, Guid brandId);
}
