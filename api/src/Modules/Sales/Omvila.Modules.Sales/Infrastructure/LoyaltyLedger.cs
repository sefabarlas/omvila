using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Sadakat damga defterinin ortak işlemleri: kart kilidi, sayaç (Σ delta) ve hedefe ulaşan damgaların hakka dönüşmesi
/// (alan-modeli.md § LoyaltyStampEntry). Çağıranın transaction'ında çalışır.
/// </summary>
internal static class LoyaltyLedger
{
    /// <summary>Kartın defterini transaction sonuna kadar kilitler (eşzamanlı tamamlama ve düzeltme sırayla yazar).</summary>
    public static async Task LockCardAsync(SalesDbContext db, Guid brandCustomerId, CancellationToken ct)
    {
        var key = $"loyalty:{brandCustomerId}";
        await db.Database.ExecuteSqlInterpolatedAsync($"SELECT pg_advisory_xact_lock(hashtextextended({key}, 0))", ct);
    }

    /// <summary>Kaydedilmiş satırlarla kartın sayacı.</summary>
    public static async Task<int> BalanceAsync(SalesDbContext db, Guid brandId, Guid brandCustomerId, CancellationToken ct) =>
        await db.LoyaltyStampEntries.Where(e => e.BrandId == brandId && e.BrandCustomerId == brandCustomerId).SumAsync(e => e.Delta, ct);

    /// <summary>
    /// Sayaç hedefe ulaştıkça <c>Converted (−hedef)</c> ve kuralın hediye hizmetine bağlı bir hak yazar; yazılan hak sayısını döner.
    /// Kural kapalıysa veya hediye hizmeti yoksa dönüşüm olmaz.
    /// </summary>
    // Kural: dilim-08 kabul kriteri 4 (hak doğumu, haklar birikir)
    public static int Settle(
        SalesDbContext db, IIdGenerator ids, LoyaltyProgram program, Guid brandCustomerId, int balance, LocalDate today, Instant now)
    {
        if (!program.IsEnabled || program.RewardServiceId is not { } service)
        {
            return 0;
        }

        var earned = 0;
        while (balance >= program.StampTarget)
        {
            db.LoyaltyStampEntries.Add(LoyaltyStampEntry.Convert(ids, program.BrandId, brandCustomerId, program.StampTarget, now));
            db.LoyaltyRewards.Add(LoyaltyReward.Earn(ids, program.BrandId, brandCustomerId, service, program.RewardExpiresOn(today), now));
            balance -= program.StampTarget;
            earned++;
        }

        return earned;
    }

    /// <summary>
    /// Kural değişince sayacı hedefe ulaşan bütün kartları hakka dönüştürür (ör. hedef 10 → 6). Kart başına kilit alınır; yazılan hak
    /// sayısını döner. Çağıran kaydeder.
    /// </summary>
    // Kural: dilim-08 kabul kriteri 9
    public static async Task<int> SettleAllAsync(
        SalesDbContext db, IIdGenerator ids, LoyaltyProgram program, LocalDate today, Instant now, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(program);
        if (!program.IsEnabled || program.RewardServiceId is null)
        {
            return 0;
        }

        var target = program.StampTarget;
        var due = await db.LoyaltyStampEntries.AsNoTracking()
            .Where(e => e.BrandId == program.BrandId)
            .GroupBy(e => e.BrandCustomerId)
            .Where(g => g.Sum(e => e.Delta) >= target)
            .Select(g => g.Key)
            .ToListAsync(ct);
        var earned = 0;
        foreach (var brandCustomerId in due)
        {
            await LockCardAsync(db, brandCustomerId, ct);
            var balance = await BalanceAsync(db, program.BrandId, brandCustomerId, ct);
            earned += Settle(db, ids, program, brandCustomerId, balance, today, now);
        }

        return earned;
    }
}
