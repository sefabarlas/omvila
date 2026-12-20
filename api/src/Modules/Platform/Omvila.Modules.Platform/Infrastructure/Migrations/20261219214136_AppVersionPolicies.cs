using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class AppVersionPolicies : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "app_version_policies",
                schema: "platform",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    app = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false),
                    platform = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false),
                    minimum_version = table.Column<string>(type: "character varying(14)", maxLength: 14, nullable: false),
                    recommended_version = table.Column<string>(type: "character varying(14)", maxLength: 14, nullable: false),
                    updated_by_user_id = table.Column<Guid>(type: "uuid", nullable: true),
                    updated_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true),
                    xmin = table.Column<uint>(type: "xid", rowVersion: true, nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_app_version_policies", x => x.id);
                    table.CheckConstraint("ck_app_version_policies_app", "app IN ('Customer', 'Business')");
                    table.CheckConstraint("ck_app_version_policies_platform", "platform IN ('iOS', 'Android')");
                });

            migrationBuilder.CreateIndex(
                name: "ix_app_version_policies_app_platform",
                schema: "platform",
                table: "app_version_policies",
                columns: new[] { "app", "platform" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "app_version_policies",
                schema: "platform");
        }
    }
}
