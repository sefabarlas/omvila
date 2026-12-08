using Microsoft.Extensions.Logging;
using NodaTime;
using Omvila.Infrastructure.Jobs;

namespace Omvila.Infrastructure.Retention;

/// <summary>
/// Günlük imha işi (guvenlik-kvkk.md § Saklama; kisisel-veri-envanteri.md § 7 E1, E2, E4; T-169): kayıtlı her
/// <see cref="IExpiredRecordPurger"/>'ı sırayla çalıştırır. Kişisel veri günlüğe yazılmaz, yalnız sayı.
/// </summary>
internal sealed partial class PurgeExpiredRecords(
    IEnumerable<IExpiredRecordPurger> purgers, IClock clock, ILogger<PurgeExpiredRecords> logger) : IPeriodicJob
{
    public string Key => "PurgeExpiredRecords";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        foreach (var purger in purgers)
        {
            var count = await purger.PurgeAsync(now, ct);
            if (count > 0)
            {
                LogPurged(logger, purger.Name, count);
            }
        }
    }

    [LoggerMessage(Level = LogLevel.Information, Message = "Retention purged {Count} rows ({Purger})")]
    private static partial void LogPurged(ILogger logger, string purger, int count);
}
