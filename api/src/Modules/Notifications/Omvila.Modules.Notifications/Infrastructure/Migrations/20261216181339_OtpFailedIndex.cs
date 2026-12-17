using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Notifications.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class OtpFailedIndex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "ix_notification_outbox_otp_failed",
                schema: "notifications",
                table: "notification_outbox",
                columns: new[] { "recipient_phone", "created_utc" },
                filter: "event_code = 'otp.code' AND status = 'Failed'");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_notification_outbox_otp_failed",
                schema: "notifications",
                table: "notification_outbox");
        }
    }
}
