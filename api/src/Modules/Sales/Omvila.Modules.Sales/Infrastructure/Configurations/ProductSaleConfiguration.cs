using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Sales.Domain;

namespace Omvila.Modules.Sales.Infrastructure.Configurations;

internal sealed class ProductSaleConfiguration : IEntityTypeConfiguration<ProductSale>
{
    public void Configure(EntityTypeBuilder<ProductSale> builder)
    {
        builder.ToTable("product_sales", table =>
        {
            table.HasCheckConstraint("ck_product_sales_status", EnumCheck.In<ProductSaleStatus>("status"));
            table.HasCheckConstraint("ck_product_sales_total", "total_minor > 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Status).HasConversion<string>().HasMaxLength(20);
        builder.Property(x => x.CurrencyCode).HasMaxLength(3).IsFixedLength();
        builder.Property(x => x.Version).IsRowVersion();
        builder.Ignore(x => x.Currency);
        builder.Ignore(x => x.Total);
        builder.Ignore(x => x.ReturnedMinor);
        builder.HasMany(x => x.Lines).WithOne().HasForeignKey(l => l.ProductSaleId).OnDelete(DeleteBehavior.Restrict);
        builder.Navigation(x => x.Lines).UsePropertyAccessMode(PropertyAccessMode.Field);
        builder.HasMany(x => x.Returns).WithOne().HasForeignKey(r => r.ProductSaleId).OnDelete(DeleteBehavior.Restrict);
        builder.Navigation(x => x.Returns).UsePropertyAccessMode(PropertyAccessMode.Field);

        // Şubenin satışları, randevuya bağlı satış, müşterinin kartı (birleştirme ve KVKK).
        builder.HasIndex(x => new { x.BrandId, x.BranchId, x.SoldUtc });
        builder.HasIndex(x => new { x.BrandId, x.AppointmentId }).HasFilter("appointment_id IS NOT NULL");
        builder.HasIndex(x => new { x.BrandId, x.BrandCustomerId }).HasFilter("brand_customer_id IS NOT NULL");
    }
}
