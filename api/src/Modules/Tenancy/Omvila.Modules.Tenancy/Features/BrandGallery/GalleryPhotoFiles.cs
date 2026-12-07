using Omvila.Modules.Tenancy.Features.PublicImages;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.BrandGallery;

/// <summary>Galeri fotoğraflarının dosyaları (uçlar ve demo verisi ortak kullanır).</summary>
internal static class GalleryPhotoFiles
{
    // Kural: T-165 (3): PNG/JPG, ≤ 2 MB, iki kenar ≥ 400 px, uzun kenar ≤ 1024 px.
    public static readonly PublicImageFiles Files = new(
        "gallery-photos",
        "photo",
        new ImageLimits(PlatformDefaults.GalleryPhotoMaxBytes, PlatformDefaults.GalleryPhotoMinSidePixels, PlatformDefaults.GalleryPhotoMaxSidePixels));
}
