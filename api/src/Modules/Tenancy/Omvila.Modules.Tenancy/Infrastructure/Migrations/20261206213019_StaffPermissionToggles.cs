using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Tenancy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class StaffPermissionToggles : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "staff_can_cancel_own_appointments",
                schema: "tenancy",
                table: "brand_settings",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<bool>(
                name: "staff_can_mark_deposit",
                schema: "tenancy",
                table: "brand_settings",
                type: "boolean",
                nullable: false,
                defaultValue: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "staff_can_cancel_own_appointments",
                schema: "tenancy",
                table: "brand_settings");

            migrationBuilder.DropColumn(
                name: "staff_can_mark_deposit",
                schema: "tenancy",
                table: "brand_settings");
        }
    }
}
