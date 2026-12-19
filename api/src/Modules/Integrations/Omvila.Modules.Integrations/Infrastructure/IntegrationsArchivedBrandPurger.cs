using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Integrations.Calendar;

namespace Omvila.Modules.Integrations.Infrastructure;

/// <summary>
/// Arşivlenen markada Integrations'ın payı (kisisel-veri-envanteri.md § 7 E5): Google Takvim bağlantıları (şifreli jetonlar, hesap
/// e-postası) ve etkinlik eşlemeleri silinir; yenileme jetonu sağlayıcıda da iptal edilir ("Bağlantıyı kes" gibi, en iyi çaba:
/// sağlayıcıya ulaşılamazsa jeton bizde yine silinir). Personelin kendi takvimine yazılmış etkinliklere dokunulmaz.
/// </summary>
internal sealed class IntegrationsArchivedBrandPurger(
    IntegrationsDbContext db, CalendarTokenProtector protector, ICalendarProvider provider) : IArchivedBrandPurger
{
    public string Name => "Integrations";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var links = await db.CalendarLinks.AsNoTracking().Where(l => l.BrandId == brandId).ToListAsync(ct);
        foreach (var link in links.Where(l => l.RefreshTokenEncrypted is not null))
        {
            try
            {
                await provider.RevokeAsync(protector.Unprotect(link.Id, link.RefreshTokenEncrypted!), ct);
            }
            catch (HttpRequestException)
            {
                // Sağlayıcıya ulaşılamadı: jeton aşağıda silinir, Google'daki izin kullanıcının hesabından kaldırılabilir.
            }
        }

        return await db.CalendarSyncs.Where(s => s.BrandId == brandId).ExecuteDeleteAsync(ct)
            + await db.CalendarLinks.Where(l => l.BrandId == brandId).ExecuteDeleteAsync(ct);
    }
}
