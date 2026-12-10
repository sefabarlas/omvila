using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class GiftVoucherRedemptionConfiguration : IEntityTypeConfiguration<GiftVoucherRedemption>
{
    public void Configure(EntityTypeBuilder<GiftVoucherRedemption> builder)
    {
        builder.ToTable("gift_voucher_redemptions", table => table.HasCheckConstraint("ck_gift_voucher_redemptions_amount", "amount_minor > 0"));
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        // Çekin kullanımları; randevunun çek kullanımları; tahsilat kaydı başına bir kullanım.
        builder.HasIndex(x => new { x.BrandId, x.GiftVoucherId });
        builder.HasIndex(x => new { x.BrandId, x.AppointmentId });
        builder.HasIndex(x => x.PaymentId).IsUnique();
    }
}
