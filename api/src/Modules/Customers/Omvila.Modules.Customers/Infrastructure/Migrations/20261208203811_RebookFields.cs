using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Customers.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class RebookFields : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "rebook_called_by_user_id",
                schema: "customers",
                table: "brand_customers",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Instant>(
                name: "rebook_called_utc",
                schema: "customers",
                table: "brand_customers",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "usual_visit_interval_days",
                schema: "customers",
                table: "brand_customers",
                type: "integer",
                nullable: true);

            migrationBuilder.AddCheckConstraint(
                name: "ck_brand_customers_usual_visit_interval",
                schema: "customers",
                table: "brand_customers",
                sql: "usual_visit_interval_days IS NULL OR usual_visit_interval_days >= 1");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_brand_customers_usual_visit_interval",
                schema: "customers",
                table: "brand_customers");

            migrationBuilder.DropColumn(
                name: "rebook_called_by_user_id",
                schema: "customers",
                table: "brand_customers");

            migrationBuilder.DropColumn(
                name: "rebook_called_utc",
                schema: "customers",
                table: "brand_customers");

            migrationBuilder.DropColumn(
                name: "usual_visit_interval_days",
                schema: "customers",
                table: "brand_customers");
        }
    }
}
