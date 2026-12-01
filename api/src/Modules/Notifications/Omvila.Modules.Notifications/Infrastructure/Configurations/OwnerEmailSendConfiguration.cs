using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Notifications.Domain;

namespace Omvila.Modules.Notifications.Infrastructure.Configurations;

internal sealed class OwnerEmailSendConfiguration : IEntityTypeConfiguration<OwnerEmailSend>
{
    public void Configure(EntityTypeBuilder<OwnerEmailSend> builder)
    {
        builder.ToTable("owner_email_sends");
        builder.HasKey(x => new { x.BrandId, x.EventCode, x.SentOn });
        builder.Property(x => x.EventCode).HasMaxLength(60);
    }
}
