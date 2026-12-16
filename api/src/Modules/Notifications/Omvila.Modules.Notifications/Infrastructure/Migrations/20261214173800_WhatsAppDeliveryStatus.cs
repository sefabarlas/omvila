using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Notifications.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class WhatsAppDeliveryStatus : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateIndex(
                name: "ix_notification_outbox_whatsapp_open",
                schema: "notifications",
                table: "notification_outbox",
                column: "scheduled_utc",
                filter: "status = 'Sent' AND channel_used = 'WhatsApp' AND delivered_utc IS NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_notification_outbox_whatsapp_open",
                schema: "notifications",
                table: "notification_outbox");
        }
    }
}
