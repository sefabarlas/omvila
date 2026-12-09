using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class LoyaltyRewardConfiguration : IEntityTypeConfiguration<LoyaltyReward>
{
    public void Configure(EntityTypeBuilder<LoyaltyReward> builder)
    {
        builder.ToTable("loyalty_rewards", table =>
            table.HasCheckConstraint("ck_loyalty_rewards_status", EnumCheck.In<LoyaltyRewardStatus>("status")));
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);

        builder.HasIndex(x => new { x.BrandId, x.BrandCustomerId, x.Status });
        // ExpireLoyaltyRewards turu.
        builder.HasIndex(x => new { x.Status, x.ExpiresOn });
        // Bir kalem en çok bir hakla hediye olur.
        builder.HasIndex(x => new { x.BrandId, x.RedeemedAppointmentItemId }).IsUnique().HasFilter("redeemed_appointment_item_id IS NOT NULL");
    }
}
