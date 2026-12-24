using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.TrialCampaigns.TrialCampaignViews;

namespace Omvila.Modules.Platform.Features.TrialCampaigns;

/// <summary>
/// Deneme kampanyaları (adminListTrialCampaigns, adminCreateTrialCampaign, adminUpdateTrialCampaign, adminEndTrialCampaign,
/// publicGetTrialOffer; T-188). "Bugün" faturalama takvimindedir. Çakışma önce sorguyla, yarışta veritabanı kısıtıyla yakalanır.
/// </summary>
internal sealed class TrialCampaignBook(PlatformDbContext db, IOptions<PlatformOptions> options, IClock clock, IIdGenerator ids)
{
    private LocalDate Today => BillingCalendar.Today(clock.GetCurrentInstant());

    public async Task<AdminTrialCampaignList> ListAsync(CancellationToken ct)
    {
        var campaigns = await db.TrialCampaigns.AsNoTracking().OrderByDescending(c => c.StartsOn).ThenByDescending(c => c.CreatedUtc).ToListAsync(ct);
        var counts = await db.Subscriptions.AsNoTracking()
            .Where(s => s.TrialCampaignId != null)
            .GroupBy(s => s.TrialCampaignId!.Value)
            .Select(g => new { g.Key, Count = g.Count() })
            .ToDictionaryAsync(g => g.Key, g => g.Count, ct);
        return new AdminTrialCampaignList(
            [.. campaigns.Select(c => View(c, counts.GetValueOrDefault(c.Id)))], options.Value.TrialDays, options.Value.TrialCredits);
    }

    public async Task<PublicTrialOffer> GetOfferAsync(CancellationToken ct) =>
        await db.TrialCampaigns.FindActiveAsync(Today, ct) is { } campaign
            ? new PublicTrialOffer(campaign.TrialDays, campaign.TrialCredits, new PublicTrialCampaign(campaign.SiteText, campaign.EndsOn))
            : new PublicTrialOffer(options.Value.TrialDays, options.Value.TrialCredits, null);

    public async Task<Result<Change>> CreateAsync(AdminTrialCampaignInput body, CancellationToken ct)
    {
        var terms = Check(body);
        if (!terms.IsSuccess)
        {
            return terms.Error;
        }

        if (await OverlapsAsync(terms.Value, null, ct))
        {
            return Error.Conflict(ErrorCodes.TrialCampaignOverlap);
        }

        var campaign = TrialCampaign.Create(ids.New(), terms.Value, clock.GetCurrentInstant());
        db.TrialCampaigns.Add(campaign);
        await db.SaveChangesAsync(ct);
        return new Change(View(campaign, 0), campaign.Version, Changes(null, terms.Value));
    }

    public async Task<Result<Change>> UpdateAsync(Guid id, AdminTrialCampaignInput body, uint expectedVersion, CancellationToken ct)
    {
        if (await db.TrialCampaigns.SingleOrDefaultAsync(c => c.Id == id, ct) is not { } campaign)
        {
            return Error.NotFound();
        }

        // Başlamış kampanyada tarih hatası değil durum hatası dönsün diye durum önce bakılır.
        if (campaign.StatusOn(Today) != TrialCampaignStatus.Planned)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        var terms = Check(body);
        if (!terms.IsSuccess)
        {
            return terms.Error;
        }

        if (!db.MatchesVersion(campaign, campaign.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        if (await OverlapsAsync(terms.Value, id, ct))
        {
            return Error.Conflict(ErrorCodes.TrialCampaignOverlap);
        }

        var before = Terms(campaign);
        var changed = campaign.Change(terms.Value, Today);
        if (!changed.IsSuccess)
        {
            return changed.Error;
        }

        await db.SaveChangesAsync(ct);
        return new Change(View(campaign, 0), campaign.Version, Changes(before, terms.Value));
    }

    public async Task<Result<Change>> EndAsync(Guid id, uint expectedVersion, CancellationToken ct)
    {
        if (await db.TrialCampaigns.SingleOrDefaultAsync(c => c.Id == id, ct) is not { } campaign)
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(campaign, campaign.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        var before = campaign.StatusOn(Today).ToString();
        var ended = campaign.End(Today, clock.GetCurrentInstant());
        if (!ended.IsSuccess)
        {
            return ended.Error;
        }

        await db.SaveChangesAsync(ct);
        var signups = await db.Subscriptions.CountAsync(s => s.TrialCampaignId == id, ct);
        var changes = new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["name"] = campaign.Name,
            ["status"] = new[] { before, nameof(TrialCampaignStatus.Ended) },
        };
        return new Change(View(campaign, signups), campaign.Version, changes);
    }

    private Result<TrialCampaignTerms> Check(AdminTrialCampaignInput body)
    {
        ArgumentNullException.ThrowIfNull(body);
        var settings = options.Value;
        return TrialCampaign.Check(
            body.Name, body.StartsOn, body.EndsOn, body.TrialDays, body.TrialCredits, body.SiteText, Today,
            new TrialCampaignLimits(settings.TrialDays, settings.TrialCampaignMaxDays, settings.TrialCredits ?? 0, settings.TrialCampaignMaxCredits));
    }

    private Task<bool> OverlapsAsync(TrialCampaignTerms terms, Guid? exceptId, CancellationToken ct) =>
        db.TrialCampaigns.AnyAsync(
            c => c.EndedUtc == null && c.Id != exceptId && c.StartsOn <= terms.EndsOn && c.EndsOn >= terms.StartsOn, ct);

    private AdminTrialCampaign View(TrialCampaign c, int signups) =>
        new(c.Id, c.Name, c.StartsOn, c.EndsOn, c.TrialDays, c.TrialCredits, c.SiteText, c.StatusOn(Today).ToString(), signups, ETagVersion.Format(c.Version));

    private static TrialCampaignTerms Terms(TrialCampaign c) => new(c.Name, c.StartsOn, c.EndsOn, c.TrialDays, c.TrialCredits, c.SiteText);

    private static Dictionary<string, object?> Changes(TrialCampaignTerms? before, TrialCampaignTerms after)
    {
        object? Pair<T>(Func<TrialCampaignTerms, T> value) => before is null ? value(after) : new[] { value(before), value(after) };
        return new Dictionary<string, object?>(StringComparer.Ordinal)
        {
            ["name"] = Pair(t => t.Name),
            ["startsOn"] = Pair(t => Iso(t.StartsOn)),
            ["endsOn"] = Pair(t => Iso(t.EndsOn)),
            ["trialDays"] = Pair(t => t.TrialDays),
            ["trialCredits"] = Pair(t => t.TrialCredits),
            ["siteText"] = Pair(t => t.SiteText),
        };
    }

    private static string Iso(LocalDate date) => NodaTime.Text.LocalDatePattern.Iso.Format(date);

    /// <summary>Kaydedilen kampanya, satır sürümü ve denetim değişiklikleri.</summary>
    public sealed record Change(AdminTrialCampaign View, uint Version, Dictionary<string, object?> Changes);
}
