using NodaTime;

namespace Omvila.Modules.Tenancy.Features.PublicBrand;

/// <summary>Sözleşme PublicPrivacyNotice; paragraflar boş satırla ayrılır.</summary>
internal sealed record PublicPrivacyNoticeResponse(string BrandName, string Version, LocalDate UpdatedOn, string Text);
