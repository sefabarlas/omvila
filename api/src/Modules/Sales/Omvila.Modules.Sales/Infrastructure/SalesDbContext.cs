using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure;

internal sealed class SalesDbContext(DbContextOptions<SalesDbContext> options) : DbContext(options)
{
    public const string Schema = "sales";

    public DbSet<Payment> Payments => Set<Payment>();

    public DbSet<PaymentAllocation> PaymentAllocations => Set<PaymentAllocation>();

    public DbSet<CommissionEntry> CommissionEntries => Set<CommissionEntry>();

    public DbSet<Package> Packages => Set<Package>();

    public DbSet<PackageItem> PackageItems => Set<PackageItem>();

    public DbSet<CustomerPackage> CustomerPackages => Set<CustomerPackage>();

    public DbSet<CustomerPackageItem> CustomerPackageItems => Set<CustomerPackageItem>();

    public DbSet<PackageSessionUsage> PackageSessionUsages => Set<PackageSessionUsage>();

    public DbSet<CashDayClose> CashDayCloses => Set<CashDayClose>();

    public DbSet<LoyaltyProgram> LoyaltyPrograms => Set<LoyaltyProgram>();

    public DbSet<LoyaltyStampEntry> LoyaltyStampEntries => Set<LoyaltyStampEntry>();

    public DbSet<LoyaltyReward> LoyaltyRewards => Set<LoyaltyReward>();

    public DbSet<GiftVoucher> GiftVouchers => Set<GiftVoucher>();

    public DbSet<GiftVoucherRedemption> GiftVoucherRedemptions => Set<GiftVoucherRedemption>();

    public DbSet<Product> Products => Set<Product>();

    public DbSet<ProductStockMovement> ProductStockMovements => Set<ProductStockMovement>();

    public DbSet<StockCount> StockCounts => Set<StockCount>();

    public DbSet<StockCountLine> StockCountLines => Set<StockCountLine>();

    public DbSet<ProductSale> ProductSales => Set<ProductSale>();

    public DbSet<ProductSaleLine> ProductSaleLines => Set<ProductSaleLine>();

    public DbSet<ProductReturn> ProductReturns => Set<ProductReturn>();

    public DbSet<ProductReturnRefund> ProductReturnRefunds => Set<ProductReturnRefund>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasDefaultSchema(Schema);
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(SalesDbContext).Assembly);
    }
}
