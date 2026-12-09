using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class LoyaltyRewardPayments : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_amounts",
                schema: "sales",
                table: "payments");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_amounts",
                schema: "sales",
                table: "payments",
                sql: "(amount_minor > 0 OR (method IN ('PackageRedemption', 'LoyaltyReward') AND amount_minor = 0)) AND refunded_amount_minor >= 0 AND refunded_amount_minor <= amount_minor");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments",
                sql: "method IN ('Cash', 'Card', 'Transfer', 'PackageRedemption', 'LoyaltyReward')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_amounts",
                schema: "sales",
                table: "payments");

            migrationBuilder.DropCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_amounts",
                schema: "sales",
                table: "payments",
                sql: "(amount_minor > 0 OR (method = 'PackageRedemption' AND amount_minor = 0)) AND refunded_amount_minor >= 0 AND refunded_amount_minor <= amount_minor");

            migrationBuilder.AddCheckConstraint(
                name: "ck_payments_method",
                schema: "sales",
                table: "payments",
                sql: "method IN ('Cash', 'Card', 'Transfer', 'PackageRedemption')");
        }
    }
}
