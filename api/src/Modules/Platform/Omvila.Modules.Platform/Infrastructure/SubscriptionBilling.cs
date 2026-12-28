using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Infrastructure;

/// <summary>
/// Dönem tutarı ve fatura kesimi (T-118). Tutar plan fiyatı + ek şube ücretidir; fiyat tanımlı değilse (S-14) tutar yoktur ve
/// fatura kesilmez (abonelik durumları yine ilerler). Markanın kiracı bağlamında veya platform bağlamında çağrılır.
/// </summary>
internal sealed class SubscriptionBilling(
    PlatformDbContext db, InvoiceNumberAllocator numbers, IBrandBilling brands, IIdGenerator ids, IOptions<PlatformOptions> options)
{
    /// <summary>Bir dönemin tutarı (etkin şube sayısıyla); fiyat yoksa null.</summary>
    public async Task<InvoiceAmount?> AmountAsync(Subscription subscription, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(subscription);
        var plan = await db.Plans.AsNoTracking().SingleAsync(p => p.Id == subscription.PlanId, ct);
        var profile = await brands.GetProfileAsync(subscription.BrandId, ct);
        return InvoiceAmount.Calculate(plan, subscription.BillingCycle, profile?.ActiveBranchCount ?? subscription.BranchCount, options.Value.VatRatePercent);
    }

    /// <summary>Platform ekibinin plan değişikliği (adminChangePlan). Plan ilk kez seçiliyorsa kesilmeyen dönem faturası da kesilir.</summary>
    // Kural: T-192 (plan seçilmeden fatura kesilmez; kesilmiş fatura değişmez)
    public async Task ChangePlanAsync(Subscription subscription, Guid planId, BillingCycle cycle, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(subscription);
        var firstSelection = subscription.PlanSelectedUtc is null;
        subscription.ChangePlan(planId, cycle, await CurrentInvoiceAsync(subscription, ct) is not null, now);
        if (firstSelection && subscription.Status is (SubscriptionStatus.PastDue or SubscriptionStatus.ReadOnly))
        {
            await IssueForCurrentPeriodAsync(subscription, now, ct);
        }
    }

    /// <summary>Geçerli dönemin faturası (durumu ne olursa olsun); yoksa null.</summary>
    public Task<SubscriptionInvoice?> CurrentInvoiceAsync(Subscription subscription, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(subscription);
        return db.Invoices.SingleOrDefaultAsync(i => i.SubscriptionId == subscription.Id && i.PeriodStart == subscription.CurrentPeriodStart, ct);
    }

    /// <summary>Ödenecek tutar (KDV dahil): geçerli dönemin açık faturası varsa onun toplamı, yoksa bir dönemin tutarı; fiyat yoksa null.</summary>
    // Kural: T-192 (kesilmiş fatura plan değişince değişmez)
    public async Task<Money?> AmountDueAsync(Subscription subscription, CancellationToken ct) =>
        await CurrentInvoiceAsync(subscription, ct) is { IsOpen: true } open
            ? new Money(open.TotalMinor, open.Currency)
            : await AmountAsync(subscription, ct) is { } amount ? new Money(amount.TotalMinor, amount.Currency) : null;

    /// <summary>
    /// Aboneliğin geçerli dönemi için fatura keser (vade = dönem başı). Dönem zaten faturalandıysa, plan seçilmediyse (T-192) veya
    /// fiyat tanımlı değilse null.
    /// Faturalanan şube ve personel sayısı abonelikte güncellenir.
    /// </summary>
    // Kural: T-118 (deneme bitişinde ilk fatura, sonra her dönem başında)
    public async Task<SubscriptionInvoice?> IssueForCurrentPeriodAsync(Subscription subscription, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(subscription);
        if (subscription.PlanSelectedUtc is null || await CurrentInvoiceAsync(subscription, ct) is not null)
        {
            return null;
        }

        var plan = await db.Plans.AsNoTracking().SingleAsync(p => p.Id == subscription.PlanId, ct);
        var profile = await brands.GetProfileAsync(subscription.BrandId, ct);
        if (profile is not null)
        {
            subscription.UpdateCounts(profile.ActiveBranchCount, profile.ActiveStaffCount);
        }

        var amount = InvoiceAmount.Calculate(plan, subscription.BillingCycle, subscription.BranchCount, options.Value.VatRatePercent);
        if (amount is null)
        {
            return null;
        }

        var number = await numbers.NextAsync(BillingCalendar.Today(now).Year, ct);
        var invoice = SubscriptionInvoice.Issue(
            ids.New(), subscription, plan.Name, number, subscription.CurrentPeriodStart, subscription.CurrentPeriodEnd, amount, now);
        db.Invoices.Add(invoice);
        return invoice;
    }
}
