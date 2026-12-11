using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class GiftVoucherConfiguration : IEntityTypeConfiguration<GiftVoucher>
{
    /// <summary>Kod marka içinde benzersiz; çakışmada yeni kod üretilir (GiftVoucherSales).</summary>
    public const string CodeIndex = "ux_gift_vouchers_brand_id_code";

    public void Configure(EntityTypeBuilder<GiftVoucher> builder)
    {
        builder.ToTable("gift_vouchers", table =>
        {
            table.HasCheckConstraint("ck_gift_vouchers_status", EnumCheck.In<GiftVoucherStatus>("status"));
            table.HasCheckConstraint("ck_gift_vouchers_amount", "amount_minor > 0");
            table.HasCheckConstraint("ck_gift_vouchers_cancel", "(status = 'Cancelled') = (cancelled_utc IS NOT NULL)");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Code).HasMaxLength(GiftVoucherCode.Length).IsFixedLength();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
        builder.Property(x => x.CurrencyCode).HasMaxLength(3).IsFixedLength();
        builder.Property(x => x.CancelReason).HasMaxLength(GiftVoucher.CancelReasonMaxLength);
        builder.Property(x => x.Version).IsRowVersion();
        builder.Ignore(x => x.Currency);
        builder.HasMany(x => x.Redemptions).WithOne().HasForeignKey(r => r.GiftVoucherId).OnDelete(DeleteBehavior.Restrict);
        builder.Navigation(x => x.Redemptions).UsePropertyAccessMode(PropertyAccessMode.Field);

        builder.HasIndex(x => new { x.BrandId, x.Code }).IsUnique().HasDatabaseName(CodeIndex);
        // Liste (en yeni satış önde, durum süzgeci), süre dolumu işi, satın alanın kartı (birleştirme ve KVKK).
        builder.HasIndex(x => new { x.BrandId, x.Status, x.SoldUtc });
        builder.HasIndex(x => new { x.Status, x.ExpiresOn });
        builder.HasIndex(x => new { x.BrandId, x.PurchaserBrandCustomerId }).HasFilter("purchaser_brand_customer_id IS NOT NULL");
    }
}
