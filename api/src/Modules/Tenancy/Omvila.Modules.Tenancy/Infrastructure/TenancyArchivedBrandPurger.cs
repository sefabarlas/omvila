using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Files;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Tenancy.Features.StaffPhoto;

namespace Omvila.Modules.Tenancy.Infrastructure;

/// <summary>
/// Arşivlenen markada Tenancy'nin payı (kisisel-veri-envanteri.md § 7 E5; veri işleme eki varsayım 2, ürün sahibi kararı 2026-12-19:
/// personel dahil): personel kayıtları anonimleşir (<see cref="Domain.Staff.Anonymize"/>) ve fotoğraf dosyaları silinir; izin ve
/// özel gün notları boşalır. İşletme bilgileri (unvan, vergi, adres; OMVILA'nın veri sorumlusu olduğu kayıt) burada değişmez.
/// </summary>
internal sealed class TenancyArchivedBrandPurger(TenancyDbContext db, IFileStorage files) : IArchivedBrandPurger
{
    public string Name => "Tenancy";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var staff = await db.Staff.Where(s => s.BrandId == brandId && s.FullName != Domain.Staff.AnonymizedName).ToListAsync(ct);
        var photos = staff.Select(s => s.Anonymize()).Where(p => p is not null).ToList();
        await db.SaveChangesAsync(ct);
        var notes = await db.TimeOffs.Where(t => t.BrandId == brandId && t.Note != null)
                .ExecuteUpdateAsync(s => s.SetProperty(t => t.Note, (string?)null), ct)
            + await db.Overrides.Where(o => o.BrandId == brandId && o.Note != null)
                .ExecuteUpdateAsync(s => s.SetProperty(o => o.Note, (string?)null), ct);
        foreach (var photo in photos)
        {
            await StaffPhotoEndpoints.Photos.DeleteAsync(photo, files, ct);
        }

        return staff.Count + notes;
    }
}
