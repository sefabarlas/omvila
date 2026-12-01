using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Scheduling.Domain;

namespace Omvila.Modules.Scheduling.Infrastructure.Configurations;

internal sealed class AppointmentStaffNotificationConfiguration : IEntityTypeConfiguration<AppointmentStaffNotification>
{
    public void Configure(EntityTypeBuilder<AppointmentStaffNotification> builder)
    {
        builder.ToTable("appointment_staff_notifications");
        builder.HasKey(x => x.AppointmentId);
        builder.Property(x => x.AppointmentId).ValueGeneratedNever();
        builder.HasIndex(x => x.BrandId);
        builder.HasOne<Appointment>().WithMany().HasForeignKey(x => x.AppointmentId).OnDelete(DeleteBehavior.Cascade);
    }
}
