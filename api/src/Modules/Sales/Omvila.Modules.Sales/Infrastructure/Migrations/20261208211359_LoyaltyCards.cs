using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;
using Omvila.Infrastructure.Persistence;

#nullable disable

namespace Omvila.Modules.Sales.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class LoyaltyCards : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "loyalty_programs",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    is_enabled = table.Column<bool>(type: "boolean", nullable: false),
                    stamp_target = table.Column<int>(type: "integer", nullable: false),
                    reward_service_id = table.Column<Guid>(type: "uuid", nullable: true),
                    eligible_scope = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    reward_validity_days = table.Column<int>(type: "integer", nullable: true),
                    created_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    updated_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    updated_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false),
                    eligible_service_ids = table.Column<List<Guid>>(type: "uuid[]", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_loyalty_programs", x => x.id);
                    table.CheckConstraint("ck_loyalty_programs_eligible_scope", "eligible_scope IN ('AllServices', 'SelectedServices')");
                    table.CheckConstraint("ck_loyalty_programs_reward_service", "NOT is_enabled OR reward_service_id IS NOT NULL");
                    table.CheckConstraint("ck_loyalty_programs_stamp_target", "stamp_target BETWEEN 2 AND 50");
                });

            migrationBuilder.CreateTable(
                name: "loyalty_rewards",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_customer_id = table.Column<Guid>(type: "uuid", nullable: false),
                    service_id = table.Column<Guid>(type: "uuid", nullable: false),
                    earned_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    expires_on = table.Column<LocalDate>(type: "date", nullable: true),
                    status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    redeemed_appointment_item_id = table.Column<Guid>(type: "uuid", nullable: true),
                    redeemed_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    redeemed_by_user_id = table.Column<Guid>(type: "uuid", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_loyalty_rewards", x => x.id);
                    table.CheckConstraint("ck_loyalty_rewards_status", "status IN ('Available', 'Redeemed', 'Expired')");
                });

            migrationBuilder.CreateTable(
                name: "loyalty_stamp_entries",
                schema: "sales",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_customer_id = table.Column<Guid>(type: "uuid", nullable: false),
                    kind = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    delta = table.Column<int>(type: "integer", nullable: false),
                    appointment_id = table.Column<Guid>(type: "uuid", nullable: true),
                    reason = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: true),
                    by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    occurred_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_loyalty_stamp_entries", x => x.id);
                    table.CheckConstraint("ck_loyalty_stamp_entries_delta", "delta <> 0");
                    table.CheckConstraint("ck_loyalty_stamp_entries_kind", "kind IN ('Earned', 'Adjusted', 'Converted')");
                });

            migrationBuilder.CreateIndex(
                name: "ix_loyalty_programs_brand_id",
                schema: "sales",
                table: "loyalty_programs",
                column: "brand_id",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "ix_loyalty_rewards_brand_id_brand_customer_id_status",
                schema: "sales",
                table: "loyalty_rewards",
                columns: new[] { "brand_id", "brand_customer_id", "status" });

            migrationBuilder.CreateIndex(
                name: "ix_loyalty_rewards_brand_id_redeemed_appointment_item_id",
                schema: "sales",
                table: "loyalty_rewards",
                columns: new[] { "brand_id", "redeemed_appointment_item_id" },
                unique: true,
                filter: "redeemed_appointment_item_id IS NOT NULL");

            migrationBuilder.CreateIndex(
                name: "ix_loyalty_rewards_status_expires_on",
                schema: "sales",
                table: "loyalty_rewards",
                columns: new[] { "status", "expires_on" });

            migrationBuilder.CreateIndex(
                name: "ix_loyalty_stamp_entries_brand_id_brand_customer_id",
                schema: "sales",
                table: "loyalty_stamp_entries",
                columns: new[] { "brand_id", "brand_customer_id" });

            migrationBuilder.CreateIndex(
                name: "ux_loyalty_stamp_entries_brand_id_appointment_id",
                schema: "sales",
                table: "loyalty_stamp_entries",
                columns: new[] { "brand_id", "appointment_id" },
                unique: true,
                filter: "kind = 'Earned'");

            migrationBuilder.EnableTenantIsolation("sales", "loyalty_programs");
            migrationBuilder.EnableTenantIsolation("sales", "loyalty_stamp_entries");
            migrationBuilder.EnableTenantIsolation("sales", "loyalty_rewards");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "loyalty_programs",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "loyalty_rewards",
                schema: "sales");

            migrationBuilder.DropTable(
                name: "loyalty_stamp_entries",
                schema: "sales");
        }
    }
}
