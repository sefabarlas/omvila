using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Tenancy.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class OvernightWorkingHours : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_staff_working_hours_range",
                schema: "tenancy",
                table: "staff_working_hours");

            migrationBuilder.DropCheckConstraint(
                name: "ck_branch_working_hours_range",
                schema: "tenancy",
                table: "branch_working_hours");

            migrationBuilder.AddCheckConstraint(
                name: "ck_staff_working_hours_range",
                schema: "tenancy",
                table: "staff_working_hours",
                sql: "start_time <> end_time");

            migrationBuilder.AddCheckConstraint(
                name: "ck_branch_working_hours_range",
                schema: "tenancy",
                table: "branch_working_hours",
                sql: "start_time <> end_time");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropCheckConstraint(
                name: "ck_staff_working_hours_range",
                schema: "tenancy",
                table: "staff_working_hours");

            migrationBuilder.DropCheckConstraint(
                name: "ck_branch_working_hours_range",
                schema: "tenancy",
                table: "branch_working_hours");

            migrationBuilder.AddCheckConstraint(
                name: "ck_staff_working_hours_range",
                schema: "tenancy",
                table: "staff_working_hours",
                sql: "start_time < end_time");

            migrationBuilder.AddCheckConstraint(
                name: "ck_branch_working_hours_range",
                schema: "tenancy",
                table: "branch_working_hours",
                sql: "start_time < end_time");
        }
    }
}
