using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications;

internal sealed class CreditLedger(NotificationsDbContext db, IClock clock, IIdGenerator ids) : ICreditLedger
{
    public async Task GrantAsync(Guid brandId, int credits, string referenceType, Guid? referenceId, CancellationToken ct)
    {
        var balance = await LockBalanceAsync(db, brandId, ct);
        db.CreditTransactions.Add(CreditTransaction.Grant(ids.New(), brandId, credits, balance, referenceType, referenceId, clock.GetCurrentInstant()));
        await db.SaveChangesAsync(ct);
    }

    public async Task PurchaseAsync(Guid brandId, int credits, long? priceMinor, string referenceType, Guid referenceId, CancellationToken ct)
    {
        var balance = await LockBalanceAsync(db, brandId, ct);
        long? unitPrice = priceMinor is { } price ? price / credits : null;
        db.CreditTransactions.Add(
            CreditTransaction.Purchase(ids.New(), brandId, credits, balance, unitPrice, referenceType, referenceId, clock.GetCurrentInstant()));
        await db.SaveChangesAsync(ct);
    }

    public Task<int> GetBalanceAsync(Guid brandId, CancellationToken ct) =>
        db.CreditTransactions.AsNoTracking().Where(t => t.BrandId == brandId).SumAsync(t => t.Amount, ct);

    /// <summary>
    /// Markanın defterini transaction sonuna kadar kilitler ve bakiyeyi döner: aynı anda iki yazım (gönderim işinin iki
    /// örneği, teslim raporu, satın alma) aynı bakiyeden hesaplanmaz. Bakiye satırların toplamıdır: aynı anda yazılan
    /// satırların CreatedUtc'si eşit olabilir ve UUID v7 aynı milisaniyede sıralı değildir, "son satır" güvenilmez.
    /// </summary>
    public static async Task<int> LockBalanceAsync(NotificationsDbContext db, Guid brandId, CancellationToken ct)
    {
        var lockKey = $"credits:{brandId}";
        await db.Database.ExecuteSqlAsync($"SELECT pg_advisory_xact_lock(hashtextextended({lockKey}, 0))", ct);
        return await db.CreditTransactions.AsNoTracking()
            .Where(t => t.BrandId == brandId)
            .SumAsync(t => t.Amount, ct);
    }

    /// <summary>
    /// Kural: T-64 — teslim edilemeyen mesajın kontörü iade edilir; yeniden gönderim yeniden düşer. Aynı markanın sonraki iadesi
    /// güncel bakiyeyi görsün diye hemen kaydedilir. Platform mesajında veya düşüm yoksa bir şey yapmaz.
    /// </summary>
    public static async Task RefundAsync(
        NotificationsDbContext db, IIdGenerator ids, NotificationMessage message, int credits, Instant now, CancellationToken ct)
    {
        if (credits <= 0 || message.BrandId is not { } brandId)
        {
            return;
        }

        var balance = await LockBalanceAsync(db, brandId, ct);
        db.CreditTransactions.Add(CreditTransaction.Refund(ids.New(), brandId, credits, balance, message.Id, now));
        await db.SaveChangesAsync(ct);
    }
}
