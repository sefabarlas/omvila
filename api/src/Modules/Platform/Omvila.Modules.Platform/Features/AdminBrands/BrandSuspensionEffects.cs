using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Messaging;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Domain;
using Omvila.Modules.Platform.Infrastructure;

namespace Omvila.Modules.Platform.Features.AdminBrands;

/// <summary>
/// Marka durumu değişince Platform'un kendi işleri (durum-makinesi.md § 10, K3; T-189): abonelik süresi durur veya kaldığı yerden
/// sürer, işletmeye gidecek e-postanın olayı yazılır. Durum değişikliğiyle aynı transaction'dadır.
/// </summary>
internal sealed class BrandSuspensionEffects(PlatformDbContext db, IOutbox outbox, IClock clock)
{
    public async Task SuspendedAsync(Guid brandId, string messageToBrand, CancellationToken ct)
    {
        var today = BillingCalendar.Today(clock.GetCurrentInstant());
        var subscription = await db.Subscriptions.SingleOrDefaultAsync(s => s.BrandId == brandId, ct);
        subscription?.Pause(today);
        await db.SaveChangesAsync(ct);
        await outbox.EnqueueAsync(
            new BrandSuspended(brandId, today, messageToBrand, SubscriptionPaused: subscription is { Status: not SubscriptionStatus.Cancelled }), ct);
    }

    /// <param name="brandId">Marka.</param>
    /// <param name="setupDone">Marka askıdan önce Açık'tı (Kurulumda değil).</param>
    /// <param name="unmarkedAppointmentCount">Askıda saati geçen onaylı randevu sayısı.</param>
    /// <param name="ct">İptal belirteci.</param>
    public async Task ReopenedAsync(Guid brandId, bool setupDone, int unmarkedAppointmentCount, CancellationToken ct)
    {
        var today = BillingCalendar.Today(clock.GetCurrentInstant());
        var subscription = await db.Subscriptions.SingleOrDefaultAsync(s => s.BrandId == brandId, ct);
        subscription?.Resume(today);
        await db.SaveChangesAsync(ct);
        int? trialDaysLeft = subscription is { Status: SubscriptionStatus.Trialing, TrialEndsOn: { } end } ? Math.Max(0, Period.DaysBetween(today, end)) : null;
        var bookingOpen = setupDone && !(subscription is not null && SubscriptionStatusNames.BlocksNewWork(subscription.Status.ToString()));
        await outbox.EnqueueAsync(new BrandReopened(brandId, today, trialDaysLeft, bookingOpen, unmarkedAppointmentCount), ct);
    }
}
