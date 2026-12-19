using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary>
/// Arşivlenen markada Sales'in payı (kisisel-veri-envanteri.md § 7 E5): personelin yazdığı serbest metinler (gün kapatma farkı
/// açıklaması, stok ve sayım notu, damga düzeltme nedeni, hediye çeki iptal nedeni) boşalır; müşteri veya personel adı geçebilir.
/// Tutarlar, yöntemler ve durumlar kalır. Ödeme, paket, damga ve hediye çekinin müşteri bağı kartın anonimleşmesiyle gider.
/// </summary>
internal sealed class SalesArchivedBrandPurger(SalesDbContext db) : IArchivedBrandPurger
{
    public string Name => "Sales";

    public async Task<int> PurgeAsync(Guid brandId, Instant now, CancellationToken ct) =>
        // Farklı günde açıklama zorunludur (ck_cash_day_closes_note): metin boş dizeye iner.
        await db.CashDayCloses.Where(c => c.BrandId == brandId && c.DifferenceNote != null && c.DifferenceNote != string.Empty)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.DifferenceNote, string.Empty), ct)
        + await db.StockCounts.Where(c => c.BrandId == brandId && c.Note != null)
            .ExecuteUpdateAsync(s => s.SetProperty(c => c.Note, (string?)null), ct)
        + await db.ProductStockMovements.Where(m => m.BrandId == brandId && m.Note != null)
            .ExecuteUpdateAsync(s => s.SetProperty(m => m.Note, (string?)null), ct)
        + await db.LoyaltyStampEntries.Where(e => e.BrandId == brandId && e.Reason != null)
            .ExecuteUpdateAsync(s => s.SetProperty(e => e.Reason, (string?)null), ct)
        + await db.GiftVouchers.Where(v => v.BrandId == brandId && v.CancelReason != null)
            .ExecuteUpdateAsync(s => s.SetProperty(v => v.CancelReason, (string?)null), ct);
}
