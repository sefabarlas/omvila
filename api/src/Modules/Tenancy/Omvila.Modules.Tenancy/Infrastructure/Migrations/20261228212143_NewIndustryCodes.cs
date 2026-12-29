using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Tenancy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class NewIndustryCodes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_brands_industry_code",
                schema: "tenancy",
                table: "brands");

            migrationBuilder.AddCheckConstraint(
                name: "ck_brands_industry_code",
                schema: "tenancy",
                table: "brands",
                sql: "industry_code IN ('barber', 'hair_salon', 'beauty', 'spa', 'nail', 'dietitian', 'tattoo', 'pet_grooming', 'personal_training', 'tutoring', 'photography', 'consulting', 'other')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_brands_industry_code",
                schema: "tenancy",
                table: "brands");

            migrationBuilder.AddCheckConstraint(
                name: "ck_brands_industry_code",
                schema: "tenancy",
                table: "brands",
                sql: "industry_code IN ('barber', 'hair_salon', 'beauty', 'spa', 'nail', 'dietitian', 'other')");
        }
    }
}
