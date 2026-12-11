using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductReturnConfiguration : IEntityTypeConfiguration<ProductReturn>
{
    public void Configure(EntityTypeBuilder<ProductReturn> builder)
    {
        builder.ToTable("product_returns", table => table.HasCheckConstraint("ck_product_returns_amount", "amount_minor > 0"));
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Reason).HasMaxLength(ProductSale.ReturnReasonMaxLength);
        builder.HasMany(x => x.Lines).WithOne().HasForeignKey(l => l.ProductReturnId).OnDelete(DeleteBehavior.Restrict);
        builder.Navigation(x => x.Lines).UsePropertyAccessMode(PropertyAccessMode.Field);
        builder.HasMany(x => x.Refunds).WithOne().HasForeignKey(r => r.ProductReturnId).OnDelete(DeleteBehavior.Restrict);
        builder.Navigation(x => x.Refunds).UsePropertyAccessMode(PropertyAccessMode.Field);

        // Kasa günü (o gün yapılan iadeler) ve net tahsilat.
        builder.HasIndex(x => new { x.BrandId, x.BranchId, x.ReturnedUtc });
    }
}
