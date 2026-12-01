using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Integrations.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class CalendarLinkAccountEmail : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "account_email",
                schema: "integrations",
                table: "calendar_links",
                type: "character varying(320)",
                maxLength: 320,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "account_email",
                schema: "integrations",
                table: "calendar_links");
        }
    }
}
