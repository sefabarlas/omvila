using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Infrastructure.Configurations;

internal sealed class BrandClosureRequestConfiguration : IEntityTypeConfiguration<BrandClosureRequest>
{
    /// <summary>Markada tek bekleyen kapatma talebi.</summary>
    public const string PendingIndex = "ix_brand_closure_requests_pending";

    public void Configure(EntityTypeBuilder<BrandClosureRequest> builder)
    {
        builder.ToTable("brand_closure_requests", table =>
        {
            table.HasCheckConstraint("ck_brand_closure_requests_status", "status IN ('Pending', 'Completed', 'Rejected')");
            table.HasCheckConstraint(
                "ck_brand_closure_requests_resolved", "(status = 'Pending') = (resolved_utc IS NULL AND resolved_by_user_id IS NULL)");
            table.HasCheckConstraint("ck_brand_closure_requests_message", "(status = 'Rejected') = (message IS NOT NULL)");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.NotifyEmail).HasMaxLength(BrandClosureRequest.EmailMaxLength);
        builder.Property(x => x.Message).HasMaxLength(BrandClosureRequest.MessageMaxLength);
        builder.Property(x => x.Version).IsRowVersion();
        builder.HasIndex(x => new { x.BrandId, x.RequestedUtc });
        builder.HasIndex(x => new { x.Status, x.RequestedUtc });
        builder.HasIndex(x => x.BrandId).IsUnique().HasFilter("status = 'Pending'").HasDatabaseName(PendingIndex);
    }
}
