using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Features.ManageSubscription;

/// <summary>
/// Salonun plan seçimi (manageListPlans, manageSelectPlan; T-192). İlk ödemeye kadar açıktır; seçim ödeme değildir, durumu değiştirmez.
/// Ödenmeyen dönemin faturası yoksa seçimle birlikte kesilir; kesilmiş fatura değişmez.
/// </summary>
internal sealed class PlanSelection(
    PlatformDbContext db, SubscriptionBilling billing, IBrandBilling brands, IClock clock, IOptions<PlatformOptions> options)
{
    public async Task<SubscriptionPlanList> ListAsync(Guid brandId, CancellationToken ct)
    {
        var (staff, branches) = await CountsAsync(brandId, ct);
        var plans = await db.Plans.AsNoTracking().Where(p => p.IsActive)
            .OrderBy(p => p.MonthlyPriceMinor == null).ThenBy(p => p.MonthlyPriceMinor).ThenBy(p => p.Code)
            .ToListAsync(ct);
        return new SubscriptionPlanList([.. plans.Select(p => Option(p, staff, branches))]);
    }

    public async Task<Result<PlanSelected>> SelectAsync(Guid brandId, PlanSelectionRequest? body, uint expectedVersion, CancellationToken ct)
    {
        var input = await ValidateAsync(body, ct);
        if (!input.IsSuccess)
        {
            return input.Error;
        }

        var (plan, cycle) = input.Value;
        var subscription = await db.Subscriptions.SingleOrDefaultAsync(s => s.BrandId == brandId, ct);
        if (subscription is null)
        {
            return Error.NotFound();
        }

        if (!db.MatchesVersion(subscription, subscription.Version, expectedVersion))
        {
            return Error.PreconditionFailed();
        }

        // Kural: T-192 — bildirilen havalenin tutarı seçili plana göredir; eşleşene kadar plan değişmez.
        var pendingId = await db.PaymentNotices.AsNoTracking()
            .Where(n => n.BrandId == brandId && n.Purpose == PaymentNoticePurpose.Subscription && n.Status == PaymentNoticeStatus.Pending)
            .Select(n => (Guid?)n.Id)
            .FirstOrDefaultAsync(ct);
        if (pendingId is { } pending)
        {
            return Error.Conflict(
                ErrorCodes.PaymentNoticeAlreadyPending, new Dictionary<string, object?>(StringComparer.Ordinal) { ["paymentNoticeId"] = pending });
        }

        var (staff, branches) = await CountsAsync(brandId, ct);
        if (PlanLimits.Check(plan, staff, branches) is { } limitError)
        {
            return limitError;
        }

        var previousCode = await db.Plans.AsNoTracking().Where(p => p.Id == subscription.PlanId).Select(p => p.Code).SingleAsync(ct);
        var previousCycle = subscription.BillingCycle;
        var now = clock.GetCurrentInstant();
        var invoiced = await billing.CurrentInvoiceAsync(subscription, ct) is not null;
        var selected = subscription.SelectPlan(plan.Id, cycle, invoiced, now);
        if (!selected.IsSuccess)
        {
            return selected.Error;
        }

        if (subscription.Status != SubscriptionStatus.Trialing)
        {
            await billing.IssueForCurrentPeriodAsync(subscription, now, ct);
        }

        await db.SaveChangesAsync(ct);
        return new PlanSelected(
            subscription.Id,
            new Dictionary<string, object?>(StringComparer.Ordinal)
            {
                ["planCode"] = new[] { previousCode, plan.Code },
                ["billingCycle"] = new[] { previousCycle.ToString(), cycle.ToString() },
            });
    }

    private async Task<Result<(Plan Plan, BillingCycle Cycle)>> ValidateAsync(PlanSelectionRequest? body, CancellationToken ct)
    {
        var errors = new Dictionary<string, string[]>(StringComparer.Ordinal);
        BillingCycle? cycle = Enum.TryParse<BillingCycle>(body?.BillingCycle, ignoreCase: false, out var parsed) && Enum.IsDefined(parsed) ? parsed : null;
        if (cycle is null)
        {
            errors["billingCycle"] = [string.IsNullOrWhiteSpace(body?.BillingCycle) ? "required" : "invalid_format"];
        }

        var code = body?.PlanCode;
        var plan = string.IsNullOrWhiteSpace(code) ? null : await db.Plans.AsNoTracking().SingleOrDefaultAsync(p => p.Code == code && p.IsActive, ct);
        if (plan is null)
        {
            errors["planCode"] = [string.IsNullOrWhiteSpace(code) ? "required" : "invalid_format"];
        }
        else if (cycle is { } chosen && (chosen == BillingCycle.Yearly ? plan.YearlyPriceMinor : plan.MonthlyPriceMinor) is null)
        {
            errors["billingCycle"] = ["invalid_format"];
        }

        return errors.Count > 0 ? Error.Validation(errors) : (plan!, cycle!.Value);
    }

    private async Task<(int Staff, int Branches)> CountsAsync(Guid brandId, CancellationToken ct) =>
        await brands.GetProfileAsync(brandId, ct) is { } profile ? (profile.ActiveStaffCount, profile.ActiveBranchCount) : (0, 0);

    private SubscriptionPlanOption Option(Plan plan, int staff, int branches) => new(
        plan.Code,
        plan.Name,
        plan.Description,
        Price(plan.MonthlyPriceMinor),
        Price(plan.YearlyPriceMinor),
        Total(plan, BillingCycle.Monthly, branches),
        Total(plan, BillingCycle.Yearly, branches),
        plan.StaffLimit,
        plan.IncludedBranchCount,
        Price(plan.ExtraBranchPriceMinor),
        PlanLimits.StaffExceeded(plan, staff),
        PlanLimits.BranchExceeded(plan, branches));

    private Money? Total(Plan plan, BillingCycle cycle, int branches) =>
        InvoiceAmount.Calculate(plan, cycle, branches, options.Value.VatRatePercent) is { } amount ? new Money(amount.TotalMinor, amount.Currency) : null;

    private static Money? Price(long? minor) => minor is { } value ? new Money(value, PlatformDefaults.DefaultCurrency) : null;
}
