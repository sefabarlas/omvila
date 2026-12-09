using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Omvila.Modules.Scheduling.Infrastructure.Migrations
{
    /// <inheritdoc />
    public partial class LoyaltyRewardItems : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "loyalty_reward_id",
                schema: "scheduling",
                table: "appointment_items",
                type: "uuid",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "loyalty_reward_id",
                schema: "scheduling",
                table: "appointment_items");
        }
    }
}
