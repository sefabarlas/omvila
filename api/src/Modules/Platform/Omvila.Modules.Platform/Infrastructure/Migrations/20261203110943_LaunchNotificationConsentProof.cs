using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class LaunchNotificationConsentProof : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "consent_ip",
                schema: "platform",
                table: "launch_notifications",
                type: "character varying(45)",
                maxLength: 45,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "consent_version",
                schema: "platform",
                table: "launch_notifications",
                type: "character varying(10)",
                maxLength: 10,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "consent_ip",
                schema: "platform",
                table: "launch_notifications");

            migrationBuilder.DropColumn(
                name: "consent_version",
                schema: "platform",
                table: "launch_notifications");
        }
    }
}
