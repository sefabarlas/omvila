using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Features.Brand;

/// <summary>Sözleşme GalleryPhoto (T-165).</summary>
internal sealed record GalleryPhotoResponse(Guid Id, string Url)
{
    public static IReadOnlyList<GalleryPhotoResponse> From(IReadOnlyList<GalleryPhoto> gallery) =>
        [.. gallery.Select(p => new GalleryPhotoResponse(p.Id, p.Url))];
}
