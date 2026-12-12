using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductSaleLineConfiguration : IEntityTypeConfiguration<ProductSaleLine>
{
    public void Configure(EntityTypeBuilder<ProductSaleLine> builder)
    {
        builder.ToTable("product_sale_lines", table =>
        {
            table.HasCheckConstraint("ck_product_sale_lines_quantity", "quantity > 0 AND returned_quantity >= 0 AND returned_quantity <= quantity");
            table.HasCheckConstraint("ck_product_sale_lines_price", "unit_price_minor > 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.NameSnapshot).HasMaxLength(Product.NameMaxLength);
        builder.Ignore(x => x.RemainingQuantity);
        builder.Ignore(x => x.LineTotalMinor);
        builder.HasOne<Product>().WithMany().HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Restrict);
        builder.HasIndex(x => new { x.BrandId, x.ProductId });
    }
}
