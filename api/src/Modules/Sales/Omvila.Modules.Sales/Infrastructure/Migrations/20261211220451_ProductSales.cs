using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;
using Omvila.Infrastructure.Persistence;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class ProductSales : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations");

            migrationBuilder.DropCheckConstraint(
                name: "ck_commission_entries_target",
                schema: "sales",
                table: "commission_entries");

            migrationBuilder.AddColumn<Guid>(
                name: "product_sale_line_id",
                schema: "sales",
                table: "commission_entries",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "product_sales",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_customer_id = table.Column<Guid>(type: "uuid", nullable: true),
                    appointment_id = table.Column<Guid>(type: "uuid", nullable: true),
                    seller_staff_id = table.Column<Guid>(type: "uuid", nullable: true),
                    sold_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    sold_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    total_minor = table.Column<long>(type: "bigint", nullable: false),
                    currency_code = table.Column<string>(type: "character(3)", fixedLength: true, maxLength: 3, nullable: false),
                    status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_sales", x => x.id);
                    table.CheckConstraint("ck_product_sales_status", "status IN ('Recorded', 'PartiallyReturned', 'Returned')");
                    table.CheckConstraint("ck_product_sales_total", "total_minor > 0");
                });

            migrationBuilder.CreateTable(
                name: "product_returns",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_sale_id = table.Column<Guid>(type: "uuid", nullable: false),
                    amount_minor = table.Column<long>(type: "bigint", nullable: false),
                    restock = table.Column<bool>(type: "boolean", nullable: false),
                    reason = table.Column<string>(type: "character varying(300)", maxLength: 300, nullable: false),
                    by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    returned_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_returns", x => x.id);
                    table.CheckConstraint("ck_product_returns_amount", "amount_minor > 0");
                    table.ForeignKey(
                        name: "fk_product_returns_product_sales_product_sale_id",
                        column: x => x.product_sale_id,
                        principalSchema: "sales",
                        principalTable: "product_sales",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "product_sale_lines",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_sale_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_id = table.Column<Guid>(type: "uuid", nullable: false),
                    name_snapshot = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                    unit_price_minor = table.Column<long>(type: "bigint", nullable: false),
                    quantity = table.Column<int>(type: "integer", nullable: false),
                    returned_quantity = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_sale_lines", x => x.id);
                    table.CheckConstraint("ck_product_sale_lines_price", "unit_price_minor > 0");
                    table.CheckConstraint("ck_product_sale_lines_quantity", "quantity > 0 AND returned_quantity >= 0 AND returned_quantity <= quantity");
                    table.ForeignKey(
                        name: "fk_product_sale_lines_product_sales_product_sale_id",
                        column: x => x.product_sale_id,
                        principalSchema: "sales",
                        principalTable: "product_sales",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_product_sale_lines_products_product_id",
                        column: x => x.product_id,
                        principalSchema: "sales",
                        principalTable: "products",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "product_return_refunds",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_return_id = table.Column<Guid>(type: "uuid", nullable: false),
                    payment_id = table.Column<Guid>(type: "uuid", nullable: false),
                    method = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    amount_minor = table.Column<long>(type: "bigint", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_return_refunds", x => x.id);
                    table.CheckConstraint("ck_product_return_refunds_amount", "amount_minor > 0");
                    table.CheckConstraint("ck_product_return_refunds_method", "method IN ('Cash', 'Card', 'Transfer', 'PackageRedemption', 'LoyaltyReward', 'GiftVoucher')");
                    table.ForeignKey(
                        name: "fk_product_return_refunds_payments_payment_id",
                        column: x => x.payment_id,
                        principalSchema: "sales",
                        principalTable: "payments",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_product_return_refunds_product_returns_product_return_id",
                        column: x => x.product_return_id,
                        principalSchema: "sales",
                        principalTable: "product_returns",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "product_return_lines",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_return_id = table.Column<Guid>(type: "uuid", nullable: false),
                    product_sale_line_id = table.Column<Guid>(type: "uuid", nullable: false),
                    quantity = table.Column<int>(type: "integer", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_product_return_lines", x => x.id);
                    table.CheckConstraint("ck_product_return_lines_quantity", "quantity > 0");
                    table.ForeignKey(
                        name: "fk_product_return_lines_product_returns_product_return_id",
                        column: x => x.product_return_id,
                        principalSchema: "sales",
                        principalTable: "product_returns",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "fk_product_return_lines_product_sale_lines_product_sale_line_id",
                        column: x => x.product_sale_line_id,
                        principalSchema: "sales",
                        principalTable: "product_sale_lines",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "ix_product_stock_movements_product_sale_id",
                schema: "sales",
                table: "product_stock_movements",
                column: "product_sale_id");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations",
                sql: "target_type IN ('Appointment', 'CustomerPackage', 'GiftVoucher', 'ProductSale')");

            migrationBuilder.CreateIndex(
                name: "ix_commission_entries_brand_id_product_sale_line_id",
                schema: "sales",
                table: "commission_entries",
                columns: new[] { "brand_id", "product_sale_line_id" },
                unique: true,
                filter: "type = 'Sale' AND product_sale_line_id IS NOT NULL AND reverses_entry_id IS NULL");

            migrationBuilder.AddCheckConstraint(
                name: "ck_commission_entries_target",
                schema: "sales",
                table: "commission_entries",
                sql: "(type = 'Service' AND appointment_item_id IS NOT NULL) OR (type = 'Sale' AND (customer_package_id IS NOT NULL) <> (product_sale_line_id IS NOT NULL))");

            migrationBuilder.CreateIndex(
                name: "ix_product_return_lines_product_return_id",
                schema: "sales",
                table: "product_return_lines",
                column: "product_return_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_return_lines_product_sale_line_id",
                schema: "sales",
                table: "product_return_lines",
                column: "product_sale_line_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_return_refunds_payment_id",
                schema: "sales",
                table: "product_return_refunds",
                column: "payment_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_return_refunds_product_return_id",
                schema: "sales",
                table: "product_return_refunds",
                column: "product_return_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_returns_brand_id_branch_id_returned_utc",
                schema: "sales",
                table: "product_returns",
                columns: new[] { "brand_id", "branch_id", "returned_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_product_returns_product_sale_id",
                schema: "sales",
                table: "product_returns",
                column: "product_sale_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_sale_lines_brand_id_product_id",
                schema: "sales",
                table: "product_sale_lines",
                columns: new[] { "brand_id", "product_id" });

            migrationBuilder.CreateIndex(
                name: "ix_product_sale_lines_product_id",
                schema: "sales",
                table: "product_sale_lines",
                column: "product_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_sale_lines_product_sale_id",
                schema: "sales",
                table: "product_sale_lines",
                column: "product_sale_id");

            migrationBuilder.CreateIndex(
                name: "ix_product_sales_brand_id_appointment_id",
                schema: "sales",
                table: "product_sales",
                columns: new[] { "brand_id", "appointment_id" },
                filter: "appointment_id IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "ix_product_sales_brand_id_branch_id_sold_utc",
                schema: "sales",
                table: "product_sales",
                columns: new[] { "brand_id", "branch_id", "sold_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_product_sales_brand_id_brand_customer_id",
                schema: "sales",
                table: "product_sales",
                columns: new[] { "brand_id", "brand_customer_id" },
                filter: "brand_customer_id IS NOT NULL");

            migrationBuilder.AddForeignKey(
                name: "fk_product_stock_movements_product_sales_product_sale_id",
                schema: "sales",
                table: "product_stock_movements",
                column: "product_sale_id",
                principalSchema: "sales",
                principalTable: "product_sales",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);

            migrationBuilder.EnableTenantIsolation("sales", "product_sales");
            migrationBuilder.EnableTenantIsolation("sales", "product_sale_lines");
            migrationBuilder.EnableTenantIsolation("sales", "product_returns");
            migrationBuilder.EnableTenantIsolation("sales", "product_return_lines");
            migrationBuilder.EnableTenantIsolation("sales", "product_return_refunds");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_product_stock_movements_product_sales_product_sale_id",
                schema: "sales",
                table: "product_stock_movements");

            migrationBuilder.DropTable(
                name: "product_return_lines",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "product_return_refunds",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "product_sale_lines",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "product_returns",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "product_sales",
                schema: "sales");

            migrationBuilder.DropIndex(
                name: "ix_product_stock_movements_product_sale_id",
                schema: "sales",
                table: "product_stock_movements");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations");

            migrationBuilder.DropIndex(
                name: "ix_commission_entries_brand_id_product_sale_line_id",
                schema: "sales",
                table: "commission_entries");

            migrationBuilder.DropCheckConstraint(
                name: "ck_commission_entries_target",
                schema: "sales",
                table: "commission_entries");

            migrationBuilder.DropColumn(
                name: "product_sale_line_id",
                schema: "sales",
                table: "commission_entries");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations",
                sql: "target_type IN ('Appointment', 'CustomerPackage', 'GiftVoucher')");

            migrationBuilder.AddCheckConstraint(
                name: "ck_commission_entries_target",
                schema: "sales",
                table: "commission_entries",
                sql: "(type = 'Service' AND appointment_item_id IS NOT NULL) OR (type = 'Sale' AND customer_package_id IS NOT NULL)");
        }
    }
}
