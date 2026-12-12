using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductReturnRefundConfiguration : IEntityTypeConfiguration<ProductReturnRefund>
{
    public void Configure(EntityTypeBuilder<ProductReturnRefund> builder)
    {
        builder.ToTable("product_return_refunds", table =>
        {
            table.HasCheckConstraint("ck_product_return_refunds_method", EnumCheck.In<PaymentMethod>("method"));
            table.HasCheckConstraint("ck_product_return_refunds_amount", "amount_minor > 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Method).HasConversion<string>().HasMaxLength(20);
        builder.HasOne<Payment>().WithMany().HasForeignKey(x => x.PaymentId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(x => x.PaymentId);
    }
}
