using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Infrastructure.Sms;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Geliştirme ve test sağlayıcısı: mesajı sahte SMS günlüğüne (infra.dev_sms_log, /dev/sms) gönderen "WhatsApp" olarak yazar;
/// test edenler kodları aynı sayfadan okur. Metin ve telefon günlüğe basılmaz. Üretimde seçilemez
/// (FakeProviderOptionsValidator). Gönderim işinin transaction'ında yazar: iş geri alınırsa kayıt da düşer.
/// </summary>
internal sealed class FakeWhatsAppSender(InfraDbContext db, IClock clock, IIdGenerator ids) : IWhatsAppSender
{
    public const string LogSender = "WhatsApp";

    public async Task<WhatsAppSendResult> SendAsync(WhatsAppMessage message, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(message);
        var id = ids.New();
        db.DevSmsLog.Add(new DevSmsMessage
        {
            Id = id,
            PhoneE164 = message.PhoneE164,
            Sender = LogSender,
            Body = message.Body,
            SentUtc = clock.GetCurrentInstant(),
        });
        await db.SaveChangesAsync(ct);
        return new WhatsAppSendResult(WhatsAppSendStatus.Accepted, $"fake-wa-{id}");
    }

    /// <summary>Sahte sağlayıcıda her mesaj teslim edilir.</summary>
    public Task<IReadOnlyDictionary<string, WhatsAppDelivery>> GetDeliveriesAsync(
        IReadOnlyCollection<string> messageIds, Instant since, CancellationToken ct)
    {
        var delivered = new WhatsAppDelivery(WhatsAppDeliveryStatus.Delivered, clock.GetCurrentInstant());
        return Task.FromResult<IReadOnlyDictionary<string, WhatsAppDelivery>>(messageIds.ToDictionary(id => id, _ => delivered, StringComparer.Ordinal));
    }
}
