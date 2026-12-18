using System;
using Microsoft.EntityFrameworkCore.Migrations;
using Omvila.Infrastructure.Persistence;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class BrandClosureRequests : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "brand_closure_requests",
                schema: "platform",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    requested_by_user_id = table.Column<Guid>(type: "uuid", nullable: false),
                    notify_email = table.Column<string>(type: "character varying(254)", maxLength: 254, nullable: true),
                    status = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false),
                    requested_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    resolved_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    resolved_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    message = table.Column<string>(type: "character varying(300)", maxLength: 300, nullable: true),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_brand_closure_requests", x => x.id);
                    table.CheckConstraint("ck_brand_closure_requests_message", "(status = 'Rejected') = (message IS NOT NULL)");
                    table.CheckConstraint("ck_brand_closure_requests_resolved", "(status = 'Pending') = (resolved_utc IS NULL AND resolved_by_user_id IS NULL)");
                    table.CheckConstraint("ck_brand_closure_requests_status", "status IN ('Pending', 'Completed', 'Rejected')");
                });

            migrationBuilder.CreateIndex(
                name: "ix_brand_closure_requests_brand_id_requested_utc",
                schema: "platform",
                table: "brand_closure_requests",
                columns: new[] { "brand_id", "requested_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_brand_closure_requests_pending",
                schema: "platform",
                table: "brand_closure_requests",
                column: "brand_id",
                unique: true,
                filter: "status = 'Pending'");

            migrationBuilder.CreateIndex(
                name: "ix_brand_closure_requests_status_requested_utc",
                schema: "platform",
                table: "brand_closure_requests",
                columns: new[] { "status", "requested_utc" });

            migrationBuilder.EnableTenantIsolation("platform", "brand_closure_requests");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "brand_closure_requests",
                schema: "platform");
        }
    }
}
