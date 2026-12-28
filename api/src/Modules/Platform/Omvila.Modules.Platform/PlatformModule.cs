using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Platform.Contracts;
using Omvila.Modules.Platform.Features.AdminApprovals;
using Omvila.Modules.Platform.Features.AdminAudit;
using Omvila.Modules.Platform.Features.AdminBrands;
using Omvila.Modules.Platform.Features.AdminFinance;
using Omvila.Modules.Platform.Features.AdminPlans;
using Omvila.Modules.Platform.Features.AppVersions;
using Omvila.Modules.Platform.Features.LaunchNotifications;
using Omvila.Modules.Platform.Features.ManageSubscription;
using Omvila.Modules.Platform.Features.PaymentNotices;
using Omvila.Modules.Platform.Features.TrialCampaigns;
using Omvila.Modules.Platform.Infrastructure;
using Omvila.Modules.Platform.Infrastructure.Configurations;
using Omvila.Modules.Platform.Jobs;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform;

/// <summary>
/// Platform modülü girişi (D1: plan ve deneme aboneliği; D5: denetim kaydı IAuditLog; D6: platform paneli, abonelik durum makinesi ve
/// AdvanceSubscriptionStatuses işi, fatura, havale bildirimi, salonun abonelik uçları, eşleştirme servisi IPaymentNoticeSettlement; onay
/// kuyrukları, banka hareketleri, abonelikler, denetim kaydı ve planlar).
/// </summary>
public static class PlatformModule
{
    public static IServiceCollection AddPlatformModule(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<PlatformOptions>()
            .Bind(configuration.GetSection(PlatformOptions.Section))
            .Validate(o => o.IsValid(), "Platform ayarları eksik veya geçersiz (appsettings \"Platform\").")
            .ValidateOnStart(); // Canlıda yanlış girilen OMVILA IBAN'ı kayıt anında değil, dağıtımda (api sağlıksız) yakalanır.
        services.AddModuleDbContext<PlatformDbContext>(PlatformDbContext.Schema);
        services.AddExpiredRecordPurger<PlatformRecordPurger>();
        services.AddScoped<ISubscriptionProvisioning, SubscriptionProvisioning>();
        services.AddScoped<ISubscriptionQueries, SubscriptionQueries>();
        services.AddScoped<IAuditLog, AuditLog>();
        services.AddScoped<IAuditLogRetention, AuditLogRetention>();
        services.AddSingleton<PlanSeeder>();
        services.AddScoped<InvoiceNumberAllocator>();
        services.AddScoped<SubscriptionBilling>();
        services.AddScoped<SubscriptionAccount>();
        services.AddScoped<PlanSelection>().AddScoped<PaymentNoticeIntake>();
        // Platform paneli eşleştirmesi (adminMatchPaymentNotice) bunu çağırır (T-118).
        services.AddScoped<IPaymentNoticeSettlement, PaymentNoticeSettlement>();
        services.AddPeriodicJob<AdvanceSubscriptionStatuses, PlatformOptions>(o => Duration.FromMinutes(o.AdvanceSubscriptionStatusesIntervalMinutes));
        // T-180: OMVILA ekibine "kurulumda takılan işletmeler" e-postası.
        services.AddPeriodicJob<QueueStalledOnboardingDigest, PlatformOptions>(o => Duration.FromMinutes(o.QueueStalledOnboardingDigestIntervalMinutes));
        // E5: günlük; aralık PurgeExpiredRecords ile aynı ayar (Retention:PurgeIntervalMinutes).
        services.AddPeriodicJob<PurgeArchivedBrandData, RetentionOptions>(o => Duration.FromMinutes(o.PurgeIntervalMinutes));
        // Eşzamanlı iki bildirimden ikincisi bekleyen bildirim indeksine takılır.
        services.AddUniqueConstraintError(PaymentNoticeConfiguration.PendingIndex, ErrorCodes.PaymentNoticeAlreadyPending);
        services.AddUniqueConstraintError(BrandClosureRequestConfiguration.PendingIndex, ErrorCodes.InvalidStateTransition);
        // Platform paneli (admin yüzeyi; T-119): onay sayıları, genel bakış ve markalar okuma modeli.
        services.AddScoped<IPendingApprovalCounts, PendingApprovals>();
        services.AddScoped<AdminBrandReader>().AddScoped<BrandSuspensionEffects>();
        services.AddScoped<AdminBrandAttentionReader>();
        services.AddScoped<AdminBrandSuspensionReader>();
        services.AddScoped<AdminBrandActivityReader>();
        services.AddScoped<AdminBrandUsageReader>();
        // Onay kuyrukları, banka hareketleri, abonelikler, denetim kaydı ve planlar (T-124).
        services.AddScoped<PaymentNoticeReview>();
        services.AddScoped<Features.BrandClosure.BrandClosures>();
        services.AddScoped<BankTransactionBook>();
        services.AddScoped<AdminSubscriptionReader>();
        services.AddScoped<AuditLogReader>();
        services.AddScoped<PlanCatalog>();
        services.AddUniqueConstraintError(PlatformBankTransactionConfiguration.ReferenceIndex, ErrorCodes.BankTransactionDuplicate);
        services.AddUniqueConstraintError(PlatformBankTransactionConfiguration.MatchedNoticeIndex, ErrorCodes.BankTransactionAlreadyMatched);
        // Demo verisi --reset (T-74): markanın aboneliği.
        // Demo verisi (--role=seed; T-131): abonelik durumları, fatura, havale bildirimi, banka hareketi, denetim kaydı.
        services.AddScoped(sp => new DemoData.PlatformDemoData(
            sp.GetRequiredService<PlatformDbContext>(), sp.GetRequiredService<SubscriptionBilling>(), sp.GetRequiredService<InvoiceNumberAllocator>(),
            sp.GetRequiredService<IIdGenerator>(), sp.GetRequiredService<Microsoft.Extensions.Options.IOptions<PlatformOptions>>()));
        services.AddBrandDataEraser<PlatformDbContext>();
        // "Yakında yayında" sayfasının açılış duyurusu kaydı (T-153).
        services.AddLaunchNotificationRateLimiting();
        // Mobil sürüm kuralı ve 426 denetimi (T-183).
        services.AddScoped<AppVersionPolicyBook>();
        services.AddSingleton<AppVersionGateCache>();
        // Deneme kampanyaları (T-188); eşzamanlı iki kayıttan ikincisi dışlama kısıtına takılır.
        services.AddScoped<TrialCampaignBook>();
        services.AddUniqueConstraintError(TrialCampaignConfiguration.DatesConstraint, ErrorCodes.TrialCampaignOverlap);
        return services;
    }

    /// <summary>Platform uçlarını eşler (admin-overview, admin-brands, admin-approvals, admin-finance, admin-audit, admin-plans, admin-app-versions, manage-subscription, public-launch, public-app, public-trial).</summary>
    public static IEndpointRouteBuilder MapPlatformEndpoints(this IEndpointRouteBuilder app)
    {
        AdminBrandEndpoints.Map(app);
        AdminApprovalEndpoints.Map(app);
        AdminFinanceEndpoints.Map(app);
        AdminAuditEndpoints.Map(app);
        AdminPlanEndpoints.Map(app);
        ManageSubscriptionEndpoints.Map(app);
        Features.BrandClosure.BrandClosureEndpoints.Map(app);
        LaunchNotificationEndpoints.Map(app);
        AppVersionEndpoints.Map(app);
        TrialCampaignEndpoints.Map(app);
        return app;
    }

    /// <summary>
    /// Mobil sürüm denetimi (426 app_update_required; T-183). UseOmvilaDbSession'dan sonra çağrılır: kuralları açık oturumdan okur.
    /// </summary>
    public static IApplicationBuilder UseAppVersionGate(this IApplicationBuilder app) =>
        app.UseMiddleware<AppVersionGateMiddleware>();
}
