using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Customers.Features.Deletion;

namespace Omvila.Modules.Customers.Infrastructure;

/// <summary>
/// Arşivlenen markada Customers'ın payı (kisisel-veri-envanteri.md § 7 E5): markanın bütün müşteri kartları (birleştirmede arşivlenen
/// kaynak kartlar dahil) KVKK silmesiyle aynı yoldan anonimleşir (<see cref="CardAnonymizer"/>; randevu, ödeme, paket, değerlendirme
/// katılımcıları aynı transaction'da), içe ve dışa aktarma kayıtları ile müşteri uygulamasındaki "Salonlarım" bağları silinir.
/// Rıza kayıtları (H-03) ve KVKK silme talepleri (maskeli ad; ispat) kalır.
/// </summary>
internal sealed class CustomersArchivedBrandPurger(CustomersDbContext db, CardAnonymizer anonymizer) : IArchivedBrandPurger
{
    public string Name => "Customers";

    // Kural: guvenlik-kvkk.md § Anonimleştirme; veri işleme eki varsayım 5
    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var cards = await db.BrandCustomers.Where(b => b.BrandId == brandId && b.AnonymizedUtc == null).OrderBy(b => b.Id).ToListAsync(ct);
        foreach (var card in cards)
        {
            await anonymizer.AnonymizeAsync(card, now, ct);
        }

        var imports = await db.CustomerImports.Where(i => i.BrandId == brandId).ExecuteDeleteAsync(ct);
        var exports = await db.DataExports.Where(e => e.BrandId == brandId).ExecuteDeleteAsync(ct);
        var saved = await db.SavedBrands.Where(s => s.BrandId == brandId).ExecuteDeleteAsync(ct);
        return cards.Count + imports + exports + saved;
    }
}
