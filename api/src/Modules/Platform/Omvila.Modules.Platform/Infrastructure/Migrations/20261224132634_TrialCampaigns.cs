using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class TrialCampaigns : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "trial_campaign_id",
                schema: "platform",
                table: "subscriptions",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "trial_campaigns",
                schema: "platform",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    name = table.Column<string>(type: "character varying(60)", maxLength: 60, nullable: false),
                    starts_on = table.Column<LocalDate>(type: "date", nullable: false),
                    ends_on = table.Column<LocalDate>(type: "date", nullable: false),
                    trial_days = table.Column<int>(type: "integer", nullable: false),
                    trial_credits = table.Column<int>(type: "integer", nullable: false),
                    site_text = table.Column<string>(type: "character varying(120)", maxLength: 120, nullable: false),
                    ended_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    created_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_trial_campaigns", x => x.id);
                    table.CheckConstraint("ck_trial_campaigns_dates", "ends_on >= starts_on");
                    table.CheckConstraint("ck_trial_campaigns_terms", "trial_days > 0 AND trial_credits >= 0");
                });

            // T-188: bitirilmemiş kampanyaların tarihleri çakışamaz (iki uç dahil); eşzamanlı kayıtta ikincisi 409 trial_campaign_overlap.
            migrationBuilder.Sql("""
                ALTER TABLE platform.trial_campaigns
                  ADD CONSTRAINT ex_trial_campaigns_dates
                  EXCLUDE USING gist (daterange(starts_on, ends_on, '[]') WITH &&)
                  WHERE (ended_utc IS NULL);
                """);

            migrationBuilder.CreateIndex(
                name: "ix_subscriptions_trial_campaign_id",
                schema: "platform",
                table: "subscriptions",
                column: "trial_campaign_id");

            migrationBuilder.AddForeignKey(
                name: "fk_subscriptions_trial_campaigns_trial_campaign_id",
                schema: "platform",
                table: "subscriptions",
                column: "trial_campaign_id",
                principalSchema: "platform",
                principalTable: "trial_campaigns",
                principalColumn: "id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "fk_subscriptions_trial_campaigns_trial_campaign_id",
                schema: "platform",
                table: "subscriptions");

            migrationBuilder.DropTable(
                name: "trial_campaigns",
                schema: "platform");

            migrationBuilder.DropIndex(
                name: "ix_subscriptions_trial_campaign_id",
                schema: "platform",
                table: "subscriptions");

            migrationBuilder.DropColumn(
                name: "trial_campaign_id",
                schema: "platform",
                table: "subscriptions");
        }
    }
}
