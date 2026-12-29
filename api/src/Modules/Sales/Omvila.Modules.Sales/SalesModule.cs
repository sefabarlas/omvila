using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Sales.Features.Cash;
using Omvila.Modules.Sales.Features.Commissions;
using Omvila.Modules.Sales.Features.CustomerPayments;
using Omvila.Modules.Sales.Infrastructure.Configurations;
using Omvila.SharedKernel;
using Omvila.Modules.Sales.Contracts;
using Omvila.Modules.Sales.Features.Packages;
using Omvila.Modules.Sales.Infrastructure;
using Omvila.Modules.Sales.Jobs;

namespace Omvila.Modules.Sales;

/// <summary>
/// Sales modülü girişi (alan-modeli.md § Modüller: Payment, PaymentAllocation, Package, PackageItem, CustomerPackage,
/// CustomerPackageItem, PackageSessionUsage, CommissionEntry). Kapora havalesinin tahsilat kaydı (<see cref="IDepositPayments"/>),
/// "Tamamla ve ödeme al"ın tahsilatları ile hizmet primi (<see cref="IAppointmentPayments"/>) ve paket seansı defteri
/// (<see cref="IPackageSessions"/>); üçünü de Scheduling istek transaction'ında çağırır. Kendi uçları: paket tanımları, müşteri
/// paketleri, satış ve iade. ExpireCustomerPackages ve ExpireLoyaltyRewards işleri. Kasa günü ve gün kapatma
/// (CashDayClose), müşteri kartı Ödemeler sekmesi.
/// </summary>
public static class SalesModule
{
    public static IServiceCollection AddSalesModule(this IServiceCollection services)
    {
        services.AddOptions<SalesOptions>()
            .BindConfiguration(SalesOptions.Section)
            .Validate(o => o.IsValid(), "Sales ayarları eksik veya geçersiz (appsettings \"Sales\").");
        services.AddModuleDbContext<SalesDbContext>(SalesDbContext.Schema);
        services.AddScoped<IDepositPayments, DepositPayments>();
        services.AddScoped<IAppointmentPayments, AppointmentPayments>();
        services.AddScoped<IPackageSessions, PackageSessions>();
        services.AddScoped<ILoyaltyCards, LoyaltyCards>();
        AddGiftVouchers(services);
        AddProducts(services);
        services.AddScoped<Features.Loyalty.LoyaltyCardReader>();
        services.AddScoped<ICustomerPackageBadges, CustomerPackageBadges>();
        services.AddScoped<PackageReader>();
        services.AddScoped<PackageSales>();
        services.AddScoped<PackageTransfers>();
        services.AddPeriodicJob<ExpireCustomerPackages, SalesOptions>(o => Duration.FromMinutes(o.ExpireCustomerPackagesIntervalMinutes));
        services.AddPeriodicJob<ExpireLoyaltyRewards, SalesOptions>(o => Duration.FromMinutes(o.ExpireLoyaltyRewardsIntervalMinutes));
        services.AddScoped<PaymentRows>();
        services.AddScoped<CashDays>();
        services.AddScoped<CustomerPaymentReader>();
        // D5 müşteri uygulaması Paketlerim ve Ödemelerim (T-104).
        services.AddScoped<Features.Me.MeWalletReader>();
        AddQueries(services);
        // Dilim 6 raporlar (T-120): hak edilen gelir, tahsilat, prim raporu; net tahsilat Genel bakış ve gün sonu özeti için.
        services.AddScoped<ICollectionQueries, CollectionLedger>();
        // Platform paneli "Kullandığı özellikler" (T-185).
        services.AddScoped<IPlatformSalesStats, PlatformSalesStats>();
        services.AddScoped<Features.Reports.ReportReader>();
        services.AddScoped<Features.Reports.CommissionReportReader>();
        services.AddUniqueConstraintError(CashDayCloseConfiguration.BranchDayIndex, ErrorCodes.CashDayAlreadyClosed);
        // Müşteri birleştirme ve KVKK silmesi (T-92): tahsilatlar.
        services.AddArchivedBrandPurger<SalesArchivedBrandPurger>();
        services.AddScoped<CustomerPaymentsParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerPaymentsParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerPaymentsParticipant>());
        services.AddScoped<CustomerPackagesParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerPackagesParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerPackagesParticipant>());
        services.AddScoped<CustomerLoyaltyParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerLoyaltyParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerLoyaltyParticipant>());
        services.AddScoped<Customers.Contracts.IBrandDataExportParticipant, PaymentsExportParticipant>();
        // Demo verisi (--role=seed; T-114): paketler, tahsilatlar, prim, kapatılmış kasa günü, ürünler ve stok (C3).
        services.AddScoped(sp => new DemoData.SalesDemoData(
            sp.GetRequiredService<SalesDbContext>(), sp.GetRequiredService<Tenancy.Contracts.ITenantQueries>(),
            sp.GetRequiredService<Catalog.Contracts.IStaffServiceAssignments>(), sp.GetRequiredService<IIdGenerator>(),
            sp.GetRequiredService<Customers.Contracts.ICustomerDirectory>()));
        // Demo verisi --reset (T-74): markanın tahsilat, paket ve prim kayıtları.
        services.AddBrandDataEraser<SalesDbContext>();
        return services;
    }

    /// <summary>Diğer modüllerin sorduğu okumalar: prim ve hizmetin paket ile sadakat kartındaki kullanımı (pasifleştirme denetimi, B8).</summary>
    private static void AddQueries(IServiceCollection services)
    {
        services.AddScoped<ICommissionQueries, CommissionQueries>();
        services.AddScoped<MyCommissionSummaryReader>();
        services.AddScoped<IServiceUsageQueries, ServiceUsageQueries>();
    }

    /// <summary>Hediye çeki (C4, dilim-09): satış, liste, kullanım, süre dolumu, birleştirme ve KVKK.</summary>
    private static void AddGiftVouchers(IServiceCollection services)
    {
        services.AddScoped<IGiftVouchers, GiftVouchers>();
        services.AddSingleton<Domain.GiftVoucherCode>();
        services.AddScoped<Features.GiftVouchers.GiftVoucherSales>();
        services.AddScoped<Features.GiftVouchers.GiftVoucherReader>();
        services.AddPeriodicJob<ExpireGiftVouchers, SalesOptions>(o => Duration.FromMinutes(o.ExpireGiftVouchersIntervalMinutes));
        services.AddScoped<CustomerGiftVouchersParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerGiftVouchersParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerGiftVouchersParticipant>());
        services.AddScoped<CustomerProductSalesParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerProductSalesParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerProductSalesParticipant>());
        services.AddScoped<Customers.Contracts.IBrandDataExportParticipant, ProductSalesExportParticipant>();
    }

    /// <summary>Ürün satışı ve stok (C3, dilim-11): katalog, stok defteri, hareket ve sayım.</summary>
    private static void AddProducts(IServiceCollection services)
    {
        services.AddScoped<Features.Products.ProductReader>();
        services.AddScoped<Features.Products.ProductCatalog>();
        services.AddScoped<Features.Products.ProductStock>();
        services.AddScoped<Features.ProductSales.ProductSaleWriter>();
        services.AddScoped<Features.ProductSales.ProductSaleReader>();
        services.AddScoped<Features.ProductSales.AppointmentProductSales>();
        services.AddScoped<IProductSales>(sp => sp.GetRequiredService<Features.ProductSales.AppointmentProductSales>());
    }

    public static IEndpointRouteBuilder MapSalesEndpoints(this IEndpointRouteBuilder app)
    {
        PackageEndpoints.Map(app);
        CustomerPackageEndpoints.Map(app);
        CashDayEndpoints.Map(app);
        CustomerPaymentEndpoints.Map(app);
        Features.Me.MeWalletEndpoints.Map(app);
        CommissionEndpoints.Map(app);
        Features.Reports.ReportEndpoints.Map(app);
        Features.Loyalty.LoyaltyProgramEndpoints.Map(app);
        Features.Loyalty.CustomerLoyaltyCardEndpoints.Map(app);
        Features.GiftVouchers.GiftVoucherEndpoints.Map(app);
        Features.Products.ProductEndpoints.Map(app);
        Features.ProductSales.ProductSaleEndpoints.Map(app);
        return app;
    }
}
