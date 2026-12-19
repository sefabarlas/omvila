using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Tenancy.Features.Brand;

namespace Omvila.Modules.Tenancy.Features.PublicBrand;

/// <summary>Sözleşme PublicBrand. <see cref="Rating"/> yalnız eşik geçilmiş ve salon gösteriyorsa (showReviews) yazılır.</summary>
internal sealed record PublicBrandResponse(
    Guid Id,
    string Name,
    string Slug,
    string? ShortDescription,
    string? LogoUrl,
    IReadOnlyList<GalleryPhotoResponse> Gallery,
    string? IndustryLabel,
    string CoverColor,
    bool ShowPrices,
    bool BookingEnabled,
    string PrivacyNoticeVersion,
    PublicRating? Rating,
    IReadOnlyList<PublicBranchResponse> Branches,
    BrandMessageChannels MessageChannels);
