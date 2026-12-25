using System;
using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;
using Omvila.Infrastructure.Persistence;

#nullable disable

namespace Omvila.Modules.Tenancy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class BrandSuspension : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "message_to_brand",
                schema: "tenancy",
                table: "brands",
                type: "character varying(300)",
                maxLength: 300,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "status_before_suspension",
                schema: "tenancy",
                table: "brands",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);

            migrationBuilder.AddColumn<Instant>(
                name: "suspended_utc",
                schema: "tenancy",
                table: "brands",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.CreateTable(
                name: "brand_suspensions",
                schema: "tenancy",
                columns: table => new
                {
                    id = table.Column<Guid>(type: "uuid", nullable: false),
                    brand_id = table.Column<Guid>(type: "uuid", nullable: false),
                    suspended_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: false),
                    ended_utc = table.Column<Instant>(type: "timestamp with time zone", nullable: true)
                },
                constraints: table =>
                {
                    table.PrimaryKey("pk_brand_suspensions", x => x.id);
                    table.ForeignKey(
                        name: "fk_brand_suspensions_brands_brand_id",
                        column: x => x.brand_id,
                        principalSchema: "tenancy",
                        principalTable: "brands",
                        principalColumn: "id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateIndex(
                name: "ix_brand_suspensions_brand_id_suspended_utc",
                schema: "tenancy",
                table: "brand_suspensions",
                columns: new[] { "brand_id", "suspended_utc" });

            migrationBuilder.CreateIndex(
                name: "ix_brand_suspensions_open",
                schema: "tenancy",
                table: "brand_suspensions",
                column: "brand_id",
                unique: true,
                filter: "ended_utc IS NULL");

            // Bu sürümden önce askıya alınmış marka varsa süren askısı şimdi başlamış sayılır. brands FORCE RLS altındadır: platform bağlamı.
            migrationBuilder.Sql("""
                SELECT set_config('app.is_platform', 'true', true);
                UPDATE tenancy.brands
                   SET suspended_utc = now(), status_before_suspension = 'Active', message_to_brand = 'Ayrıntı için OMVILA''ya yazın.'
                 WHERE status = 'Suspended';
                INSERT INTO tenancy.brand_suspensions (id, brand_id, suspended_utc)
                SELECT gen_random_uuid(), id, suspended_utc FROM tenancy.brands WHERE status = 'Suspended';
                SELECT set_config('app.is_platform', '', true);
                """);
            migrationBuilder.EnableTenantIsolation("tenancy", "brand_suspensions");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "brand_suspensions",
                schema: "tenancy");

            migrationBuilder.DropColumn(
                name: "message_to_brand",
                schema: "tenancy",
                table: "brands");

            migrationBuilder.DropColumn(
                name: "status_before_suspension",
                schema: "tenancy",
                table: "brands");

            migrationBuilder.DropColumn(
                name: "suspended_utc",
                schema: "tenancy",
                table: "brands");
        }
    }
}
