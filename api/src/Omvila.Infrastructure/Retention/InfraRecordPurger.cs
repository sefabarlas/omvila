using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Retention;

/// <summary>
/// Altyapı tabloları: işlenmiş entegrasyon olayları ve işleyici kayıtları (yük kişisel veri taşıyabilir; ProcessedEventRetentionDays) ve sahte SMS
/// günlüğü (yalnız test ortamlarında dolar; DevSmsLogRetentionDays) ve periyodik iş çalışma kayıtları (kişisel veri yok; tablo sınırsız
/// büyümesin diye, JobRunRetentionDays).
/// </summary>
internal sealed class InfraRecordPurger(InfraDbContext db) : IExpiredRecordPurger
{
    public string Name => "Infra";

    public async Task<int> PurgeAsync(Instant now, CancellationToken ct)
    {
        var events = now - Duration.FromDays(PlatformDefaults.ProcessedEventRetentionDays);
        var sms = now - Duration.FromDays(PlatformDefaults.DevSmsLogRetentionDays);
        var jobRuns = now - Duration.FromDays(PlatformDefaults.JobRunRetentionDays);
        return await db.OutboxEvents.Where(m => m.ProcessedUtc != null && m.ProcessedUtc < events).ExecuteDeleteAsync(ct)
            + await db.ProcessedEvents.Where(p => p.ProcessedUtc < events).ExecuteDeleteAsync(ct)
            + await db.DevSmsLog.Where(m => m.SentUtc < sms).ExecuteDeleteAsync(ct)
            + await db.JobRuns.Where(r => r.StartedUtc < jobRuns).ExecuteDeleteAsync(ct);
    }
}
