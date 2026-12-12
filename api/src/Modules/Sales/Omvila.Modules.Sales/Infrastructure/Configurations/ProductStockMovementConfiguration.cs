using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductStockMovementConfiguration : IEntityTypeConfiguration<ProductStockMovement>
{
    public void Configure(EntityTypeBuilder<ProductStockMovement> builder)
    {
        builder.ToTable("product_stock_movements", table =>
        {
            table.HasCheckConstraint("ck_product_stock_movements_kind", EnumCheck.In<ProductStockMovementKind>("kind"));
            table.HasCheckConstraint("ck_product_stock_movements_delta", "delta <> 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Kind).HasConversion<string>().HasMaxLength(20);
        builder.Property(x => x.Note).HasMaxLength(ProductStockMovement.NoteMaxLength);
        builder.HasOne<Product>().WithMany().HasForeignKey(x => x.ProductId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<ProductSale>().WithMany().HasForeignKey(x => x.ProductSaleId).OnDelete(DeleteBehavior.Restrict);
        builder.HasOne<StockCount>().WithMany().HasForeignKey(x => x.StockCountId).OnDelete(DeleteBehavior.Restrict);

        // Şubedeki stok (Σ delta), ürün ayrıntısının son hareketleri, şubenin "bu ay satılan"ı.
        builder.HasIndex(x => new { x.BrandId, x.BranchId, x.ProductId, x.OccurredUtc });
        builder.HasIndex(x => new { x.BrandId, x.BranchId, x.Kind, x.OccurredUtc });
        builder.HasIndex(x => x.StockCountId).HasFilter("stock_count_id IS NOT NULL");
    }
}
