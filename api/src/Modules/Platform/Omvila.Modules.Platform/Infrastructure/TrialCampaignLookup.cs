using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Infrastructure;

/// <summary>Verilen günde süren kampanya (en çok bir tane; ex_trial_campaigns_dates). Kayıt ve tanıtım sitesi aynı sorguyu kullanır.</summary>
internal static class TrialCampaignLookup
{
    public static Task<TrialCampaign?> FindActiveAsync(this DbSet<TrialCampaign> campaigns, LocalDate day, CancellationToken ct) =>
        campaigns.AsNoTracking().SingleOrDefaultAsync(c => c.EndedUtc == null && c.StartsOn <= day && c.EndsOn >= day, ct);
}
