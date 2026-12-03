using NodaTime;

namespace Omvila.Modules.Tenancy.Features.Privacy;

/// <summary>Salonun yürürlükteki aydınlatma metni (sözleşme PublicPrivacyNotice).</summary>
internal sealed record ResolvedPrivacyNotice(string Version, LocalDate UpdatedOn, string Text);
