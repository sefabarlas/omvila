using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Retention;

/// <summary>
/// Altyapı tabloları: işlenmiş entegrasyon olayları ve işleyici kayıtları (yük kişisel veri taşıyabilir; ProcessedEventRetentionDays) ve sahte SMS
/// günlüğü (yalnız test ortamlarında dolar; DevSmsLogRetentionDays).
/// </summary>
internal sealed class InfraRecordPurger(InfraDbContext db) : IExpiredRecordPurger
{
    public string Name => "Infra";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var events = now - Duration.FromDays(PlatformDefaults.ProcessedEventRetentionDays);
        var sms = now - Duration.FromDays(PlatformDefaults.DevSmsLogRetentionDays);
        return await db.OutboxEvents.Where(m => m.ProcessedUtc != null && m.ProcessedUtc < events).ExecuteDeleteAsync(ct)
            + await db.ProcessedEvents.Where(p => p.ProcessedUtc < events).ExecuteDeleteAsync(ct)
            + await db.DevSmsLog.Where(m => m.SentUtc < sms).ExecuteDeleteAsync(ct);
    }
}
