using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Infrastructure.Configurations;

/// <summary>
/// platform.trial_campaigns (T-188); platform verisi, marka yok. Bitirilmemiş kampanyaların tarihleri çakışamaz: dışlama kısıtı
/// (<see cref="DatesConstraint"/>) migration'da SQL ile eklenir.
/// </summary>
internal sealed class TrialCampaignConfiguration : IEntityTypeConfiguration<TrialCampaign>
{
    public const string DatesConstraint = "ex_trial_campaigns_dates";

    public void Configure(EntityTypeBuilder<TrialCampaign> builder)
    {
        builder.ToTable("trial_campaigns", table =>
        {
            table.HasCheckConstraint("ck_trial_campaigns_dates", "ends_on >= starts_on");
            table.HasCheckConstraint("ck_trial_campaigns_terms", "trial_days > 0 AND trial_credits >= 0");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.Name).HasMaxLength(TrialCampaign.NameMaxLength);
        builder.Property(x => x.SiteText).HasMaxLength(TrialCampaign.SiteTextMaxLength);
        builder.Property(x => x.Version).IsRowVersion();
    }
}
