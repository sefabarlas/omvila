using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Notifications.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class OutboxReferenceIndex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_notification_outbox_brand_id_reference_id",
                schema: "notifications",
                table: "notification_outbox");

            migrationBuilder.CreateIndex(
                name: "ix_notification_outbox_brand_id_reference_id",
                schema: "notifications",
                table: "notification_outbox",
                columns: new[] { "brand_id", "reference_id" },
                filter: "reference_id IS NOT NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "ix_notification_outbox_brand_id_reference_id",
                schema: "notifications",
                table: "notification_outbox");

            migrationBuilder.CreateIndex(
                name: "ix_notification_outbox_brand_id_reference_id",
                schema: "notifications",
                table: "notification_outbox",
                columns: new[] { "brand_id", "reference_id" },
                filter: "status = 'Pending' AND reference_id IS NOT NULL");
        }
    }
}
