using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class SubscriptionEmailNotices : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Instant>(
                name: "archive_soon_notified_utc",
                schema: "platform",
                table: "subscriptions",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<Instant>(
                name: "read_only_soon_notified_utc",
                schema: "platform",
                table: "subscriptions",
                type: "timestamp with time zone",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "archive_soon_notified_utc",
                schema: "platform",
                table: "subscriptions");

            migrationBuilder.DropColumn(
                name: "read_only_soon_notified_utc",
                schema: "platform",
                table: "subscriptions");
        }
    }
}
