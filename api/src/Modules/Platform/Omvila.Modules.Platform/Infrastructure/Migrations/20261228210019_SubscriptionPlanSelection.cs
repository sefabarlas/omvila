using Microsoft.EntityFrameworkCore.Migrations;
using NodaTime;

#nullable disable

namespace Omvila.Modules.Platform.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class SubscriptionPlanSelection : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Instant>(
                name: "plan_selected_utc",
                schema: "platform",
                table: "subscriptions",
                type: "timestamp with time zone",
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "billing_cycle",
                schema: "platform",
                table: "subscription_invoices",
                type: "character varying(10)",
                maxLength: 10,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "plan_name",
                schema: "platform",
                table: "subscription_invoices",
                type: "character varying(60)",
                maxLength: 60,
                nullable: true);

            migrationBuilder.AddCheckConstraint(
                name: "ck_subscription_invoices_billing_cycle",
                schema: "platform",
                table: "subscription_invoices",
                sql: "billing_cycle IS NULL OR billing_cycle IN ('Monthly', 'Yearly')");

            // Bu sürümden önce ödeyen, fatura kesilen veya planı platform ekibince değiştirilen salonlar planını seçmiş sayılır (T-192); kesilmiş
            // faturalar o anki planı taşır. Tablolar FORCE RLS altındadır: platform bağlamı.
            migrationBuilder.Sql("""
                SELECT set_config('app.is_platform', 'true', true);
                UPDATE platform.subscription_invoices i
                   SET plan_name = p.name,
                       billing_cycle = CASE WHEN i.period_end - i.period_start > 31 THEN 'Yearly' ELSE 'Monthly' END
                  FROM platform.subscriptions s JOIN platform.plans p ON p.id = s.plan_id
                 WHERE s.id = i.subscription_id;
                UPDATE platform.subscriptions s
                   SET plan_selected_utc = now()
                 WHERE s.payment_method IS NOT NULL
                    OR s.status = 'Active'
                    OR EXISTS (SELECT 1 FROM platform.subscription_invoices i WHERE i.subscription_id = s.id)
                    OR EXISTS (SELECT 1 FROM platform.audit_logs a
                               WHERE a.entity_type = 'Subscription' AND a.entity_id = s.id AND a.changes -> 'planCode' IS NOT NULL);
                SELECT set_config('app.is_platform', '', true);
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_subscription_invoices_billing_cycle",
                schema: "platform",
                table: "subscription_invoices");

            migrationBuilder.DropColumn(
                name: "plan_selected_utc",
                schema: "platform",
                table: "subscriptions");

            migrationBuilder.DropColumn(
                name: "billing_cycle",
                schema: "platform",
                table: "subscription_invoices");

            migrationBuilder.DropColumn(
                name: "plan_name",
                schema: "platform",
                table: "subscription_invoices");
        }
    }
}
