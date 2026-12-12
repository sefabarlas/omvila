using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;
using Omvila.Infrastructure.Persistence;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class ProductsAndStock : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "products",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    name = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                    manufacturer = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: true),
                    barcode = table.Column<string>(type: "character varying(40)", maxLength: 40, nullable: true),
                    price_minor = table.Column<long>(type: "bigint", nullable: false),
                    currency_code = table.Column<string>(type: "character(3)", fixedLength: true, maxLength: 3, nullable: false),
                    sale_commission_percent_override = table.Column<decimal>(type: "numeric(5,2)", precision: 5, scale: 2, nullable: true),
                    low_stock_threshold = table.Column<int>(type: "integer", nullable: false),
                    is_active = table.Column<bool>(type: "boolean", nullable: false),
                    created_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_products", x => x.id);
                    table.CheckConstraint("ck_products_commission", "sale_commission_percent_override IS NULL OR sale_commission_percent_override BETWEEN 0 AND 100");
                    table.CheckConstraint("ck_products_price", "price_minor > 0");
                    table.CheckConstraint("ck_products_threshold", "low_stock_threshold >= 0");
                });

            migrationBuilder.CreateTable(
                name: "stock_counts",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    counted_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    note = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_stock_counts", x => x.id);
                });

            migrationBuilder.CreateTable(
                name: "product_stock_movements",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    kind = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    delta = table.Column<int>(type: "integer", nullable: false),
                    product_sale_id = table.Column<Guid>(type: "uuid", nullable: true),
                    product_sale_line_id = table.Column<Guid>(type: "uuid", nullable: true),
                    stock_count_id = table.Column<Guid>(type: "uuid", nullable: true),
                    note = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    occurred_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_stock_movements", x => x.id);
                    table.CheckConstraint("ck_product_stock_movements_delta", "delta <> 0");
                    table.CheckConstraint("ck_product_stock_movements_kind", "kind IN ('Received', 'Sold', 'Returned', 'Consumed', 'Damaged', 'Counted')");
                    table.ForeignKey(
                        name: "fk_product_stock_movements_products_product_id",
                        column: x => x.product_id,
                        principalSchema: "sales",
                        principalTable: "products",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_product_stock_movements_stock_counts_stock_count_id",
                        column: x => x.stock_count_id,
                        principalSchema: "sales",
                        principalTable: "stock_counts",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "stock_count_lines",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    stock_count_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_id = table.Column<Guid>(type: "uuid", nullable: false),
                    expected_quantity = table.Column<int>(type: "integer", nullable: false),
                    counted_quantity = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_stock_count_lines", x => x.id);
                    table.CheckConstraint("ck_stock_count_lines_counted", "counted_quantity >= 0");
                    table.ForeignKey(
                        name: "fk_stock_count_lines_products_product_id",
                        column: x => x.product_id,
                        principalSchema: "sales",
                        principalTable: "products",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_stock_count_lines_stock_counts_stock_count_id",
                        column: x => x.stock_count_id,
                        principalSchema: "sales",
                        principalTable: "stock_counts",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "ix_product_stock_movements_brand_id_branch_id_kind_occurred_utc",
                schema: "sales",
                table: "product_stock_movements",
                columns: new[] { "brand_id", "branch_id", "kind", "occurred_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_product_stock_movements_brand_id_branch_id_product_id_occur",
                schema: "sales",
                table: "product_stock_movements",
                columns: new[] { "brand_id", "branch_id", "product_id", "occurred_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_product_stock_movements_product_id",
                schema: "sales",
                table: "product_stock_movements",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_stock_movements_stock_count_id",
                schema: "sales",
                table: "product_stock_movements",
                column: "stock_count_id",
                filter: "stock_count_id IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "ix_products_brand_id_barcode",
                schema: "sales",
                table: "products",
                columns: new[] { "brand_id", "barcode" },
                unique: true,
                filter: "barcode IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "ix_products_brand_id_is_active_name",
                schema: "sales",
                table: "products",
                columns: new[] { "brand_id", "is_active", "name" });

            migrationBuilder.CreateIndex(
                name: "ix_stock_count_lines_product_id",
                schema: "sales",
                table: "stock_count_lines",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "ix_stock_count_lines_stock_count_id_product_id",
                schema: "sales",
                table: "stock_count_lines",
                columns: new[] { "stock_count_id", "product_id" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "ix_stock_counts_brand_id_branch_id_counted_utc",
                schema: "sales",
                table: "stock_counts",
                columns: new[] { "brand_id", "branch_id", "counted_utc" });

            migrationBuilder.EnableTenantIsolation("sales", "products");
            migrationBuilder.EnableTenantIsolation("sales", "stock_counts");
            migrationBuilder.EnableTenantIsolation("sales", "stock_count_lines");
            migrationBuilder.EnableTenantIsolation("sales", "product_stock_movements");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "product_stock_movements",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "stock_count_lines",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "products",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "stock_counts",
                schema: "sales");
        }
    }
}
