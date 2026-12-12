using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductReturnLineConfiguration : IEntityTypeConfiguration<ProductReturnLine>
{
    public void Configure(EntityTypeBuilder<ProductReturnLine> builder)
    {
        builder.ToTable("product_return_lines", table => table.HasCheckConstraint("ck_product_return_lines_quantity", "quantity > 0"));
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.HasOne<ProductSaleLine>().WithMany().HasForeignKey(x => x.ProductSaleLineId).OnDelete(DeleteBehavior.Restrict);
    }
}
