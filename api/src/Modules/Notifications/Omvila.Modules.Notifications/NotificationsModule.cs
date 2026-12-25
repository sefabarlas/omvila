using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Features.Devices;
using Omvila.Modules.Notifications.Features.InAppNotifications;
using Omvila.Modules.Notifications.Features.Preferences;
using Omvila.Modules.Notifications.Features.Sms;
using Omvila.Modules.Notifications.Features.SmsDeliveryReports;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.Modules.Notifications.IntegrationEventHandlers;
using Omvila.Modules.Notifications.Jobs;
using Omvila.Modules.Reviews.Contracts;
using Omvila.Modules.Scheduling.Contracts;

namespace Omvila.Modules.Notifications;

/// <summary>
/// Notifications modülü girişi: telefona SMS (sistem şablonu, sahte sağlayıcı), kontör defteri; D2'de randevu olaylarından
/// müşteri SMS'leri ve zamanlanmış hatırlatmalar (Scheduling olayları; Customers ve Tenancy sözleşmeleriyle); D3'te
/// kontör düşümü, gönderen adı, geri çekilmeli tekrar, teslim raporu webhook'u, cihaz kaydı ve push (SMS'e geri düşme).
/// </summary>
public static class NotificationsModule
{
    public static IServiceCollection AddNotificationsModule(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<NotificationsOptions>()
            .Bind(configuration.GetSection(NotificationsOptions.Section))
            .Validate(o => o.IsValid(), "Notifications ayarları eksik veya geçersiz (appsettings \"Notifications\").");
        services.AddOptions<OpsAlertOptions>()
            .Bind(configuration.GetSection(OpsAlertOptions.Section))
            .Validate(o => o.IsValid(), "Platform:OpsAlertEmail geçerli bir e-posta adresi değil veya Platform:AdminPanelBaseUrl / ile biten mutlak adres değil.")
            .ValidateOnStart();
        services.AddModuleDbContext<NotificationsDbContext>(NotificationsDbContext.Schema);
        services.AddScoped<INotificationOutbox, NotificationOutbox>();
        services.AddScoped<ICreditLedger, CreditLedger>();
        AddPlatformServices(services);
        AddDispatch(services);
        AddAppointmentSms(services);
        services.AddScoped<InAppNotifier>();
        services.AddScoped<ICustomerDevices, CustomerDevices>();
        services.AddScoped<ICustomerAppDataEraser, CustomerAppDataEraser>();
        services.AddScoped<IUserAppDataEraser, UserAppDataEraser>();
        services.AddScoped<SmsUsage>();
        // Demo verisi --reset (T-74): markanın bildirim kuyruğu, kontör defteri, cihazları ve panel bildirimleri.
        services.AddDemoData();
        services.AddIntegrationEventHandler<BranchDailySummaryReady, NotifyDailySummary>();
        services.AddIntegrationEventHandler<SmsCreditsLow, NotifyCreditsLow>();
        services.AddIntegrationEventHandler<SmsCreditsInsufficient, NotifyCreditsLow>();
        AddOwnerEmails(services);
        services.AddIntegrationEventHandler<AppointmentConfirmed, SendAppointmentConfirmation>();
        services.AddIntegrationEventHandler<AppointmentRescheduled, NotifyAppointmentRescheduled>();
        services.AddIntegrationEventHandler<AppointmentCancelledBySalon, NotifyAppointmentCancelledBySalon>();
        services.AddIntegrationEventHandler<AppointmentCancelledByCustomer, CancelRemindersOnCustomerCancel>();
        services.AddIntegrationEventHandler<AppointmentCancelledByCustomer, NotifyAppointmentCancelledByCustomer>();
        services.AddIntegrationEventHandler<AppointmentRequested, NotifyAppointmentRequested>();
        services.AddIntegrationEventHandler<AppointmentApproved, NotifyAppointmentApproved>();
        services.AddIntegrationEventHandler<AppointmentDeclined, NotifyAppointmentDeclined>();
        services.AddIntegrationEventHandler<AppointmentApprovalExpired, NotifyAppointmentApprovalExpired>();
        services.AddIntegrationEventHandler<AppointmentRequested, NotifyApprovalNeeded>();
        services.AddIntegrationEventHandler<AppointmentApproved, ResolveApprovalNotifications>();
        services.AddIntegrationEventHandler<AppointmentDeclined, ResolveApprovalNotifications>();
        services.AddIntegrationEventHandler<AppointmentApprovalExpired, ResolveApprovalNotifications>();
        services.AddIntegrationEventHandler<AppointmentDepositReceived, NotifyDepositReceived>();
        services.AddIntegrationEventHandler<AppointmentDepositReceived, ResolveApprovalNotifications>();
        services.AddIntegrationEventHandler<AppointmentDepositReported, NotifyDepositReported>();
        services.AddIntegrationEventHandler<AppointmentDepositReminded, NotifyDepositReminded>();
        services.AddIntegrationEventHandler<ReviewInviteScheduled, NotifyReviewInvite>();
        services.AddIntegrationEventHandler<ReviewReceived, NotifyReviewReceived>();
        services.AddIntegrationEventHandler<WaitlistOfferCreated, NotifyWaitlistOffer>();
        services.AddIntegrationEventHandler<WalkInTicketCreated, NotifyWalkInQueue>();
        return services;
    }

    // Gönderim ve teslim durumu (SMS raporu Verimor'da webhook'la, Mutlucell'de sorguyla; WhatsApp durumu sorguyla; T-176, T-03).
    private static void AddPlatformServices(IServiceCollection services)
    {
        // Platform paneli: bakiyeler, kontör hareketleri, gönderen adı ve platform kontör eklemesi (K4).
        services.AddScoped<IPlatformCredits, Infrastructure.PlatformCredits>();
        // Platform paneli "Uygulama sürümleri" cihaz sayımı (T-183).
        services.AddScoped<IPlatformDeviceVersions, Infrastructure.PlatformDeviceVersions>();
        // Platform paneli "İletilemeyen mesajlar" (T-185).
        services.AddScoped<IPlatformMessageStats, Infrastructure.PlatformMessageStats>();
    }

    private static void AddDispatch(IServiceCollection services)
    {
        services.AddPeriodicJob<DispatchNotifications, NotificationsOptions>(o => Duration.FromSeconds(o.DispatchIntervalSeconds));
        services.AddPeriodicJob<PollWhatsAppDeliveries, NotificationsOptions>(o => Duration.FromSeconds(o.WhatsAppStatusIntervalSeconds));
        services.AddPeriodicJob<PollSmsDeliveries, NotificationsOptions>(o => Duration.FromSeconds(o.SmsStatusIntervalSeconds));
        services.AddScoped<SmsDeliveryReportHandler>();
    }

    // Randevu ve kapora SMS'lerinin ortak işleri; müşteri kartı "SMS gönder" metinleri (T-140).
    private static void AddAppointmentSms(IServiceCollection services)
    {
        services.AddScoped<AppointmentSms>();
        services.AddScoped<DepositSms>();
        services.AddScoped<IDepositRequestReach, DepositRequestReach>();
        services.AddScoped<ICustomerMessageStatus, CustomerMessageStatus>();
        // Saklama (T-169): bildirim gövdesi, telefon, panel ve uygulama bildirimleri, pasif cihazlar.
        services.AddExpiredRecordPurger<NotificationsRecordPurger>();
        services.AddArchivedBrandPurger<NotificationsArchivedBrandPurger>();
        services.AddScoped<ICustomerSmsDrafts, CustomerSmsDrafts>();
    }

    /// <summary>Notifications uçları: SMS teslim raporu webhook'u, cihaz kaydı, bildirim paneli, SMS özeti ve gönderen adı.</summary>
    // İşletme e-postaları (bildirimler.md § E-posta; T-118, T-143–T-146).
    private static void AddOwnerEmails(IServiceCollection services)
    {
        services.AddScoped<OwnerEmailOnce>();
        // Haftalık özet (brif C9, T-146): pazartesi 09:00 adayları, gönderim olay işleyicisinde.
        services.AddPeriodicJob<QueueWeeklySummaries, NotificationsOptions>(o => Duration.FromMinutes(o.QueueWeeklySummariesIntervalMinutes));
        services.AddIntegrationEventHandler<BrandWeeklySummaryDue, EmailWeeklySummary>();
        services.AddIntegrationEventHandler<UnansweredRequestsDigestReady, EmailUnansweredRequests>();
        services.AddIntegrationEventHandler<Tenancy.Contracts.BrandEmailAdded, EmailOwnerAboutSetup>();
        services.AddIntegrationEventHandler<Integrations.Contracts.CalendarLinkDisconnected, EmailOwnerAboutSetup>();
        AddCustomerEmails(services);
        services.AddIntegrationEventHandler<SmsCreditsLow, EmailCreditsLow>();
        services.AddIntegrationEventHandler<SmsCreditsInsufficient, EmailCreditsLow>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionTrialEnding, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandClosureRequested, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandClosureRejected, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandSuspended, EmailOwnerAboutSuspension>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandReopened, EmailOwnerAboutSuspension>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandSuspended, CancelStaffPushOnSuspension>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionPastDue, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionReadOnly, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionReadOnlySoon, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionCancelled, EmailOwnerAboutSubscription>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionArchiveSoon, EmailOwnerAboutSubscription>();
        // Havale bildirimi sonuçları ve gönderen adı kararı markaya; platform paneli gönderen adı kararı (K4, T-124).
        services.AddScoped<IPlatformSmsSenders, Infrastructure.PlatformSmsSenders>();
        services.AddIntegrationEventHandler<Platform.Contracts.PaymentNoticeMatched, NotifyOwnerAboutPaymentNotice>();
        services.AddIntegrationEventHandler<Platform.Contracts.PaymentNoticeNotFound, NotifyOwnerAboutPaymentNotice>();
        services.AddIntegrationEventHandler<Platform.Contracts.PaymentNoticeRejected, NotifyOwnerAboutPaymentNotice>();
        services.AddIntegrationEventHandler<Platform.Contracts.PaymentNoticeSubmitted, NotifyOwnerAboutPaymentNotice>();
        services.AddIntegrationEventHandler<SmsSenderDecided, NotifyOwnerAboutSmsSender>();
        // OMVILA ekibine işletim alarmı (T-167: platform geneli OTP SMS bütçesi) ve iş bildirimleri (T-180).
        services.AddIntegrationEventHandler<Identity.Contracts.OtpBudgetAlertRaised, EmailOpsAboutOtpBudget>();
        services.AddIntegrationEventHandler<Identity.Contracts.BrandSignedUp, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<Platform.Contracts.PaymentNoticeSubmitted, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<SmsSenderRequested, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<Platform.Contracts.BrandClosureRequested, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionReadOnly, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<Platform.Contracts.SubscriptionCancelled, EmailOpsAboutTeamEvents>();
        services.AddIntegrationEventHandler<Platform.Contracts.StalledOnboardingDigestDue, EmailOpsAboutTeamEvents>();
    }

    // Müşteriye salon adına randevu e-postaları (T-149); SMS ve push işleyicilerinden bağımsız.
    private static void AddCustomerEmails(IServiceCollection services)
    {
        services.AddIntegrationEventHandler<AppointmentConfirmed, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentApproved, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentRequested, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentRescheduled, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentCancelledBySalon, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentDeclined, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<AppointmentApprovalExpired, EmailCustomerAboutAppointment>();
        services.AddIntegrationEventHandler<Customers.Contracts.CustomerAccountDeleted, EmailCustomerAboutAccountDeletion>();
    }

    public static IEndpointRouteBuilder MapNotificationsEndpoints(this IEndpointRouteBuilder app)
    {
        SmsDeliveryReportEndpoints.Map(app);
        DeviceEndpoints.Map(app);
        MeDeviceEndpoints.Map(app);
        InAppNotificationEndpoints.Map(app);
        NotificationPreferenceEndpoints.Map(app);
        MeNotificationEndpoints.Map(app);
        SmsEndpoints.Map(app);
        return app;
    }

    /// <summary>Demo verisi (--role=seed; T-131: bekleyen SMS gönderen adı başvurusu) ve --reset silicisi (T-74).</summary>
    private static void AddDemoData(this IServiceCollection services)
    {
        services.AddScoped(sp => new DemoData.NotificationsDemoData(sp.GetRequiredService<NotificationsDbContext>()));
        services.AddBrandDataEraser<NotificationsDbContext>();
    }
}
