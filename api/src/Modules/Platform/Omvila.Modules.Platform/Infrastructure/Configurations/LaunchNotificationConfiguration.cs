using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Infrastructure.Configurations;

internal sealed class LaunchNotificationConfiguration : IEntityTypeConfiguration<LaunchNotification>
{
    public const string EmailIndex = "ix_launch_notifications_email";

    public void Configure(EntityTypeBuilder<LaunchNotification> builder)
    {
        builder.ToTable("launch_notifications", table => table.HasCheckConstraint("ck_launch_notifications_email_lower", "email = lower(email)"));
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Email).HasMaxLength(LaunchNotification.EmailMaxLength);
        builder.Property(x => x.ConsentVersion).HasMaxLength(LaunchNotification.ConsentVersionLength);
        builder.Property(x => x.ConsentIp).HasMaxLength(LaunchNotification.ConsentIpMaxLength);
        builder.HasIndex(x => x.Email).IsUnique().HasDatabaseName(EmailIndex);
    }
}
