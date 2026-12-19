using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Retention;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Features.AppointmentLink;
using Omvila.Modules.Scheduling.Features.Appointments;
using Omvila.Modules.Scheduling.Features.Approvals;
using Omvila.Modules.Scheduling.Features.Calendar;
using Omvila.Modules.Scheduling.Features.Completion;
using Omvila.Modules.Scheduling.Features.Deposits;
using Omvila.Modules.Scheduling.Features.PublicBooking;
using Omvila.Modules.Scheduling.Features.Slots;
using Omvila.Modules.Scheduling.Features.Waitlist;
using Omvila.Modules.Scheduling.Features.Today;
using Omvila.Modules.Scheduling.Features.WalkIns;
using Omvila.Modules.Scheduling.Infrastructure;
using Omvila.Modules.Scheduling.Infrastructure.Availability;
using Omvila.Modules.Scheduling.Infrastructure.ConflictGuard;
using Omvila.Modules.Scheduling.IntegrationEventHandlers;
using Omvila.Modules.Scheduling.Jobs;

namespace Omvila.Modules.Scheduling;

/// <summary>
/// Scheduling modülü girişi (D2: randevu alanı ve kalıcılığı, müsaitlik motoru ve anlık görüntü yükleyicisi, çakışma
/// engeli ve yazma yolu: AppointmentWriter; panel takvimi, boş saat arama ve randevu uçları; rezervasyon sayfası ve SMS bağlantısı (/r/) uçları; IAppointmentQueries; MarkNoShows ve ExtendRecurringSeries işleri). D3: onay akışı (onay, red, kuyruk) ve
/// ExpireAppointmentHolds işi. D4: "Kapora geldi" (tahsilat kaydı Sales IDepositPayments ile aynı transaction'da) ve
/// "Kaporasız onayla". D5: bekleme listesi (teklif motoru, saat tutma, /b/ bağlantısı, ExpireWaitlistOffers ve
/// ExpireWaitlistEntries işleri; T-90).
/// Yükleyici Tenancy (IBranchScheduleQueries) ve Catalog (IServiceOffers), randevu uçları Customers (ICustomerDirectory)
/// ve Platform (ISubscriptionQueries) sözleşmelerine dayanır.
/// </summary>
public static class SchedulingModule
{
    public static IServiceCollection AddSchedulingModule(this IServiceCollection services, IConfiguration configuration)
    {
        services.AddOptions<SchedulingOptions>()
            .Bind(configuration.GetSection(SchedulingOptions.Section))
            .Validate(o => o.IsValid(), "Scheduling ayarları eksik veya geçersiz (appsettings \"Scheduling\").");
        services.AddModuleDbContext<SchedulingDbContext>(SchedulingDbContext.Schema);
        services.AddExpiredRecordPurger<SchedulingRecordPurger>();
        services.AddScoped<AvailabilitySnapshotLoader>();
        services.AddScoped<AppointmentLocks>();
        services.AddScoped<AppointmentWriter>();
        services.AddScoped<HoldExpiry>();
        services.AddScoped<UndeliveredMessages>();
        services.AddSingleton<TransferCodeGenerator>();
        services.AddScoped<AppointmentDetailReader>();
        services.AddScoped<ManageAppointmentCreator>();
        services.AddScoped<PublicAppointmentCreator>();
        services.AddScoped<ManageAppointmentChanges>();
        services.AddScoped<AppointmentLinkResolver>();
        services.AddScoped<PublicAppointmentLinkChanges>();
        services.AddScoped<CalendarReader>();
        AddContractImplementations(services);
        AddApprovalsAndDeposits(services);
        services.AddScoped<BranchQueueNumbers>();
        services.AddScoped<WalkInTickets>();
        services.AddScoped<WalkInQueueReader>();
        services.AddScoped<TodayReader>();
        services.AddScoped<AppointmentCompletions>();
        services.AddScoped<WaitlistOfferEngine>();
        services.AddScoped<WaitlistInput>();
        services.AddScoped<WaitlistViewMapper>();
        services.AddScoped<WaitlistManagement>();
        services.AddScoped<PublicWaitlist>();
        services.AddIntegrationEventHandler<AppointmentDeclined, OfferVacatedSlotToWaitlist>();
        services.AddIntegrationEventHandler<AppointmentApprovalExpired, OfferVacatedSlotToWaitlist>();
        services.AddIntegrationEventHandler<AppointmentCancelledByCustomer, OfferVacatedSlotToWaitlist>();
        services.AddIntegrationEventHandler<AppointmentCancelledBySalon, OfferVacatedSlotToWaitlist>();
        services.AddIntegrationEventHandler<AppointmentStaffNotified, RecordStaffNotification>();
        services.AddPeriodicJob<ExpireWaitlistOffers, SchedulingOptions>(o => Duration.FromSeconds(o.ExpireWaitlistOffersIntervalSeconds));
        services.AddPeriodicJob<ExpireWaitlistEntries, SchedulingOptions>(o => Duration.FromMinutes(o.ExpireWaitlistEntriesIntervalMinutes));
        services.AddPeriodicJob<ExpireAppointmentHolds, SchedulingOptions>(
            o => Duration.FromSeconds(o.ExpireAppointmentHoldsIntervalSeconds));
        AddJobsAndReporting(services);
        // Demo verisi (--role=seed; T-74, T-114): randevular AppointmentWriter ile, bekleme kaydı ve kapıda sıra; --reset'te markanın satırları.
        services.AddScoped(sp => new DemoData.SchedulingDemoData(
            sp.GetRequiredService<SchedulingDbContext>(), sp.GetRequiredService<AppointmentWriter>(),
            sp.GetRequiredService<Tenancy.Contracts.ITenantQueries>(), sp.GetRequiredService<Tenancy.Contracts.IBrandBankAccounts>(),
            sp.GetRequiredService<Customers.Contracts.ICustomerDirectory>(), sp.GetRequiredService<Sales.Contracts.IDepositPayments>(),
            sp.GetRequiredService<BranchQueueNumbers>(), sp.GetRequiredService<SharedKernel.IIdGenerator>()));
        services.AddBrandDataEraser<SchedulingDbContext>();
        return services;
    }

    // Onay, kapora ve müşteri kartı SMS'i (T-67, T-82, T-83, T-140).
    private static void AddApprovalsAndDeposits(IServiceCollection services)
    {
        services.AddScoped<AppointmentApprovals>();
        services.AddScoped<ApprovalQueueReader>();
        services.AddScoped<DepositReceipts>();
        services.AddScoped<Features.StaffPermissionGate>();
        services.AddScoped<DepositFollowUps>();
        services.AddScoped<Features.CustomerSms.CustomerSmsSender>();
    }

    // Gelmedi ve seri işleri; Dilim 6 (T-120): Genel bakış ve gün sonu özeti.
    private static void AddJobsAndReporting(IServiceCollection services)
    {
        services.AddArchivedBrandPurger<SchedulingArchivedBrandPurger>();
        services.AddPeriodicJob<MarkNoShows, SchedulingOptions>(o => Duration.FromSeconds(o.MarkNoShowsIntervalSeconds));
        services.AddPeriodicJob<ExtendRecurringSeries, SchedulingOptions>(
            o => Duration.FromMinutes(o.ExtendRecurringSeriesIntervalMinutes));
        services.AddScoped<Features.Overview.OverviewReader>();
        services.AddPeriodicJob<SendDailySummaries, SchedulingOptions>(o => Duration.FromSeconds(o.SendDailySummariesIntervalSeconds));
        services.AddPeriodicJob<SendUnansweredRequestDigests, SchedulingOptions>(o => Duration.FromMinutes(o.SendUnansweredRequestDigestsIntervalMinutes));
    }

    // Diğer modüllere açılan sözleşmelerin uygulamaları. Müşteri birleştirme ve KVKK silmesi (T-92): randevular, seriler,
    // bekleme kayıtları ve kapıda sıra biletleri.
    private static void AddContractImplementations(IServiceCollection services)
    {
        services.AddScoped<IAppointmentQueries, AppointmentQueries>();
        // Platform paneli randevu sayıları (yalnız platform bağlamında).
        services.AddScoped<IPlatformAppointmentStats, Infrastructure.PlatformAppointmentStats>();
        services.AddScoped<IAppointmentReviewLinks, AppointmentReviewLinks>();
        // D5 müşteri uygulaması Randevularım (T-104).
        services.AddScoped<Features.Me.MeAppointmentReader>();
        services.AddScoped<CustomerDataParticipant>();
        services.AddScoped<Customers.Contracts.ICustomerMergeParticipant>(sp => sp.GetRequiredService<CustomerDataParticipant>());
        services.AddScoped<Customers.Contracts.ICustomerErasureParticipant>(sp => sp.GetRequiredService<CustomerDataParticipant>());
        services.AddScoped<Customers.Contracts.IBrandDataExportParticipant, AppointmentsExportParticipant>();
    }

    public static IEndpointRouteBuilder MapSchedulingEndpoints(this IEndpointRouteBuilder app)
    {
        CalendarEndpoints.Map(app);
        SlotSearchEndpoints.Map(app);
        ManageAppointmentEndpoints.Map(app);
        ApprovalEndpoints.Map(app);
        DepositEndpoints.Map(app);
        Features.CustomerSms.CustomerSmsEndpoints.Map(app);
        WalkInEndpoints.Map(app);
        TodayEndpoints.Map(app);
        CompletionEndpoints.Map(app);
        PublicAvailabilityEndpoints.Map(app);
        PublicAppointmentEndpoints.Map(app);
        PublicAppointmentLinkEndpoints.Map(app);
        Features.Me.MeAppointmentEndpoints.Map(app);
        WaitlistEndpoints.Map(app);
        Features.Overview.OverviewEndpoints.Map(app);
        return app;
    }
}
