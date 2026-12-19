using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Files;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Tenancy.Domain;
using Omvila.Modules.Tenancy.Features.BrandGallery;
using Omvila.Modules.Tenancy.Features.BrandLogo;
using Omvila.Modules.Tenancy.Features.StaffPhoto;

namespace Omvila.Modules.Tenancy.Infrastructure;

/// <summary>
/// Arşivlenen markada Tenancy'nin payı (kisisel-veri-envanteri.md § 7 E5; ürün sahibi kararları 2026-12-19):
/// personel kayıtları anonimleşir (<see cref="Staff.Anonymize"/>), izin ve özel gün notları boşalır; işletme bilgileri
/// (O4) silinir: marka iletişimi, logo ve galeri (<see cref="Brand.EraseContactDetails"/>), şube adresi ve iletişimi
/// (<see cref="Branch.EraseContactDetails"/>), rezervasyon sayfası notu, salonun kendi aydınlatma metni (standart metne döner)
/// ve kapora hesabı (IBAN, hesap sahibi). Fatura alanları (unvan, vergi dairesi, vergi numarası) VUK süresince kalır.
/// Görsel dosyaları veritabanı yazıldıktan sonra silinir.
/// </summary>
internal sealed class TenancyArchivedBrandPurger(TenancyDbContext db, IFileStorage files) : IArchivedBrandPurger
{
    public string Name => "Tenancy";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct)
    {
        var staff = await db.Staff.Where(s => s.BrandId == brandId && s.FullName != Staff.AnonymizedName).ToListAsync(ct);
        var staffPhotos = staff.Select(s => s.Anonymize()).Where(p => p is not null).ToList();
        var brand = await db.Brands.SingleAsync(b => b.Id == brandId, ct);
        var brandImages = brand.EraseContactDetails();
        var branches = await db.Branches.Where(b => b.BrandId == brandId).ToListAsync(ct);
        branches.ForEach(b => b.EraseContactDetails());
        await db.SaveChangesAsync(ct);

        var cleared = await db.TimeOffs.Where(t => t.BrandId == brandId && t.Note != null)
                .ExecuteUpdateAsync(s => s.SetProperty(t => t.Note, (string?)null), ct)
            + await db.Overrides.Where(o => o.BrandId == brandId && o.Note != null)
                .ExecuteUpdateAsync(s => s.SetProperty(o => o.Note, (string?)null), ct)
            + await db.BookingPageSettings.Where(p => p.BrandId == brandId && p.PreAppointmentNote != null)
                .ExecuteUpdateAsync(s => s.SetProperty(p => p.PreAppointmentNote, (string?)null), ct)
            + await db.BrandSettings.Where(p => p.BrandId == brandId && p.CustomPrivacyNoticeText != null)
                .ExecuteUpdateAsync(
                    s => s.SetProperty(p => p.CustomPrivacyNoticeText, (string?)null).SetProperty(p => p.PrivacyNoticeMode, PrivacySettingsRules.Standard), ct)
            + await db.BankAccounts.Where(a => a.BrandId == brandId).ExecuteDeleteAsync(ct);

        foreach (var photo in staffPhotos)
        {
            await StaffPhotoEndpoints.Photos.DeleteAsync(photo, files, ct);
        }

        foreach (var image in brandImages)
        {
            var area = image.Contains("/brand-logos/", StringComparison.Ordinal) ? BrandLogoEndpoints.Logos : GalleryPhotoFiles.Files;
            await area.DeleteAsync(image, files, ct);
        }

        return staff.Count + 1 + branches.Count + cleared;
    }
}
