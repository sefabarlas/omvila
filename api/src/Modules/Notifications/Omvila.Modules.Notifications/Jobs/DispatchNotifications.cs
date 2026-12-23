using Omvila.Infrastructure.Email;
using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Jobs;
using Omvila.Infrastructure.Messaging;
using Omvila.Infrastructure.Push;
using Omvila.Infrastructure.Sms;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.Modules.Notifications.Templates;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Jobs;

/// <summary>
/// DispatchNotifications (docs/mimari/mimari.md § Arka plan işleri; dilim-03 kriter 7, 10, 11): zamanı gelmiş bekleyen
/// bildirimleri (ScheduledUtc ≤ şimdi; sessiz saate kaydırılmış hatırlatma kaydırılmış saatinden önce gitmez) şablonla
/// oluşturup gönderir. Platform kapsamlı iş transaction'ında çalışır (JobRunner); satırlar FOR UPDATE SKIP LOCKED ile
/// alınır, marka defteri <see cref="CreditLedger.LockBalanceAsync"/> ile transaction sonuna kadar kilitlenir: kontör
/// düşümü ve Sent işareti aynı commit'tedir, iki örnek aynı bakiyeyi harcayamaz.
/// Kontör: salon mesajı parça sayısı kadar düşer (bildirimler.md § Kontör); yetmezse Skipped/insufficient_credits ve
/// marka başına bir <see cref="SmsCreditsInsufficient"/> olayı. Giriş kodu (ve markasız satır) OMVILA'dan karşılanır,
/// gönderen her zaman varsayılandır. Gönderen: onaylı ad, yoksa varsayılan (OMVILA).
/// Kanal planı (bildirimler.md § Kanal planı): planı Push ile başlayan satır alıcının aktif cihazlarına gönderilir; biri
/// kabul ederse Sent/Push (kontör düşmez). Cihaz yok, push kapalı veya başarısızsa müşteri mesajı aynı çalışmada sıradaki
/// kanala geçer: WhatsApp (onaylı şablon, 1 kontör), o da gönderemezse SMS. SMS kapalıyken (T-177) WhatsApp hatası geri
/// çekilmeyle yeniden denenir, yalnız SMS'i olan mesaj Skipped/sms_disabled olur; yalnız push olan işletme satırı cihaz yoksa Skipped/no_device, geçici hatada geri çekilmeyle tekrar. Geçersiz
/// jetonlu cihaz pasifleşir.
/// Gönderim en az bir kez: commit düşerse mesaj yeniden gönderilebilir.
/// </summary>
internal sealed partial class DispatchNotifications(
    NotificationsDbContext db,
    ISmsSender sms,
    IWhatsAppSender whatsApp,
    IPushSender push,
    IEmailSender email,
    IOutbox outbox,
    IClock clock,
    IIdGenerator ids,
    IOptions<NotificationsOptions> options,
    IOptions<SmsOptions> smsOptions,
    ILogger<DispatchNotifications> logger) : IPeriodicJob
{
    public const string InsufficientCredits = UndeliveredReason.CreditsCode;

    /// <summary>SMS kapalı ve mesajı taşıyacak başka kanal yok (T-177).</summary>
    public const string SmsDisabled = "sms_disabled";

    // Kural: bildirimler.md § Kontör — WhatsApp mesajı uzunluğundan bağımsız bir kontördür (T-176).
    private const int WhatsAppCredits = 1;

    private const string RenderFailed = "render_failed";

    private const string ProviderError = "provider_error";

    private const string NoDevice = "no_device";

    /// <summary>İşletme kullanıcısı olayın push'unu gönderim anındaki tercihiyle kapatmış (sözleşme MyNotificationPreferences).</summary>
    public const string PreferenceOff = "preference_off";

    public string Key => "DispatchNotifications";

    public async Task RunAsync(CancellationToken ct)
    {
        var now = clock.GetCurrentInstant();
        var batchSize = options.Value.BatchSize;
        var due = await db.Outbox
            .FromSql($"SELECT * FROM notifications.notification_outbox WHERE status = 'Pending' AND scheduled_utc <= {now} ORDER BY scheduled_utc, id LIMIT {batchSize} FOR UPDATE SKIP LOCKED")
            .ToListAsync(ct);
        if (due.Count == 0)
        {
            return;
        }

        var brandIds = due.Where(m => m.BrandId is not null).Select(m => m.BrandId!.Value).Distinct().ToList();
        var senders = await db.SmsSenders.AsNoTracking().Where(s => brandIds.Contains(s.BrandId)).ToDictionaryAsync(s => s.BrandId, ct);
        var run = new RunState();
        await LoadPreferencesAsync(due, run, ct);

        foreach (var message in due)
        {
            await DispatchAsync(message, senders, run, now, ct);
        }

        await db.SaveChangesAsync(ct);

        foreach (var (brandId, count) in run.Skipped)
        {
            await outbox.EnqueueAsync(new SmsCreditsInsufficient(brandId, count, run.Balances[brandId]), ct);
        }

        foreach (var brandId in run.CrossedLow)
        {
            await outbox.EnqueueAsync(new SmsCreditsLow(brandId, run.Balances[brandId], PlatformDefaults.LowCreditThreshold), ct);
        }
    }

    // Sessiz saatte ertelenmiş push gönderim anındaki tercihe göre süzülür (sözleşme manageUpdateMyNotificationPreferences).
    private async Task LoadPreferencesAsync(List<NotificationMessage> due, RunState run, CancellationToken ct)
    {
        var userIds = due.Where(IsUserMessage).Select(m => m.RecipientId!.Value).Distinct().ToList();
        if (userIds.Count == 0)
        {
            return;
        }

        var preferences = await db.NotificationPreferences.AsNoTracking().Where(p => userIds.Contains(p.UserId)).ToListAsync(ct);
        foreach (var preference in preferences)
        {
            run.Preferences[(preference.BrandId, preference.UserId)] = preference;
        }
    }

    private static bool IsUserMessage(NotificationMessage message) =>
        string.Equals(message.RecipientType, Device.UserOwner, StringComparison.Ordinal) && message.RecipientId is not null && message.BrandId is not null;

    // Kural: T-150 (randevu hatırlatma e-postası): kontör düşmez; şablon kurulamazsa kalıcı hata, gönderim hatasında geri çekilmeli tekrar.
    private async Task SendEmailAsync(NotificationMessage message, Instant now, CancellationToken ct)
    {
        EmailMessage mail;
        try
        {
            var values = JsonSerializer.Deserialize<Dictionary<string, string>>(message.Payload) ?? [];
            mail = CustomerEmailTemplates.FromQueue(message.EventCode, values);
        }
        catch (Exception ex) when (ex is JsonException or KeyNotFoundException or InvalidOperationException or FormatException)
        {
            message.MarkAttemptFailed(RenderFailed, now, Backoff, options.Value.MaxAttempts, permanent: true);
            return;
        }

        try
        {
            await email.SendAsync(mail, ct);
            message.MarkSent(mail.Subject, null);
        }
        catch (Exception ex) when (ex is not OperationCanceledException)
        {
            message.MarkAttemptFailed(ProviderError, now, Backoff, options.Value.MaxAttempts);
        }
    }

    private async Task DispatchAsync(
        NotificationMessage message, Dictionary<Guid, BrandSmsSender> senders, RunState run, Instant now, CancellationToken ct)
    {
        if (message.IsEmail)
        {
            await SendEmailAsync(message, now, ct);
            return;
        }

        if (IsUserMessage(message)
            && run.Preferences.TryGetValue((message.BrandId!.Value, message.RecipientId!.Value), out var preference)
            && !StaffPushPreferences.AllowsPush(preference, message.EventCode))
        {
            message.MarkSkipped(PreferenceOff);
            return;
        }

        if (message.PushFirst)
        {
            var pushed = await TryPushAsync(message, now, ct);
            if (pushed is null || message.Status != NotificationStatus.Pending)
            {
                return;
            }

            if (!message.HasSmsFallback)
            {
                // İşletme push'u ve yalnız push olan müşteri mesajı (review.invite) SMS'e düşmez (bildirimler.md).
                if (pushed == PushSendStatus.Failed)
                {
                    message.MarkAttemptFailed(ProviderError, now, Backoff, options.Value.MaxAttempts);
                    LogFailed(logger, message.Id, message.EventCode);
                }
                else
                {
                    message.MarkSkipped(NoDevice);
                }

                return;
            }
        }

        if (message.HasWhatsApp && !await SkipsWhatsAppAsync(message, now, ct) && await TryWhatsAppAsync(message, run, now, ct))
        {
            return;
        }

        if (!smsOptions.Value.IsEnabled)
        {
            message.MarkSkipped(SmsDisabled);
            return;
        }

        await SendSmsAsync(message, senders, run, now, ct);
    }

    /// <summary>
    /// Alıcının aktif cihazlarına push. Biri kabul ederse satır Sent/Push ve null döner; aksi en iyi sonuç (Failed: en az
    /// bir geçici hata; Disabled/InvalidToken: ulaşılacak cihaz yok).
    /// </summary>
    private async Task<PushSendStatus?> TryPushAsync(NotificationMessage message, Instant now, CancellationToken ct)
    {
        string title;
        string body;
        Dictionary<string, string> values;
        try
        {
            values = JsonSerializer.Deserialize<Dictionary<string, string>>(message.Payload) ?? [];
            if (!PushTemplates.TryRender(message.EventCode, values, message.TemplateVariant, out title, out body))
            {
                return PushSendStatus.Disabled;
            }
        }
        catch (Exception exception) when (exception is InvalidOperationException or JsonException)
        {
            message.MarkAttemptFailed(RenderFailed, now, Backoff, options.Value.MaxAttempts, permanent: true);
            LogFailed(logger, message.Id, message.EventCode);
            return null;
        }

        await RecordForCustomerAsync(message, values, title, body, now, ct);

        // İşletme cihazı marka bağlamında kayıtlıdır: yalnız o markanın cihazları (kullanıcı başka markada da üye olabilir).
        var userOwner = string.Equals(message.RecipientType, Device.UserOwner, StringComparison.Ordinal);
        var devices = await db.Devices
            .Where(d => d.IsActive && d.OwnerType == message.RecipientType && d.OwnerId == message.RecipientId
                && (!userOwner || d.BrandId == message.BrandId))
            .OrderBy(d => d.Id)
            .ToListAsync(ct);
        var data = PushData(message);

        var outcome = PushSendStatus.Disabled;
        string? providerMessageId = null;
        foreach (var device in devices)
        {
            var result = await PushAsync(new PushMessage(device.PushToken, title, body, data), ct);
            switch (result.Status)
            {
                case PushSendStatus.Sent:
                    providerMessageId ??= result.ProviderMessageId;
                    break;
                case PushSendStatus.InvalidToken:
                    device.Deactivate();
                    break;
                case PushSendStatus.Failed:
                    outcome = PushSendStatus.Failed;
                    break;
                case PushSendStatus.Disabled:
                    break;
            }
        }

        if (providerMessageId is not null)
        {
            message.MarkPushed(body, providerMessageId);
            return null;
        }

        return outcome;
    }

    /// <summary>
    /// Müşteri bildirim listesi (meListNotifications; T-103): push metni olan müşteri mesajı gönderime alındığında cihazdan ve
    /// teslimden bağımsız bir kez yazılır (kimlik = outbox satırı; tekrar denemede yeniden yazılmaz). Zamanlanmış hatırlatma
    /// zamanı gelince listeye girer, iptal edilen hatırlatma hiç girmez.
    /// </summary>
    private async Task RecordForCustomerAsync(
        NotificationMessage message, Dictionary<string, string> values, string title, string body, Instant now, CancellationToken ct)
    {
        if (!string.Equals(message.RecipientType, Device.CustomerOwner, StringComparison.Ordinal)
            || message.RecipientId is not { } customerId
            || !CustomerNotificationTargets.TryGetTarget(message.EventCode, out var targetType)
            || await db.CustomerNotifications.AnyAsync(n => n.Id == message.Id, ct))
        {
            return;
        }

        var appointmentId = string.Equals(message.ReferenceType, NotificationReference.Appointment, StringComparison.Ordinal)
            && !string.Equals(targetType, CustomerNotification.BookingTarget, StringComparison.Ordinal)
                ? message.ReferenceId
                : null;
        var accessCode = string.Equals(targetType, CustomerNotification.WaitlistOfferTarget, StringComparison.Ordinal)
            ? CustomerNotificationTargets.AccessCodeFromLink(values.GetValueOrDefault(CustomerNotificationTargets.WaitlistLinkValue))
            : null;
        db.CustomerNotifications.Add(CustomerNotification.Create(
            message.Id, customerId, message.BrandId, message.EventCode, title, body, targetType, appointmentId, accessCode, now));
    }

    private static Dictionary<string, string> PushData(NotificationMessage message)
    {
        var data = new Dictionary<string, string>(StringComparer.Ordinal) { ["eventCode"] = message.EventCode, ["notificationId"] = message.Id.ToString() };
        if (message.ReferenceType is { } referenceType && message.ReferenceId is { } referenceId)
        {
            data["referenceType"] = referenceType;
            data["referenceId"] = referenceId.ToString();
        }

        return data;
    }

    private async Task<PushSendResult> PushAsync(PushMessage message, CancellationToken ct)
    {
        try
        {
            return await push.SendAsync(message, ct);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            LogProviderException(logger, exception.GetType().Name);
            return new PushSendResult(PushSendStatus.Failed, FailureReason: ProviderError);
        }
    }

    private async Task SendSmsAsync(
        NotificationMessage message, Dictionary<Guid, BrandSmsSender> senders, RunState run, Instant now, CancellationToken ct)
    {
        string body;
        try
        {
            var values = JsonSerializer.Deserialize<Dictionary<string, string>>(message.Payload) ?? [];
            body = SmsTemplates.Render(message.EventCode, values, message.TemplateVariant);
        }
        catch (Exception exception) when (exception is InvalidOperationException or JsonException)
        {
            // Bozuk satır kuyruğu tıkamaz: kalıcı hata.
            message.MarkAttemptFailed(RenderFailed, now, Backoff, options.Value.MaxAttempts, permanent: true);
            LogFailed(logger, message.Id, message.EventCode);
            return;
        }

        var sender = PayingBrand(message) is { } brandId
            ? BrandSmsSender.EffectiveName(senders.GetValueOrDefault(brandId), smsOptions.Value.DefaultSender)
            : smsOptions.Value.DefaultSender;
        var measure = SmsEncoding.Measure(body);
        if (await ReserveAsync(message, measure.Segments, run, ct) is not { } reserved)
        {
            return;
        }

        var result = await SendAsync(new SmsMessage(message.RecipientPhone!, sender, body, measure.Encoding == SmsEncodingKind.Ucs2), ct);
        if (!result.Succeeded)
        {
            message.MarkAttemptFailed(result.FailureReason ?? ProviderError, now, Backoff, options.Value.MaxAttempts, result.IsPermanent);
            LogFailed(logger, message.Id, message.EventCode);
            return;
        }

        Charge(message, reserved, run, now);
        message.MarkSent(body, result.ProviderMessageId, reserved);
    }

    /// <summary>
    /// WhatsApp adımı (bildirimler.md § Kanal planı; T-176, T-177): onaylı şablonla gönderir. Sonuçlandıysa (gönderildi, kontör
    /// yetmedi veya SMS kapalıyken hata) true; şablon veya kanal yoksa ya da gönderilemeyip SMS açıksa false, SMS denenir.
    /// </summary>
    private async Task<bool> TryWhatsAppAsync(NotificationMessage message, RunState run, Instant now, CancellationToken ct)
    {
        WhatsAppMessage? rendered;
        try
        {
            var values = JsonSerializer.Deserialize<Dictionary<string, string>>(message.Payload) ?? [];
            rendered = WhatsAppTemplates.TryRender(message.EventCode, values, message.TemplateVariant, message.RecipientPhone!);
        }
        catch (JsonException)
        {
            return false;
        }

        if (rendered is null)
        {
            return false;
        }

        if (await ReserveAsync(message, WhatsAppCredits, run, ct) is not { } reserved)
        {
            return true;
        }

        var result = await SendWhatsAppAsync(rendered, ct);
        if (result.Status == WhatsAppSendStatus.Accepted)
        {
            Charge(message, reserved, run, now);
            message.MarkSentByWhatsApp(rendered.Body, result.ProviderMessageId, reserved);
            return true;
        }

        // Kural: sağlayıcının dakikalık istek sınırı (T-177) — sınıra takılan mesaj SMS'e düşmez, bir pencere sonra WhatsApp'tan
        // yeniden denenir. Doğrulama kodu beklemez: SMS açıksa aynı çalışmada SMS'ten gider.
        if (result.Status == WhatsAppSendStatus.Throttled && !(IsOneTimeCode(message) && smsOptions.Value.IsEnabled))
        {
            message.Postpone(now + WhatsAppRequestBudget.Window);
            return true;
        }

        if (result.Status is WhatsAppSendStatus.Disabled or WhatsAppSendStatus.Throttled || smsOptions.Value.IsEnabled)
        {
            return false;
        }

        message.MarkAttemptFailed(
            result.FailureReason ?? ProviderError, now, Backoff, options.Value.MaxAttempts, permanent: result.Status == WhatsAppSendStatus.Rejected);
        LogFailed(logger, message.Id, message.EventCode);
        return true;
    }

    /// <summary>
    /// Kural: bildirimler.md § Kanal planı — doğrulama kodu WhatsApp'tan teslim edilemezse SMS'e düşmez (kişi yeni kod ister);
    /// SMS açıkken o kişinin <see cref="PlatformDefaults.OtpSmsAfterUndeliveredWhatsAppHours"/> içindeki sonraki kodu WhatsApp
    /// denenmeden SMS'ten gider (T-176 (10), T-177). Aksi hâlde WhatsApp'ı olmayan kişi, SMS açık olsa da kod alamazdı.
    /// </summary>
    private async Task<bool> SkipsWhatsAppAsync(NotificationMessage message, Instant now, CancellationToken ct)
    {
        if (!smsOptions.Value.IsEnabled
            || !string.Equals(message.EventCode, NotificationEvents.OtpCode, StringComparison.Ordinal)
            || message.RecipientPhone is not { } phone)
        {
            return false;
        }

        var from = now - Duration.FromHours(PlatformDefaults.OtpSmsAfterUndeliveredWhatsAppHours);
        return await db.Outbox.AsNoTracking().AnyAsync(
            m => m.EventCode == NotificationEvents.OtpCode && m.RecipientPhone == phone && m.CreatedUtc >= from && m.Id != message.Id
                && m.Status == NotificationStatus.Failed && m.FailureReason != null
                && m.FailureReason.StartsWith(WhatsAppDelivery.UndeliveredReason),
            ct);
    }

    private static bool IsOneTimeCode(NotificationMessage message) =>
        string.Equals(message.EventCode, NotificationEvents.OtpCode, StringComparison.Ordinal);

    // Kural: bildirimler.md § Kontör — doğrulama kodu salonun değil OMVILA'nın hesabından.
    private static Guid? PayingBrand(NotificationMessage message) => IsOneTimeCode(message) ? null : message.BrandId;

    /// <summary>
    /// Marka defterini kilitler ve bakiyeyi denetler; düşülecek kontörü döner (platform mesajında 0). Yetmezse mesajı atlar ve
    /// null döner.
    /// </summary>
    private async Task<int?> ReserveAsync(NotificationMessage message, int credits, RunState run, CancellationToken ct)
    {
        if (PayingBrand(message) is not { } brandId)
        {
            return 0;
        }

        if (!run.Balances.TryGetValue(brandId, out var balance))
        {
            balance = await CreditLedger.LockBalanceAsync(db, brandId, ct);
            run.Balances[brandId] = balance;
        }

        // Kural: alan-modeli.md § CreditTransaction — bakiye negatif olamaz; yetersizse gönderilmez.
        if (balance >= credits)
        {
            return credits;
        }

        message.MarkSkipped(InsufficientCredits);
        run.Skipped[brandId] = run.Skipped.GetValueOrDefault(brandId) + 1;
        return null;
    }

    private void Charge(NotificationMessage message, int credits, RunState run, Instant now)
    {
        if (PayingBrand(message) is not { } brandId)
        {
            return;
        }

        var balance = run.Balances[brandId];
        db.CreditTransactions.Add(CreditTransaction.Consume(ids.New(), brandId, credits, balance, message.Id, now));
        var after = balance - credits;
        run.Balances[brandId] = after;
        if (balance >= PlatformDefaults.LowCreditThreshold && after < PlatformDefaults.LowCreditThreshold)
        {
            run.CrossedLow.Add(brandId);
        }
    }

    private async Task<WhatsAppSendResult> SendWhatsAppAsync(WhatsAppMessage message, CancellationToken ct)
    {
        try
        {
            return await whatsApp.SendAsync(message, ct);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            LogProviderException(logger, exception.GetType().Name);
            return new WhatsAppSendResult(WhatsAppSendStatus.Failed, FailureReason: ProviderError);
        }
    }

    private async Task<SmsSendResult> SendAsync(SmsMessage message, CancellationToken ct)
    {
        try
        {
            return await sms.SendAsync(message, ct);
        }
        catch (Exception exception) when (exception is not OperationCanceledException)
        {
            // Sağlayıcıya ulaşılamadı (ağ, zaman aşımı): geçici hata, geri çekilmeyle yeniden denenir.
            LogProviderException(logger, exception.GetType().Name);
            return new SmsSendResult(Succeeded: false, ProviderMessageId: null, FailureReason: ProviderError);
        }
    }

    private Duration Backoff(int failedAttempts) =>
        RetryBackoff.Delay(
            failedAttempts,
            Duration.FromSeconds(options.Value.RetryBaseDelaySeconds),
            Duration.FromSeconds(options.Value.RetryMaxDelaySeconds));

    [LoggerMessage(Level = LogLevel.Warning, Message = "Notification {NotificationId} ({EventCode}) failed to send")]
    private static partial void LogFailed(ILogger logger, Guid notificationId, string eventCode);

    [LoggerMessage(Level = LogLevel.Warning, Message = "Notification provider call threw {ExceptionType}")]
    private static partial void LogProviderException(ILogger logger, string exceptionType);

    /// <summary>Bir çalışmanın marka bazlı durumu: kilitlenmiş bakiyeler, atlanan sayılar, eşiği geçen markalar.</summary>
    private sealed class RunState
    {
        public Dictionary<Guid, int> Balances { get; } = [];

        public Dictionary<Guid, int> Skipped { get; } = [];

        public HashSet<Guid> CrossedLow { get; } = [];

        public Dictionary<(Guid BrandId, Guid UserId), NotificationPreference> Preferences { get; } = [];
    }
}
