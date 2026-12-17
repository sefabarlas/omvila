using System.Text.Json;
using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Domain;

/// <summary>
/// notifications.notification_outbox satırı (alan-modeli.md § NotificationOutbox). Alıcı: telefon (SMS), müşteri
/// (kanal planı [Push, WhatsApp, Sms]: sıradaki kanal ancak önceki ulaştıramazsa denenir) veya işletme kullanıcısı (yalnız push).
/// </summary>
internal sealed class NotificationMessage
{
    private NotificationMessage()
    {
    }

    public Guid Id { get; private set; }

    public Guid? BrandId { get; private set; }

    public string EventCode { get; private set; } = string.Empty;

    public string Category { get; private set; } = "Transactional";

    public string RecipientType { get; private set; } = "Phone";

    public string? RecipientPhone { get; private set; }

    /// <summary>Müşteri veya kullanıcı alıcının kimliği (cihazları bununla bulunur); telefon alıcısında boş.</summary>
    public Guid? RecipientId { get; private set; }

    public string[] ChannelPlan { get; private set; } = ["Sms"];

    public string? ChannelUsed { get; private set; }

    public string Payload { get; private set; } = "{}";

    public string? RenderedBody { get; private set; }

    public Instant ScheduledUtc { get; private set; }

    public NotificationStatus Status { get; private set; }

    public int AttemptCount { get; private set; }

    public int CreditsConsumed { get; private set; }

    public string? ProviderMessageId { get; private set; }

    public string? FailureReason { get; private set; }

    /// <summary>Ait olduğu kayıt türü (ör. Appointment); bekleyen hatırlatmalar bununla düşürülür.</summary>
    public string? ReferenceType { get; private set; }

    public Guid? ReferenceId { get; private set; }

    /// <summary>Aynı olay kodunun şablon çeşidi (ör. aynı gün hatırlatması); boşsa temel metin (alan modeline ek, T-53).</summary>
    public string? TemplateVariant { get; private set; }

    public Instant CreatedUtc { get; private set; }

    /// <summary>Sağlayıcı teslim raporunun "teslim edildi" anı (alan modeline ek, T-64); Sent satırda bir kez yazılır.</summary>
    public Instant? DeliveredUtc { get; private set; }

    public bool PushFirst => ChannelPlan is [PushChannel, ..];

    public bool HasSmsFallback => ChannelPlan.Contains(SmsChannel, StringComparer.Ordinal);

    public bool HasWhatsApp => ChannelPlan.Contains(WhatsAppChannel, StringComparer.Ordinal);

    public const string PushChannel = "Push";

    public const string WhatsAppChannel = "WhatsApp";

    public const string EmailChannel = "Email";

    public bool IsEmail => ChannelPlan is [EmailChannel];

    public const string SmsChannel = "Sms";

    /// <summary>
    /// Telefona SMS satırı; zamanlanmış gönderim verilmezse hemen. <paramref name="customerId"/> verilirse kanal planı
    /// Push ile başlar; <paramref name="whatsApp"/> olayın WhatsApp şablonu olduğunda SMS'ten önce WhatsApp'ı ekler
    /// (bildirimler.md § Kanal planı). <paramref name="pushOnly"/> planı yalnız [Push] yapar (review.invite); müşteri hesabı gerekir.
    /// </summary>
    public static NotificationMessage ForPhone(
        Guid id,
        Guid? brandId,
        string eventCode,
        string phoneE164,
        string payload,
        Instant now,
        Instant? scheduledUtc = null,
        string? referenceType = null,
        Guid? referenceId = null,
        string? templateVariant = null,
        Guid? customerId = null,
        bool whatsApp = false,
        bool pushOnly = false) => new()
        {
            Id = id,
            BrandId = brandId,
            EventCode = eventCode,
            RecipientPhone = phoneE164,
            RecipientType = customerId is null ? "Phone" : "Customer",
            RecipientId = customerId,
            ChannelPlan = pushOnly && customerId is not null
                ? [PushChannel]
                : [.. customerId is null ? [] : new[] { PushChannel }, .. whatsApp ? [WhatsAppChannel] : Array.Empty<string>(), SmsChannel],
            Payload = payload,
            ScheduledUtc = scheduledUtc ?? now,
            CreatedUtc = now,
            Status = NotificationStatus.Pending,
            ReferenceType = referenceType,
            ReferenceId = referenceId,
            TemplateVariant = templateVariant,
        };

    /// <summary>Zamanlanmış e-posta satırı (T-150); alıcı adresi değerlerdedir (<c>eposta</c>).</summary>
    public static NotificationMessage ForEmail(
        Guid id, Guid brandId, string eventCode, string payload, Instant now, Instant scheduledUtc, string? referenceType, Guid? referenceId) => new()
        {
            Id = id,
            BrandId = brandId,
            EventCode = eventCode,
            RecipientType = EmailChannel,
            ChannelPlan = [EmailChannel],
            Payload = payload,
            ScheduledUtc = scheduledUtc,
            CreatedUtc = now,
            Status = NotificationStatus.Pending,
            ReferenceType = referenceType,
            ReferenceId = referenceId,
        };

    /// <summary>İşletme kullanıcısına push satırı (bildirimler.md § İşletme olayları); SMS'e düşmez.</summary>
    public static NotificationMessage ForUser(
        Guid id, Guid brandId, string eventCode, Guid userId, string payload, Instant now, Instant scheduledUtc, string? referenceType, Guid? referenceId, string? templateVariant) => new()
        {
            Id = id,
            BrandId = brandId,
            EventCode = eventCode,
            RecipientType = Device.UserOwner,
            RecipientId = userId,
            ChannelPlan = [PushChannel],
            Payload = payload,
            ScheduledUtc = scheduledUtc,
            CreatedUtc = now,
            Status = NotificationStatus.Pending,
            ReferenceType = referenceType,
            ReferenceId = referenceId,
            TemplateVariant = templateVariant,
        };

    /// <summary>En az bir cihaza push kabul edildi; kontör düşmez.</summary>
    public void MarkPushed(string body, string? providerMessageId)
    {
        EnsurePending();
        AttemptCount++;
        RenderedBody = body;
        ChannelUsed = PushChannel;
        ProviderMessageId = providerMessageId;
        FailureReason = null;
        Status = NotificationStatus.Sent;
        RedactOneTimeCode();
    }

    /// <summary>Sağlayıcı mesajı kabul etti; <paramref name="credits"/> bu gönderim için düşülen kontör (platform mesajında 0).</summary>
    public void MarkSent(string body, string? providerMessageId, int credits = 0)
    {
        EnsurePending();
        AttemptCount++;
        RenderedBody = body;
        ChannelUsed = IsEmail ? EmailChannel : SmsChannel;
        ProviderMessageId = providerMessageId;
        CreditsConsumed = credits;
        FailureReason = null;
        Status = NotificationStatus.Sent;
        RedactOneTimeCode();
    }

    /// <summary>Sağlayıcı WhatsApp mesajını kuyruğa aldı; teslim durumu ayrıca sorgulanır (T-176).</summary>
    public void MarkSentByWhatsApp(string body, string? providerMessageId, int credits)
    {
        MarkSent(body, providerMessageId, credits);
        ChannelUsed = WhatsAppChannel;
    }

    /// <summary>Gönderilmedi ve gönderilmeyecek (ör. <c>insufficient_credits</c>; alan-modeli.md § CreditTransaction).</summary>
    public void MarkSkipped(string reason)
    {
        EnsurePending();
        FailureReason = reason;
        Status = NotificationStatus.Skipped;
        RedactOneTimeCode();
    }

    /// <summary>
    /// Gönderim denemesi başarısız: <paramref name="maxAttempts"/>'e ulaşıldıysa veya hata kalıcıysa Failed; değilse Pending
    /// kalır ve <paramref name="backoff"/> sonra yeniden denenir (dilim-03 kriter 10).
    /// </summary>
    public void MarkAttemptFailed(string reason, Instant now, Func<int, Duration> backoff, int maxAttempts, bool permanent = false)
    {
        ArgumentNullException.ThrowIfNull(backoff);
        EnsurePending();
        AttemptCount++;
        ScheduleRetryOrFail(reason, now, backoff, maxAttempts, permanent);
    }

    /// <summary>
    /// Sağlayıcının istek sınırına takıldı (T-177): mesaj gitmedi, deneme sayılmaz; <paramref name="until"/> anında aynı planla
    /// yeniden denenir.
    /// </summary>
    public void Postpone(Instant until)
    {
        EnsurePending();
        ScheduledUtc = until;
    }

    /// <summary>Teslim raporu "teslim edildi": Sent satırda ilk raporda true; tekrar gelen veya geç kalan rapor false.</summary>
    public bool MarkDelivered(Instant now)
    {
        if (Status != NotificationStatus.Sent || DeliveredUtc is not null)
        {
            return false;
        }

        DeliveredUtc = now;
        return true;
    }

    /// <summary>
    /// Teslim raporu "teslim edilemedi": yalnız teslim edilmemiş Sent satırda geçerlidir. Deneme sayısı gönderimde
    /// artmıştı; sınırdaysa Failed, değilse geri çekilmeyle Pending. Düşülen kontör iade edilmek üzere döner (yoksa 0).
    /// Giriş kodu yeniden gönderilmez (kod gönderimde silinmiştir; kişi yeni kod ister): doğrudan Failed.
    /// </summary>
    public int? MarkDeliveryFailed(string reason, Instant now, Func<int, Duration> backoff, int maxAttempts)
    {
        ArgumentNullException.ThrowIfNull(backoff);
        if (Status != NotificationStatus.Sent || DeliveredUtc is not null)
        {
            return null;
        }

        var refund = CreditsConsumed;
        CreditsConsumed = 0;
        Status = NotificationStatus.Pending;
        ScheduleRetryOrFail(reason, now, backoff, maxAttempts, permanent: IsOneTimeCode);
        return refund;
    }

    /// <summary>
    /// WhatsApp mesajı teslim edilemedi (T-176): WhatsApp yeniden denenmez. <paramref name="smsEnabled"/> ise satır hemen SMS için
    /// kuyruğa döner, değilse Failed. Doğrulama kodu SMS'e düşmez (kod gönderimde silinmiştir; kişi yeni kod ister). Düşülen kontör
    /// iade edilmek üzere döner; satır artık izlenmiyorsa null.
    /// </summary>
    public int? MarkWhatsAppUndelivered(string reason, Instant now, bool smsEnabled)
    {
        if (Status != NotificationStatus.Sent || DeliveredUtc is not null || !string.Equals(ChannelUsed, WhatsAppChannel, StringComparison.Ordinal))
        {
            return null;
        }

        var refund = CreditsConsumed;
        CreditsConsumed = 0;
        FailureReason = reason;
        ChannelUsed = null;
        if (!smsEnabled || !HasSmsFallback || IsOneTimeCode)
        {
            Status = NotificationStatus.Failed;
            return refund;
        }

        ChannelPlan = [SmsChannel];
        ProviderMessageId = null;
        ScheduledUtc = now;
        Status = NotificationStatus.Pending;
        return refund;
    }

    private void ScheduleRetryOrFail(string reason, Instant now, Func<int, Duration> backoff, int maxAttempts, bool permanent)
    {
        FailureReason = reason;
        if (permanent || AttemptCount >= maxAttempts)
        {
            Status = NotificationStatus.Failed;
            RedactOneTimeCode();
            return;
        }

        // Tekrar zamanı ScheduledUtc'dir: dağıtıcının taradığı kısmi indeks (status = 'Pending') aynen kullanılır.
        ScheduledUtc = now + backoff(AttemptCount);
    }

    private bool IsOneTimeCode => string.Equals(EventCode, NotificationEvents.OtpCode, StringComparison.Ordinal);

    /// <summary>
    /// Giriş kodu (otp.code) gönderim sonuçlanınca (Sent, Skipped, Failed) satırda düz metin kalmaz (guvenlik-kvkk.md § OTP):
    /// değerdeki kod boşaltılır, gönderilen metinde maskelenir. Satır kalır (teslim raporu, kayıt). Bekleyen satırda
    /// tekrar deneme için durur.
    /// </summary>
    private void RedactOneTimeCode()
    {
        if (!IsOneTimeCode)
        {
            return;
        }

        Dictionary<string, string> values;
        try
        {
            values = JsonSerializer.Deserialize<Dictionary<string, string>>(Payload) ?? [];
        }
        catch (JsonException)
        {
            // Okunamayan satır (render_failed): kodu ayıklamak yerine değerler bütünüyle silinir.
            Payload = "{}";
            RenderedBody = null;
            return;
        }

        if (!values.TryGetValue(OneTimeCodeKey, out var code) || code.Length == 0)
        {
            return;
        }

        values[OneTimeCodeKey] = string.Empty;
        Payload = JsonSerializer.Serialize(values);
        RenderedBody = RenderedBody?.Replace(code, RedactedCode, StringComparison.Ordinal);
    }

    private const string OneTimeCodeKey = "kod";

    private const string RedactedCode = "******";

    private void EnsurePending()
    {
        if (Status != NotificationStatus.Pending)
        {
            throw new DomainException($"Bildirim {Status} durumunda; yalnız bekleyen bildirim gönderilir.");
        }
    }
}
