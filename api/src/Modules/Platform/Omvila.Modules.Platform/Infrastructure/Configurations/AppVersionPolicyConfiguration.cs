using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Platform.Domain;

namespace Omvila.Modules.Platform.Infrastructure.Configurations;

/// <summary>platform.app_version_policies: uygulama × platform başına tek satır (T-183); platform verisi, marka yok.</summary>
internal sealed class AppVersionPolicyConfiguration : IEntityTypeConfiguration<AppVersionPolicy>
{
    public const string AppPlatformIndex = "ix_app_version_policies_app_platform";

    public void Configure(EntityTypeBuilder<AppVersionPolicy> builder)
    {
        builder.ToTable("app_version_policies", table =>
        {
            table.HasCheckConstraint("ck_app_version_policies_app", "app IN ('Customer', 'Business')");
            table.HasCheckConstraint("ck_app_version_policies_platform", "platform IN ('iOS', 'Android')");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.App).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.Platform).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.MinimumVersion).HasMaxLength(14);
        builder.Property(x => x.RecommendedVersion).HasMaxLength(14);
        builder.Property(x => x.Version).IsRowVersion();
        builder.HasIndex(x => new { x.App, x.Platform }).IsUnique().HasDatabaseName(AppPlatformIndex);
    }
}
