using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Identity.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class OtpGlobalBudget : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "otp_budget_alerts",
                schema: "identity",
                columns: table => new
                {
                    window_kind = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: false),
                    level = table.Column<string>(type: "character varying(8)", maxLength: 8, nullable: false),
                    last_alert_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_otp_budget_alerts", x => new { x.window_kind, x.level });
                    table.CheckConstraint("ck_otp_budget_alerts_level", "level IN ('Alert', 'Limit')");
                    table.CheckConstraint("ck_otp_budget_alerts_window_kind", "window_kind IN ('Hour', 'Day')");
                });

            migrationBuilder.CreateIndex(
                name: "ix_otp_challenges_created_utc_delivered",
                schema: "identity",
                table: "otp_challenges",
                column: "created_utc",
                filter: "delivered");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "otp_budget_alerts",
                schema: "identity");

            migrationBuilder.DropIndex(
                name: "ix_otp_challenges_created_utc_delivered",
                schema: "identity",
                table: "otp_challenges");
        }
    }
}
