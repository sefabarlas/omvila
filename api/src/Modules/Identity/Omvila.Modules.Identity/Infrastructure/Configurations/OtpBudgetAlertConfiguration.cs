using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Identity.Domain;

namespace Omvila.Modules.Identity.Infrastructure.Configurations;

internal sealed class OtpBudgetAlertConfiguration : IEntityTypeConfiguration<OtpBudgetAlert>
{
    public void Configure(EntityTypeBuilder<OtpBudgetAlert> builder)
    {
        builder.ToTable("otp_budget_alerts", table =>
        {
            table.HasCheckConstraint("ck_otp_budget_alerts_window_kind", "window_kind IN ('Hour', 'Day')");
            table.HasCheckConstraint("ck_otp_budget_alerts_level", "level IN ('Alert', 'Limit')");
        });
        builder.HasKey(x => new { x.WindowKind, x.Level });
        builder.Property(x => x.WindowKind).HasConversion<string>().HasMaxLength(8);
        builder.Property(x => x.Level).HasConversion<string>().HasMaxLength(8);
    }
}
