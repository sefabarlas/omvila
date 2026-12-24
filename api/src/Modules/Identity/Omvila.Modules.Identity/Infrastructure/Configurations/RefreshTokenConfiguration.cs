using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Omvila.Modules.Identity.Domain;

namespace Omvila.Modules.Identity.Infrastructure.Configurations;

internal sealed class RefreshTokenConfiguration : IEntityTypeConfiguration<RefreshToken>
{
    public void Configure(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("refresh_tokens", table =>
        {
            table.HasCheckConstraint("ck_refresh_tokens_client_type", "client_type IN ('Web', 'Mobile')");
            table.HasCheckConstraint("ck_refresh_tokens_audience", "audience IN ('manage', 'me', 'admin')");
        });
        builder.HasKey(x => x.Id);
        builder.Property(x => x.Id).ValueGeneratedNever();
        builder.Property(x => x.TokenHash).HasMaxLength(64);
        builder.HasIndex(x => x.TokenHash).IsUnique();
        builder.HasIndex(x => x.FamilyId);
        // Marka oturum listesi (platform paneli "Etkinlik"; T-185) ve üyelik oturumlarının iptali.
        builder.HasIndex(x => new { x.MembershipId, x.CreatedUtc });
        builder.Property(x => x.ClientType).HasConversion<string>().HasMaxLength(10);
        builder.Property(x => x.RevokedReason).HasMaxLength(30);
        builder.Property(x => x.Audience).HasMaxLength(10).HasDefaultValue(RefreshToken.ManageAudience);
    }
}
