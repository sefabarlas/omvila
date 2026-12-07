namespace Omvila.Modules.Tenancy.Features.BrandGallery;

/// <summary>Sözleşme BrandGalleryOrder.</summary>
internal sealed record BrandGalleryOrderRequest(IReadOnlyList<Guid>? PhotoIds);
