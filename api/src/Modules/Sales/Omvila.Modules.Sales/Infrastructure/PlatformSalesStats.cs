using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure;

/// <summary><see cref="IPlatformSalesStats"/>: platform okuma servisi (ADR-0006); başka bağlamda çağrı programlama hatasıdır.</summary>
internal sealed class PlatformSalesStats(SalesDbContext db, ITenantContext tenant) : IPlatformSalesStats
{
    // Kural: dilim-12 KK5; sayılan kayıtlar docs/acik-sorular.md T-185 (11)
    public async Task<PlatformSalesUsage> GetUsageAsync(Guid brandId, Instant since, CancellationToken ct)
    {
        if (!tenant.Scope.IsPlatform)
        {
            throw new DomainException("Platform okuma servisi yalnız platform bağlamında çağrılır (ADR-0006).");
        }

        var payments = db.Payments.AsNoTracking()
            .Where(p => p.BrandId == brandId && p.PaidUtc >= since && p.Status != PaymentStatus.Voided);
        return new PlatformSalesUsage(
            Deposits: await payments.CountAsync(p => p.IsDeposit, ct),
            CashPayments: await payments.CountAsync(
                p => !p.IsDeposit && (p.Method == PaymentMethod.Cash || p.Method == PaymentMethod.Card || p.Method == PaymentMethod.Transfer), ct),
            PackagesSold: await db.CustomerPackages.AsNoTracking().CountAsync(
                p => p.BrandId == brandId && p.PurchasedUtc >= since && p.TransferredFromCustomerPackageId == null, ct),
            LoyaltyStamps: await db.LoyaltyStampEntries.AsNoTracking().CountAsync(
                e => e.BrandId == brandId && e.OccurredUtc >= since && e.Kind == LoyaltyStampKind.Earned, ct),
            GiftVouchersSold: await db.GiftVouchers.AsNoTracking().CountAsync(
                v => v.BrandId == brandId && v.SoldUtc >= since && v.Status != GiftVoucherStatus.Cancelled, ct),
            ProductSales: await db.ProductSales.AsNoTracking().CountAsync(s => s.BrandId == brandId && s.SoldUtc >= since, ct),
            LoyaltyEnabled: await db.LoyaltyPrograms.AsNoTracking().AnyAsync(l => l.BrandId == brandId && l.IsEnabled, ct));
    }
}
