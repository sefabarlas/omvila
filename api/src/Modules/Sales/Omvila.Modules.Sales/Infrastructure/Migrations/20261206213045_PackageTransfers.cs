using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class PackageTransfers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "is_transferable",
                schema: "sales",
                table: "packages",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<bool>(
                name: "restored_by_salon",
                schema: "sales",
                table: "package_session_usages",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<Guid>(
                name: "restored_by_user_id",
                schema: "sales",
                table: "package_session_usages",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<bool>(
                name: "is_transferable",
                schema: "sales",
                table: "customer_packages",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<Guid>(
                name: "transferred_by_user_id",
                schema: "sales",
                table: "customer_packages",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "transferred_from_customer_package_id",
                schema: "sales",
                table: "customer_packages",
                type: "uuid",
                nullable: true);

            migrationBuilder.AddColumn<int>(
                name: "transferred_session_count",
                schema: "sales",
                table: "customer_packages",
                type: "integer",
                nullable: true);

            migrationBuilder.AddColumn<Instant>(
                name: "transferred_utc",
                schema: "sales",
                table: "customer_packages",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "ix_customer_packages_brand_id_transferred_from_customer_packag",
                schema: "sales",
                table: "customer_packages",
                columns: new[] { "brand_id", "transferred_from_customer_package_id" },
                filter: "transferred_from_customer_package_id IS NOT NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_customer_packages_brand_id_transferred_from_customer_packag",
                schema: "sales",
                table: "customer_packages");

            migrationBuilder.DropColumn(
                name: "is_transferable",
                schema: "sales",
                table: "packages");

            migrationBuilder.DropColumn(
                name: "restored_by_salon",
                schema: "sales",
                table: "package_session_usages");

            migrationBuilder.DropColumn(
                name: "restored_by_user_id",
                schema: "sales",
                table: "package_session_usages");

            migrationBuilder.DropColumn(
                name: "is_transferable",
                schema: "sales",
                table: "customer_packages");

            migrationBuilder.DropColumn(
                name: "transferred_by_user_id",
                schema: "sales",
                table: "customer_packages");

            migrationBuilder.DropColumn(
                name: "transferred_from_customer_package_id",
                schema: "sales",
                table: "customer_packages");

            migrationBuilder.DropColumn(
                name: "transferred_session_count",
                schema: "sales",
                table: "customer_packages");

            migrationBuilder.DropColumn(
                name: "transferred_utc",
                schema: "sales",
                table: "customer_packages");
        }
    }
}
