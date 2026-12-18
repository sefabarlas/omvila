using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;
using static Omvila.Modules.Platform.Features.AdminApprovals.AdminApprovalViews;

namespace Omvila.Modules.Platform.Features.BrandClosure;

/// <summary>
/// İşletmeyi kapatma talebi (R1, T-179): sahibin talebi ve okuması, platform onay kuyruğu satırları, "Kapatmayı onayla" ve "Reddet".
/// Yan etkiler outbox olayıyla (Notifications e-postaları) aynı transaction'da yazılır.
/// </summary>
internal sealed class BrandClosures(
    PlatformDbContext db,
    IBrandBilling brands,
    IUserNameDirectory names,
    IOutbox outbox,
    IIdGenerator ids,
    IClock clock,
    IOptions<PlatformOptions> options)
{
    /// <summary>Sözleşme BrandClosureRequest.</summary>
    public sealed record BrandClosureRequestView(Guid Id, string Status, Instant RequestedUtc, string? NotifyEmail, int ArchiveAfterDays);

    /// <summary>Sözleşme BrandClosureTerms.</summary>
    public sealed record BrandClosureTermsView(int ArchiveAfterDays);

    // Kural: sözleşme manageGetBrandClosureTerms — süre CancelledArchiveDays ayarından (sureler-ve-ayarlar.md), kodda sabit yok.
    public BrandClosureTermsView Terms() => new(options.Value.CancelledArchiveDays);

    public async Task<BrandClosureRequestView?> GetPendingAsync(Guid brandId, CancellationToken ct) =>
        await db.BrandClosureRequests.AsNoTracking()
            .SingleOrDefaultAsync(r => r.BrandId == brandId && r.Status == BrandClosureRequestStatus.Pending, ct) is { } request
            ? View(request)
            : null;

    // Kural: sözleşme manageRequestBrandClosure (markada tek Pending → 409; e-posta talep anındaki işletme e-postasına)
    public async Task<Result<BrandClosureRequestView>> RequestAsync(Guid brandId, Guid userId, CancellationToken ct)
    {
        if (await db.BrandClosureRequests.AnyAsync(r => r.BrandId == brandId && r.Status == BrandClosureRequestStatus.Pending, ct))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        var email = (await brands.GetProfileAsync(brandId, ct))?.Email;
        var request = BrandClosureRequest.Create(ids.New(), brandId, userId, email, clock.GetCurrentInstant());
        db.BrandClosureRequests.Add(request);
        await db.SaveChangesAsync(ct);
        var view = View(request);
        await outbox.EnqueueAsync(new BrandClosureRequested(brandId, view.NotifyEmail, view.RequestedUtc, view.ArchiveAfterDays), ct);
        return view;
    }

    /// <summary>Kuyruk satırları (platform bağlamı; yalnız platform.brands.manage izninde çağrılır).</summary>
    public async Task<IReadOnlyList<AdminApprovalQueueItem>> QueueAsync(IReadOnlyDictionary<Guid, string> brandNames, CancellationToken ct)
    {
        var pending = await db.BrandClosureRequests.AsNoTracking()
            .Where(r => r.Status == BrandClosureRequestStatus.Pending)
            .OrderBy(r => r.RequestedUtc)
            .ToListAsync(ct);
        if (pending.Count == 0)
        {
            return [];
        }

        var summaries = await SummariesAsync(pending, ct);
        return [.. pending.Select(r => new AdminApprovalQueueItem(
            "BrandClosure", r.Id, r.BrandId, brandNames.GetValueOrDefault(r.BrandId) ?? string.Empty, r.RequestedUtc, null, null, summaries[r.Id]))];
    }

    // Kural: sözleşme adminCompleteBrandClosure (talep Completed; abonelik hemen Cancelled, zaten Cancelled ise yalnız talep kapanır)
    public async Task<Result<(BrandClosureRequest Request, AdminBrandClosureSummary Summary)>> CompleteAsync(
        Guid requestId, uint expectedVersion, Guid userId, CancellationToken ct)
    {
        var loaded = await LoadAsync(requestId, expectedVersion, ct);
        if (!loaded.IsSuccess)
        {
            return loaded.Error;
        }

        var request = loaded.Value;
        var now = clock.GetCurrentInstant();
        var completed = request.Complete(userId, now);
        if (!completed.IsSuccess)
        {
            return completed.Error;
        }

        var subscription = await db.Subscriptions.SingleOrDefaultAsync(s => s.BrandId == request.BrandId, ct);
        if (subscription is not null && subscription.CloseOnRequest(BillingCalendar.Today(now), now))
        {
            await outbox.EnqueueAsync(
                new SubscriptionCancelled(request.BrandId, subscription.ArchivesOn(options.Value.CancelledArchiveDays)!.Value, OnRequest: true), ct);
        }

        await db.SaveChangesAsync(ct);
        return (request, (await SummariesAsync([request], ct))[request.Id]);
    }

    // Kural: sözleşme adminRejectBrandClosure (neden zorunlu, işletme değişmez, sahibe e-posta)
    public async Task<Result<(BrandClosureRequest Request, AdminBrandClosureSummary Summary)>> RejectAsync(
        Guid requestId, string message, uint expectedVersion, Guid userId, CancellationToken ct)
    {
        var loaded = await LoadAsync(requestId, expectedVersion, ct);
        if (!loaded.IsSuccess)
        {
            return loaded.Error;
        }

        var request = loaded.Value;
        var rejected = request.Reject(userId, message, clock.GetCurrentInstant());
        if (!rejected.IsSuccess)
        {
            return rejected.Error;
        }

        await db.SaveChangesAsync(ct);
        await outbox.EnqueueAsync(new BrandClosureRejected(request.BrandId, request.Message!), ct);
        return (request, (await SummariesAsync([request], ct))[request.Id]);
    }

    private BrandClosureRequestView View(BrandClosureRequest request) =>
        new(request.Id, request.Status.ToString(), request.RequestedUtc, request.NotifyEmail, options.Value.CancelledArchiveDays);

    private async Task<Result<BrandClosureRequest>> LoadAsync(Guid requestId, uint expectedVersion, CancellationToken ct)
    {
        var request = await db.BrandClosureRequests.SingleOrDefaultAsync(r => r.Id == requestId, ct);
        if (request is null)
        {
            return Error.NotFound();
        }

        if (request.Version != expectedVersion)
        {
            return Error.PreconditionFailed();
        }

        db.Entry(request).Property(r => r.Version).OriginalValue = expectedVersion;
        return request;
    }

    private async Task<Dictionary<Guid, AdminBrandClosureSummary>> SummariesAsync(IReadOnlyList<BrandClosureRequest> requests, CancellationToken ct)
    {
        var brandIds = requests.Select(r => r.BrandId).Distinct().ToList();
        var statuses = await db.Subscriptions.AsNoTracking()
            .Where(s => brandIds.Contains(s.BrandId))
            .ToDictionaryAsync(s => s.BrandId, s => s.Status, ct);
        var userIds = requests.Select(r => r.RequestedByUserId)
            .Concat(requests.Where(r => r.ResolvedByUserId is not null).Select(r => r.ResolvedByUserId!.Value))
            .Distinct()
            .ToList();
        var users = await names.GetAsync(userIds, ct);
        return requests.ToDictionary(
            r => r.Id,
            r => new AdminBrandClosureSummary(
                r.Status.ToString(),
                users.GetValueOrDefault(r.RequestedByUserId)?.FullName,
                r.NotifyEmail,
                statuses.TryGetValue(r.BrandId, out var status) ? status.ToString() : nameof(SubscriptionStatus.Cancelled),
                options.Value.CancelledArchiveDays,
                r.ResolvedUtc,
                r.ResolvedByUserId is { } by ? users.GetValueOrDefault(by)?.FullName : null,
                r.Message,
                ETagVersion.Format(r.Version)));
    }
}
