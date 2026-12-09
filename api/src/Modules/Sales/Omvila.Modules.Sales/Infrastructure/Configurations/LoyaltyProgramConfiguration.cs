using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;
using Omvila.SharedKernel;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class LoyaltyProgramConfiguration : IEntityTypeConfiguration<LoyaltyProgram>
{
    public void Configure(EntityTypeBuilder<LoyaltyProgram> builder)
    {
        builder.ToTable("loyalty_programs", table =>
        {
            table.HasCheckConstraint("ck_loyalty_programs_eligible_scope", EnumCheck.In<LoyaltyEligibleScope>("eligible_scope"));
            table.HasCheckConstraint(
                "ck_loyalty_programs_stamp_target",
                $"stamp_target BETWEEN {PlatformDefaults.LoyaltyStampTargetMin} AND {PlatformDefaults.LoyaltyStampTargetMax}");
            table.HasCheckConstraint("ck_loyalty_programs_reward_service", "NOT is_enabled OR reward_service_id IS NOT NULL");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.EligibleScope).HasConversion<string>().HasMaxLength(20);
        builder.Property<List<Guid>>("_eligibleServiceIds").HasColumnName("eligible_service_ids");
        builder.Ignore(x => x.EligibleServiceIds);
        builder.Property(x => x.Version).IsRowVersion();
        // Marka başına bir kural.
        builder.HasIndex(x => x.BrandId).IsUnique();
    }
}
