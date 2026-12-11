using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;
using Omvila.Infrastructure.Persistence;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class GiftVouchers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations");

            migrationBuilder.CreateTable(
                name: "gift_vouchers",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    code = table.Column<string>(type: "character(8)", fixedLength: true, maxLength: 8, nullable: false),
                    amount_minor = table.Column<long>(type: "bigint", nullable: false),
                    currency_code = table.Column<string>(type: "character(3)", fixedLength: true, maxLength: 3, nullable: false),
                    sold_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    expires_on = table.Column<LocalDate>(type: "date", nullable: false),
                    purchaser_brand_customer_id = table.Column<Guid>(type: "uuid", nullable: true),
                    sold_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    cancelled_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    cancelled_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    cancel_reason = table.Column<string>(type: "character varying(300)", maxLength: 300, nullable: true),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_gift_vouchers", x => x.id);
                    table.CheckConstraint("ck_gift_vouchers_amount", "amount_minor > 0");
                    table.CheckConstraint("ck_gift_vouchers_cancel", "(status = 'Cancelled') = (cancelled_utc IS NOT NULL)");
                    table.CheckConstraint("ck_gift_vouchers_status", "status IN ('Active', 'Redeemed', 'Expired', 'Cancelled')");
                });

            migrationBuilder.CreateTable(
                name: "gift_voucher_redemptions",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    gift_voucher_id = table.Column<Guid>(type: "uuid", nullable: false),
                    appointment_id = table.Column<Guid>(type: "uuid", nullable: false),
                    payment_id = table.Column<Guid>(type: "uuid", nullable: false),
                    branch_id = table.Column<Guid>(type: "uuid", nullable: false),
                    amount_minor = table.Column<long>(type: "bigint", nullable: false),
                    redeemed_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    by_user_id = table.Column<Guid>(type: "uuid", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_gift_voucher_redemptions", x => x.id);
                    table.CheckConstraint("ck_gift_voucher_redemptions_amount", "amount_minor > 0");
                    table.ForeignKey(
                        name: "fk_gift_voucher_redemptions_gift_vouchers_gift_voucher_id",
                        column: x => x.gift_voucher_id,
                        principalSchema: "sales",
                        principalTable: "gift_vouchers",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments",
                sql: "method IN ('Cash', 'Card', 'Transfer', 'PackageRedemption', 'LoyaltyReward', 'GiftVoucher')");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations",
                sql: "target_type IN ('Appointment', 'CustomerPackage', 'GiftVoucher')");

            migrationBuilder.CreateIndex(
                name: "ix_gift_voucher_redemptions_brand_id_appointment_id",
                schema: "sales",
                table: "gift_voucher_redemptions",
                columns: new[] { "brand_id", "appointment_id" });

            migrationBuilder.CreateIndex(
                name: "ix_gift_voucher_redemptions_brand_id_gift_voucher_id",
                schema: "sales",
                table: "gift_voucher_redemptions",
                columns: new[] { "brand_id", "gift_voucher_id" });

            migrationBuilder.CreateIndex(
                name: "ix_gift_voucher_redemptions_gift_voucher_id",
                schema: "sales",
                table: "gift_voucher_redemptions",
                column: "gift_voucher_id");

            migrationBuilder.CreateIndex(
                name: "ix_gift_voucher_redemptions_payment_id",
                schema: "sales",
                table: "gift_voucher_redemptions",
                column: "payment_id",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "ix_gift_vouchers_brand_id_purchaser_brand_customer_id",
                schema: "sales",
                table: "gift_vouchers",
                columns: new[] { "brand_id", "purchaser_brand_customer_id" },
                filter: "purchaser_brand_customer_id IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "ix_gift_vouchers_brand_id_status_sold_utc",
                schema: "sales",
                table: "gift_vouchers",
                columns: new[] { "brand_id", "status", "sold_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_gift_vouchers_status_expires_on",
                schema: "sales",
                table: "gift_vouchers",
                columns: new[] { "status", "expires_on" });

            migrationBuilder.CreateIndex(
                name: "ux_gift_vouchers_brand_id_code",
                schema: "sales",
                table: "gift_vouchers",
                columns: new[] { "brand_id", "code" },
                unique: true);

            migrationBuilder.EnableTenantIsolation("sales", "gift_vouchers");
            migrationBuilder.EnableTenantIsolation("sales", "gift_voucher_redemptions");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "gift_voucher_redemptions",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "gift_vouchers",
                schema: "sales");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments",
                sql: "method IN ('Cash', 'Card', 'Transfer', 'PackageRedemption', 'LoyaltyReward')");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payment_allocations_target_type",
                schema: "sales",
                table: "payment_allocations",
                sql: "target_type IN ('Appointment', 'CustomerPackage')");
        }
    }
}
