using System.Text.Json.Serialization;
using NodaTime;

namespace Omvila.Modules.Platform.Features.TrialCampaigns;

/// <summary>Deneme kampanyası uçlarının kayıtları (sözleşme admin-plans, public-trial; T-188).</summary>
internal static class TrialCampaignViews
{
    /// <summary>Sözleşme AdminTrialCampaignInput.</summary>
    public sealed record AdminTrialCampaignInput(string? Name, LocalDate? StartsOn, LocalDate? EndsOn, int? TrialDays, int? TrialCredits, string? SiteText);

    /// <summary>Sözleşme AdminTrialCampaign.</summary>
    public sealed record AdminTrialCampaign(
        Guid Id,
        string Name,
        LocalDate StartsOn,
        LocalDate EndsOn,
        int TrialDays,
        int TrialCredits,
        string SiteText,
        string Status,
        int SignupCount,
        string Version);

    /// <summary>Sözleşme AdminTrialCampaignList.</summary>
    public sealed record AdminTrialCampaignList(
        IReadOnlyList<AdminTrialCampaign> Items,
        int StandardTrialDays,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? StandardTrialCredits);

    /// <summary>Sözleşme PublicTrialCampaign.</summary>
    public sealed record PublicTrialCampaign(string SiteText, LocalDate EndsOn);

    /// <summary>Sözleşme PublicTrialOffer.</summary>
    public sealed record PublicTrialOffer(
        int TrialDays,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] int? TrialCredits,
        [property: JsonIgnore(Condition = JsonIgnoreCondition.Never)] PublicTrialCampaign? Campaign);
}
