using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductConfiguration : IEntityTypeConfiguration<Product>
{
    public void Configure(EntityTypeBuilder<Product> builder)
    {
        builder.ToTable("products", table =>
        {
            table.HasCheckConstraint("ck_products_price", "price_minor > 0");
            table.HasCheckConstraint("ck_products_threshold", "low_stock_threshold >= 0");
            table.HasCheckConstraint(
                "ck_products_commission", "sale_commission_percent_override IS NULL OR sale_commission_percent_override BETWEEN 0 AND 100");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Name).HasMaxLength(Product.NameMaxLength);
        builder.Property(x => x.Manufacturer).HasMaxLength(Product.ManufacturerMaxLength);
        builder.Property(x => x.Barcode).HasMaxLength(Product.BarcodeMaxLength);
        builder.Property(x => x.CurrencyCode).HasMaxLength(3).IsFixedLength();
        builder.Property(x => x.SaleCommissionPercentOverride).HasPrecision(5, 2);
        builder.Property(x => x.Version).IsRowVersion();
        builder.Ignore(x => x.Currency);
        builder.Ignore(x => x.Price);

        // Barkod marka içinde benzersiz (ad benzersizliği yalnız aktif ürünlerde, ProductCatalog denetler).
        builder.HasIndex(x => new { x.BrandId, x.Barcode }).IsUnique().HasFilter("barcode IS NOT NULL");
        builder.HasIndex(x => new { x.BrandId, x.IsActive, x.Name });
    }
}
