using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Notifications.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class NotificationEmailChannel : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_notification_outbox_recipient_type",
                schema: "notifications",
                table: "notification_outbox");

            migrationBuilder.AddCheckConstraint(
                name: "ck_notification_outbox_recipient_type",
                schema: "notifications",
                table: "notification_outbox",
                sql: "recipient_type IN ('Customer', 'User', 'Phone', 'Email')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_notification_outbox_recipient_type",
                schema: "notifications",
                table: "notification_outbox");

            migrationBuilder.AddCheckConstraint(
                name: "ck_notification_outbox_recipient_type",
                schema: "notifications",
                table: "notification_outbox",
                sql: "recipient_type IN ('Customer', 'User', 'Phone')");
        }
    }
}
