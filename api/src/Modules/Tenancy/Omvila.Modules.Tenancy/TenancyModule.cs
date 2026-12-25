using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Files;
using Omvila.Infrastructure.Http;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.Modules.Tenancy.Features.BankAccount;
using Omvila.Modules.Tenancy.Features.Brand;
using Omvila.Modules.Tenancy.Features.Branches;
using Omvila.Modules.Tenancy.Features.NotificationSettings;
using Omvila.Modules.Tenancy.Features.Onboarding;
using Omvila.Modules.Tenancy.Features.PublicBrand;
using Omvila.Modules.Tenancy.Features.Staff;
using Omvila.SharedKernel;
using Omvila.Modules.Tenancy.Infrastructure;
using Omvila.Modules.Tenancy.Infrastructure.BankAccounts;

namespace Omvila.Modules.Tenancy;

/// <summary>Tenancy modülü girişi: marka, şube, personel ve ayarların kalıcılığı; marka kurma sözleşmesi.</summary>
public static class TenancyModule
{
    public static IServiceCollection AddTenancyModule(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<TenancyOptions>()
            .Bind(configuration.GetSection(TenancyOptions.Section))
            .Validate(o => o.IsValid(), "Tenancy ayarları eksik veya geçersiz (appsettings \"Tenancy\").")
            .ValidateOnStart();
        // IBAN şifreleme anahtarı Staging/Production'da gizli değerden; eksikse açılış durur (T-73 deseni, T-78).
        services.AddSingleton<IValidateOptions<TenancyOptions>, TenancySecretsValidator>();
        services.AddSingleton<IbanProtector>();
        services.AddOptions<Features.Privacy.PrivacyNoticeOptions>()
            .Bind(configuration.GetSection(Features.Privacy.PrivacyNoticeOptions.Section))
            .Validate(o => o.IsValid(), "Legal:StandardPrivacyNoticeVersion eksik veya yyyy-MM-dd değil.");
        services.AddScoped<IBrandBankAccounts, BrandBankAccounts>();
        // Abonelik: faturalama bilgisi ve iptal sonrası arşiv (Platform, ADR-0006 K4).
        services.AddScoped<IBrandBilling, BrandBilling>();
        services.AddArchivedBrandPurger<TenancyArchivedBrandPurger>();
        services.AddModuleDbContext<TenancyDbContext>(TenancyDbContext.Schema);
        services.AddScoped<SlugRegistry>();
        services.AddScoped<ITenantProvisioning, TenantProvisioning>();
        // Aynı anda iki işletme aynı adı alırsa ikincisi 409 olur (kilit kaçarsa son savunma: tek ad dizini).
        services.AddUniqueConstraintError("ix_brands_slug", ErrorCodes.SlugUnavailable);
        services.AddScoped<ITenantQueries, TenantQueries>();
        // Askıdaki markada salon uçlarını kapatan ortak denetim (T-189).
        services.AddScoped<Omvila.Infrastructure.Security.IBrandSuspensionGate, BrandSuspensionGate>();
        services.AddScoped<IBranchScheduleQueries, BranchScheduleQueries>();
        services.AddScoped<PublicBookingQueries>();
        services.AddScoped<IPublicBookingQueries>(sp => sp.GetRequiredService<PublicBookingQueries>());
        services.AddScoped<ICustomerBrandDirectory, CustomerBrandDirectory>();
        // Platform paneli (admin yüzeyi): marka okuma ve durum yazımı (K4).
        services.AddScoped<IPlatformBrandDirectory, PlatformBrandDirectory>();
        services.AddScoped<OnboardingService>();
        services.AddScoped<StaffReader>();
        services.AddScoped<StaffWriter>();
        services.AddScoped<IOnboardingStepProvider, BusinessCreatedStep>();
        services.AddScoped<IOnboardingStepProvider, WorkingHoursStep>();
        services.AddScoped<IOnboardingStepProvider, StaffStep>();
        services.AddScoped<IOnboardingStepProvider, ShareBookingLinkStep>();
        // Demo verisi (--role=seed; T-74): şube, saat, personel, kurulum; --reset'te markanın satırları (marka en son).
        services.AddScoped(sp => new DemoData.TenancyDemoData(
            sp.GetRequiredService<TenancyDbContext>(), sp.GetRequiredService<Identity.Contracts.IStaffMemberships>(),
            sp.GetRequiredService<OnboardingService>(), sp.GetRequiredService<IbanProtector>(), sp.GetRequiredService<IIdGenerator>(), sp.GetRequiredService<NodaTime.IClock>(),
            sp.GetRequiredService<IFileStorage>(), sp.GetRequiredService<IOptions<FileStorageOptions>>().Value,
            sp.GetRequiredService<ImageReencoder>()));
        services.AddBrandDataEraser<TenancyDbContext>(typeof(Domain.Brand));
        return services;
    }

    /// <summary>Tenancy uçlarını eşler (kurulum, marka, logo, şube, personel, personel fotoğrafı, Profilim, rezervasyon sayfası salon kartı).</summary>
    public static IEndpointRouteBuilder MapTenancyEndpoints(this IEndpointRouteBuilder app)
    {
        OnboardingEndpoints.Map(app);
        BrandEndpoints.Map(app);
        Features.BrandLogo.BrandLogoEndpoints.Map(app);
        Features.BrandGallery.BrandGalleryEndpoints.Map(app);
        BankAccountEndpoints.Map(app);
        NotificationSettingsEndpoints.Map(app);
        Features.Privacy.PrivacyEndpoints.Map(app);
        Features.StaffPermissions.StaffPermissionEndpoints.Map(app);
        BranchEndpoints.Map(app);
        StaffEndpoints.Map(app);
        Features.StaffPhoto.StaffPhotoEndpoints.Map(app);
        Features.MyProfile.MyProfileEndpoints.Map(app);
        PublicBrandEndpoints.Map(app);
        return app;
    }
}
