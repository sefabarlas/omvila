using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Modules.Catalog.Contracts;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>
/// Dikkat işaretleri (sözleşme AdminBrandAttention; dilim-12 KK7, KK8). Marka detayı ve Markalar listesi aynı yerden okur; girdiler
/// modüllerin platform okuma servislerinden marka başına değil, istenen markalar için tek sorguda gelir.
/// </summary>
internal sealed class AdminBrandAttentionReader(
    IPlatformAppointmentStats appointments,
    IPlatformCatalogStats catalog,
    IPlatformMessageStats messages,
    IBrandSessionDirectory sessions,
    IClock clock,
    IOptions<PlatformOptions> options)
{
    /// <summary>Markaların işaretleri; işareti olmayan marka sözlükte yoktur.</summary>
    public async Task<IReadOnlyDictionary<Guid, IReadOnlyList<AdminBrandAttention>>> GetAsync(IReadOnlyCollection<AdminBrandFacts> facts, CancellationToken ct)
    {
        var watched = facts.Where(f => AdminBrandAttentionRules.IsWatched(f.Brand.Status)).ToList();
        if (watched.Count == 0)
        {
            return new Dictionary<Guid, IReadOnlyList<AdminBrandAttention>>();
        }

        var ids = watched.Select(f => f.Brand.Id).ToList();
        var now = clock.GetCurrentInstant();
        var recentStart = now - Duration.FromDays(AdminBrandAttentionRules.RecentDays);
        var priorStart = recentStart - Duration.FromDays(AdminBrandAttentionRules.PriorWeeks * 7);
        var recent = await appointments.CountAsync(recentStart, now, ids, ct);
        var prior = await appointments.CountAsync(priorStart, recentStart, ids, ct);
        var failures = await messages.CountFailuresAsync(ids, recentStart, ct);
        var activity = await sessions.GetLastActivityAsync(ids, ct);
        var withServices = await catalog.GetBrandsWithServicesAsync(ids, ct);
        var trialEnding = watched.Where(f => AdminBrandAttentionRules.IsTrialEnding(f.TrialDaysLeft)).Select(f => f.Brand.Id).ToList();
        var withAppointments = trialEnding.Count == 0 ? new HashSet<Guid>() : await appointments.GetBrandsWithAppointmentAsync(trialEnding, ct);

        var settings = options.Value;
        var today = BillingCalendar.Today(now);
        var result = new Dictionary<Guid, IReadOnlyList<AdminBrandAttention>>();
        foreach (var f in watched)
        {
            var id = f.Brand.Id;
            var failed = failures.GetValueOrDefault(id);
            var signals = new AdminBrandSignals
            {
                BrandStatus = f.Brand.Status,
                SubscriptionStatus = f.Subscription.Status,
                SignedUpOn = BillingCalendar.Today(f.Brand.CreatedUtc),
                PastDueDays = f.PastDueDays,
                TrialDaysLeft = f.TrialDaysLeft,
                CreditBalance = f.CreditBalance,
                HasAppointments = withAppointments.Contains(id),
                HasWorkingHours = f.Brand.HasWorkingHours,
                HasServices = withServices.Contains(id),
                LastActiveOn = activity.TryGetValue(id, out var active) ? BillingCalendar.Today(active) : null,
                RecentAppointments = recent.GetValueOrDefault(id)?.Total ?? 0,
                PriorAppointments = prior.GetValueOrDefault(id)?.Total ?? 0,
                AttemptedMessages = failed?.Attempted ?? 0,
                FailedMessages = failed?.Failed ?? 0,
            };
            var found = AdminBrandAttentionRules.Evaluate(signals, today, settings.StalledOnboardingDays, settings.BrandAttention);
            if (found.Count > 0)
            {
                result[id] = found;
            }
        }

        return result;
    }
}
