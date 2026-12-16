using Microsoft.EntityFrameworkCore;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Sms;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Features.SmsDeliveryReports;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Jobs;

/// <summary>
/// Raporu web kancasıyla göndermeyen SMS sağlayıcısının (Mutlucell, T-03) teslim durumunu sorgular. Gönderimden sonra
/// <see cref="PlatformDefaults.SmsStatusWindowHours"/> boyunca teslim durumu bilinmeyen SMS'ler için tek sorgu yapılır; açık mesaj
/// yoksa sağlayıcıya gidilmez; web kancalı veya kapalı sağlayıcıda sorgu null döner, iş bir şey yapmaz. Sonuç web kancasıyla gelen raporla aynı yoldan uygulanır (<see cref="SmsDeliveryReportHandler"/>):
/// teslim edildi → DeliveredUtc; teslim edilemedi → kontör iadesi ve geri çekilmeyle yeniden deneme (doğrulama kodu yeniden
/// gönderilmez). Sorgulanamazsa satırlar değişmez, sonraki çalışma yeniden dener. Süre dolunca durum bilinmiyor kalır.
/// </summary>
internal sealed class PollSmsDeliveries(
    NotificationsDbContext db, ISmsDeliveryReportPoller poller, SmsDeliveryReportHandler reports, IClock clock) : IPeriodicJob
{
    public string Key => "PollSmsDeliveries";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var from = now - Duration.FromHours(PlatformDefaults.SmsStatusWindowHours);
        var open = await db.Outbox.AsNoTracking()
            .Where(m => m.Status == NotificationStatus.Sent && m.ChannelUsed == NotificationMessage.SmsChannel
                && m.DeliveredUtc == null && m.ProviderMessageId != null && m.ScheduledUtc >= from)
            .Select(m => new { m.ProviderMessageId, m.ScheduledUtc })
            .ToListAsync(ct);
        if (open.Count == 0)
        {
            return;
        }

        var settled = await poller.GetSettledReportsAsync(open.Min(m => m.ScheduledUtc), now, ct);
        if (settled is null || settled.Count == 0)
        {
            return;
        }

        // Yalnız açık SMS'lerin raporu uygulanır (aralıktaki başka paketler, örn. paneldeki elle gönderimler, yok sayılır).
        var openIds = open.Select(m => m.ProviderMessageId!).ToHashSet(StringComparer.Ordinal);
        await reports.ApplyAsync([.. settled.Where(r => openIds.Contains(r.ProviderMessageId))], ct);
    }
}
