using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Retention;
using Omvila.SharedKernel;

namespace Omvila.Modules.Platform.Infrastructure;

/// <summary>
/// Platform'un imha payı (T-169): açılış duyurusu kaydı onaydan LaunchNotificationRetentionYears sonra silinir (onayın ispatı
/// için tutulan adres, zaman, sürüm ve IP; aydınlatma metni T-154 (3)).
/// </summary>
internal sealed class PlatformRecordPurger(PlatformDbContext db) : IExpiredRecordPurger
{
    public string Name => "Platform";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var cutoff = now.InUtc().LocalDateTime.PlusYears(-PlatformDefaults.LaunchNotificationRetentionYears).InUtc().ToInstant();
        return await db.LaunchNotifications.Where(n => n.ConsentedUtc < cutoff).ExecuteDeleteAsync(ct);
    }
}
