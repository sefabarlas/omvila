using NodaTime;

namespace Omvila.Modules.Platform.Domain;

/// <summary>Doğrulanmış kampanya koşulları: kim (kayıt tarihleri) ve ne alır (gün, SMS).</summary>
internal sealed record TrialCampaignTerms(string Name, LocalDate StartsOn, LocalDate EndsOn, int TrialDays, int TrialCredits, string SiteText);
