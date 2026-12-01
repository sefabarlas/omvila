using Microsoft.EntityFrameworkCore;
using Omvila.Modules.Scheduling.Domain;
using Omvila.Modules.Scheduling.Domain.Waitlist;

namespace Omvila.Modules.Scheduling.Infrastructure;

internal sealed class SchedulingDbContext(DbContextOptions<SchedulingDbContext> options) : DbContext(options)
{
    public const string Schema = "scheduling";

    public DbSet<Appointment> Appointments => Set<Appointment>();

    public DbSet<AppointmentItem> AppointmentItems => Set<AppointmentItem>();

    public DbSet<AppointmentItemSegment> AppointmentItemSegments => Set<AppointmentItemSegment>();

    public DbSet<AppointmentSeries> AppointmentSeries => Set<AppointmentSeries>();

    public DbSet<AppointmentAccessCode> AppointmentAccessCodes => Set<AppointmentAccessCode>();

    public DbSet<WalkInTicket> WalkInTickets => Set<WalkInTicket>();

    public DbSet<BranchQueueCounter> BranchQueueCounters => Set<BranchQueueCounter>();

    public DbSet<WaitlistEntry> WaitlistEntries => Set<WaitlistEntry>();

    public DbSet<WaitlistOffer> WaitlistOffers => Set<WaitlistOffer>();

    public DbSet<BranchDailySummary> BranchDailySummaries => Set<BranchDailySummary>();

    public DbSet<AppointmentStaffNotification> AppointmentStaffNotifications => Set<AppointmentStaffNotification>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.HasDefaultSchema(Schema);
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(SchedulingDbContext).Assembly);
    }
}
