using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Observability;
using Omvila.Infrastructure.Sms;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Jobs;

/// <summary>
/// WhatsApp mesajlarının teslim durumunu sorgular (T-176 (3): Verimor bize webhook göndermez). Teslim edildi → DeliveredUtc;
/// teslim edilemedi → kontör iade edilir, SMS açıksa satır SMS için yeniden kuyruğa girer, kapalıysa Failed olur
/// (bildirimler.md § Kanal planı). Gönderimden sonra <see cref="PlatformDefaults.WhatsAppStatusWindowHours"/> boyunca izlenir.
/// Sorgulanamazsa (ağ, hız sınırı) satırlar değişmez, sonraki çalışma yeniden dener.
/// </summary>
internal sealed class PollWhatsAppDeliveries(
    NotificationsDbContext db, IWhatsAppSender whatsApp, IClock clock, IIdGenerator ids, IOptions<SmsOptions> smsOptions) : IPeriodicJob
{
    public string Key => "PollWhatsAppDeliveries";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var from = now - Duration.FromHours(PlatformDefaults.WhatsAppStatusWindowHours);
        var open = await db.Outbox.AsNoTracking()
            .Where(m => m.Status == NotificationStatus.Sent && m.ChannelUsed == NotificationMessage.WhatsAppChannel
                && m.DeliveredUtc == null && m.ProviderMessageId != null && m.ScheduledUtc >= from)
            .Select(m => new { m.ProviderMessageId, m.ScheduledUtc })
            .ToListAsync(ct);
        if (open.Count == 0)
        {
            return;
        }

        var providerIds = open.Select(m => m.ProviderMessageId!).ToArray();
        var deliveries = await whatsApp.GetDeliveriesAsync(providerIds, open.Min(m => m.ScheduledUtc), ct);
        var settled = deliveries.Where(d => d.Value.Status != WhatsAppDeliveryStatus.Pending).Select(d => d.Key).ToArray();
        if (settled.Length == 0)
        {
            return;
        }

        // Sağlayıcı çağrısı satır kilidi tutmadan yapılır; kilit yalnız sonuç yazılırken alınır.
        var messages = await db.Outbox
            .FromSql($"SELECT * FROM notifications.notification_outbox WHERE provider_message_id = ANY({settled}) ORDER BY id FOR UPDATE")
            .ToListAsync(ct);
        foreach (var message in messages)
        {
            await ApplyAsync(message, deliveries[message.ProviderMessageId!], now, ct);
        }

        await db.SaveChangesAsync(ct);
    }

    private async Task ApplyAsync(NotificationMessage message, WhatsAppDelivery delivery, Instant now, CancellationToken ct)
    {
        if (delivery.Status == WhatsAppDeliveryStatus.Delivered)
        {
            if (message.MarkDelivered(delivery.DeliveredUtc ?? now))
            {
                OmvilaMetrics.WhatsAppDeliveryReported(delivered: true);
            }

            return;
        }

        if (message.MarkWhatsAppUndelivered(delivery.FailureReason ?? WhatsAppDelivery.UndeliveredReason, now, smsOptions.Value.IsEnabled) is not { } refund)
        {
            return;
        }

        OmvilaMetrics.WhatsAppDeliveryReported(delivered: false);
        await CreditLedger.RefundAsync(db, ids, message, refund, now, ct);
    }
}
