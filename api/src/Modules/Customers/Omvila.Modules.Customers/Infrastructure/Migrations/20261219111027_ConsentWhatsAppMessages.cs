using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Customers.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class ConsentWhatsAppMessages : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_consent_records_consent_type",
                schema: "customers",
                table: "consent_records");

            migrationBuilder.AddCheckConstraint(
                name: "ck_consent_records_consent_type",
                schema: "customers",
                table: "consent_records",
                sql: "consent_type IN ('PrivacyNoticeAcknowledged', 'MarketingSms', 'MarketingEmail', 'MarketingPush', 'WhatsAppMessages')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_consent_records_consent_type",
                schema: "customers",
                table: "consent_records");

            migrationBuilder.AddCheckConstraint(
                name: "ck_consent_records_consent_type",
                schema: "customers",
                table: "consent_records",
                sql: "consent_type IN ('PrivacyNoticeAcknowledged', 'MarketingSms', 'MarketingEmail', 'MarketingPush')");
        }
    }
}
