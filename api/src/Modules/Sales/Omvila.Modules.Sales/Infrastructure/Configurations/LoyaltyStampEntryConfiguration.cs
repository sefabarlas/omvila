using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class LoyaltyStampEntryConfiguration : IEntityTypeConfiguration<LoyaltyStampEntry>
{
    /// <summary>Bir randevu en çok bir damga verir (dilim-08 kabul kriteri 2).</summary>
    public const string EarnedAppointmentIndex = "ux_loyalty_stamp_entries_brand_id_appointment_id";

    public void Configure(EntityTypeBuilder<LoyaltyStampEntry> builder)
    {
        builder.ToTable("loyalty_stamp_entries", table =>
        {
            table.HasCheckConstraint("ck_loyalty_stamp_entries_kind", EnumCheck.In<LoyaltyStampKind>("kind"));
            table.HasCheckConstraint("ck_loyalty_stamp_entries_delta", "delta <> 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Kind).HasConversion<string>().HasMaxLength(20);
        builder.Property(x => x.Reason).HasMaxLength(LoyaltyStampEntry.ReasonMaxLength);

        // Sayaç: kart başına Σ delta.
        builder.HasIndex(x => new { x.BrandId, x.BrandCustomerId });
        builder.HasIndex(x => new { x.BrandId, x.AppointmentId }).IsUnique().HasFilter("kind = 'Earned'").HasDatabaseName(EarnedAppointmentIndex);
    }
}
