using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Infrastructure.Configurations;

internal sealed class BrandSuspensionConfiguration : IEntityTypeConfiguration<BrandSuspension>
{
    public void Configure(EntityTypeBuilder<BrandSuspension> builder)
    {
        builder.ToTable("brand_suspensions");
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        // Markada tek süren askı.
        builder.HasIndex(x => x.BrandId).IsUnique().HasFilter("ended_utc IS NULL").HasDatabaseName("ix_brand_suspensions_open");
        builder.HasIndex(x => new { x.BrandId, x.SuspendedUtc });
        builder.HasOne<Brand>().WithMany().HasForeignKey(x => x.BrandId).OnDelete(DeleteBehavior.Restrict);
    }
}
