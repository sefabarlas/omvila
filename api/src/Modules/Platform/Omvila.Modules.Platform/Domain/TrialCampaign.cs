using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Domain;

/// <summary>
/// Deneme kampanyası (sözlük TrialCampaign; T-188). Platform verisidir. StartsOn – EndsOn günlerinde (ikisi dahil, faturalama takvimi)
/// kaydolan markaya standart denemenin yerine uygulanır; koşullar kayıt anında aboneliğe işlenir, sonraki değişiklik onu etkilemez.
/// </summary>
internal sealed class TrialCampaign
{
    public const int NameMinLength = 2;
    public const int NameMaxLength = 60;
    public const int SiteTextMinLength = 10;
    public const int SiteTextMaxLength = 120;

    private TrialCampaign()
    {
    }

    public Guid Id { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public LocalDate StartsOn { get; private set; }

    public LocalDate EndsOn { get; private set; }

    public int TrialDays { get; private set; }

    public int TrialCredits { get; private set; }

    public string SiteText { get; private set; } = string.Empty;

    /// <summary>"Kampanyayı bitir" anı; kendiliğinden biten kampanyada boş.</summary>
    public Instant? EndedUtc { get; private set; }

    public Instant CreatedUtc { get; private set; }

    /// <summary>Satır sürümü (xmin; If-Match).</summary>
    public uint Version { get; private set; }

    public static TrialCampaign Create(Guid id, TrialCampaignTerms terms, Instant now)
    {
        var campaign = new TrialCampaign { Id = id, CreatedUtc = now };
        campaign.Apply(terms);
        return campaign;
    }

    /// <summary>Kampanya ekle ve düzenle doğrulaması (adminCreateTrialCampaign, adminUpdateTrialCampaign).</summary>
    public static Result<TrialCampaignTerms> Check(
        string? name, LocalDate? startsOn, LocalDate? endsOn, int? trialDays, int? trialCredits, string? siteText, LocalDate today, TrialCampaignLimits limits)
    {
        ArgumentNullException.ThrowIfNull(limits);
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        var cleanName = Text(name, "name", NameMinLength, NameMaxLength, errors);
        var cleanText = Text(siteText, "siteText", SiteTextMinLength, SiteTextMaxLength, errors);
        Require(startsOn, "startsOn", d => d >= today, errors);
        Require(endsOn, "endsOn", d => startsOn is not { } start || d >= start, errors);
        Require(trialDays, "trialDays", d => d >= limits.MinDays && d <= limits.MaxDays, errors);
        Require(trialCredits, "trialCredits", c => c >= limits.MinCredits && c <= limits.MaxCredits, errors);
        return errors.Count > 0
            ? Error.Validation(errors)
            : new TrialCampaignTerms(cleanName!, startsOn!.Value, endsOn!.Value, trialDays!.Value, trialCredits!.Value, cleanText!);
    }

    public TrialCampaignStatus StatusOn(LocalDate today) =>
        EndedUtc is not null || today > EndsOn ? TrialCampaignStatus.Ended
        : today < StartsOn ? TrialCampaignStatus.Planned
        : TrialCampaignStatus.Active;

    /// <summary>Yalnız planlanan kampanya düzenlenir: ilan edilen koşul sonradan değişmez.</summary>
    public Result Change(TrialCampaignTerms terms, LocalDate today)
    {
        if (StatusOn(today) != TrialCampaignStatus.Planned)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Apply(terms);
        return Result.Success();
    }

    /// <summary>Hemen biter; planlanan kampanya hiç başlamaz. Yeniden açılamaz.</summary>
    public Result End(LocalDate today, Instant now)
    {
        if (StatusOn(today) == TrialCampaignStatus.Ended)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        EndedUtc = now;
        return Result.Success();
    }

    private void Apply(TrialCampaignTerms terms)
    {
        ArgumentNullException.ThrowIfNull(terms);
        Name = terms.Name;
        StartsOn = terms.StartsOn;
        EndsOn = terms.EndsOn;
        TrialDays = terms.TrialDays;
        TrialCredits = terms.TrialCredits;
        SiteText = terms.SiteText;
    }

    private static void Require<T>(T? value, string field, Func<T, bool> inRange, Dictionary<string, string[]> errors)
        where T : struct
    {
        if (value is not { } v)
        {
            errors[field] = ["required"];
        }
        else if (!inRange(v))
        {
            errors[field] = ["out_of_range"];
        }
    }

    private static string? Text(string? value, string field, int min, int max, Dictionary<string, string[]> errors)
    {
        var trimmed = value?.Trim();
        if (string.IsNullOrEmpty(trimmed))
        {
            errors[field] = ["required"];
            return null;
        }

        if (trimmed.Length < min || trimmed.Length > max)
        {
            errors[field] = ["out_of_range"];
            return null;
        }

        return trimmed;
    }
}
