using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.SharedKernel;

namespace Omvila.Modules.Identity.Infrastructure;

/// <summary>
/// Identity'nin imha payı (T-169; sureler-ve-ayarlar.md ExpiredCredentialRetentionDays): süresi dolalı 30 günü geçen OTP kodları
/// (telefon), yenileme jetonları ve güvenilen cihazlar (telefon) silinir. Kilit ve saatlik sınır pencereleri bu süreden kısadır.
/// </summary>
internal sealed class IdentityRecordPurger(IdentityDbContext db) : IExpiredRecordPurger
{
    public string Name => "Identity";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var cutoff = now - Duration.FromDays(PlatformDefaults.ExpiredCredentialRetentionDays);
        return await db.OtpChallenges.Where(o => o.ExpiresUtc < cutoff && (o.LockedUntilUtc == null || o.LockedUntilUtc < cutoff)).ExecuteDeleteAsync(ct)
            + await db.RefreshTokens.Where(t => t.ExpiresUtc < cutoff).ExecuteDeleteAsync(ct)
            + await db.TrustedDevices.Where(d => d.ExpiresUtc < cutoff).ExecuteDeleteAsync(ct);
    }
}
