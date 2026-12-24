namespace Omvila.Modules.Platform.Domain;

/// <summary>Sınırlar: en az standart deneme, en çok Platform:TrialCampaignMaxDays / TrialCampaignMaxCredits.</summary>
internal sealed record TrialCampaignLimits(int MinDays, int MaxDays, int MinCredits, int MaxCredits);
