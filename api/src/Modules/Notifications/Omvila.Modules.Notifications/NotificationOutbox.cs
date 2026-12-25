using System.Text.Json;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using NodaTime;
using Omvila.Infrastructure.Security;
using Omvila.Infrastructure.Sms;
using Omvila.Infrastructure.WhatsApp;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Domain;
using Omvila.Modules.Notifications.Infrastructure;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications;

internal sealed class NotificationOutbox(
    NotificationsDbContext db,
    IClock clock,
    IIdGenerator ids,
    IOptions<WhatsAppOptions> whatsApp,
    IOptions<SmsOptions> sms,
    IMessageChannelPreferences channelPreferences,
    ITenantQueries tenants,
    IBrandSuspensionGate suspension) : INotificationOutbox
{
    public async Task EnqueueSmsAsync(SmsNotification notification, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(notification);
        if (!PhoneNumber.TryParse(notification.PhoneE164, out var phone))
        {
            throw new DomainException("Bildirim alıcısı geçerli bir telefon değil.");
        }

        // Şablon ve değişkenler kuyruğa yazarken denetlenir: eksik değişken gönderimde değil burada patlar.
        _ = SmsTemplates.Render(notification.EventCode, notification.Values, notification.Variant);

        // Kural: bildirimler.md review.invite — yalnız push; SMS ve WhatsApp açık olsa da denenmez. Uygulama hesabı yoksa satır yazılmaz.
        var pushCustomer = PushCustomer(notification);
        var pushOnly = PushOnlyEvents.Contains(notification.EventCode);
        if (pushOnly && pushCustomer is null)
        {
            return;
        }

        db.Outbox.Add(NotificationMessage.ForPhone(
            ids.New(),
            notification.BrandId,
            notification.EventCode,
            phone.E164,
            JsonSerializer.Serialize(notification.Values),
            clock.GetCurrentInstant(),
            notification.ScheduledUtc,
            notification.Reference?.Type,
            notification.Reference?.Id,
            notification.Variant,
            pushCustomer,
            !pushOnly && whatsApp.Value.IsEnabled && WhatsAppTemplates.Has(notification.EventCode, notification.Variant)
                && !await PrefersSmsAsync(notification, phone.E164, ct),
            pushOnly));
        await db.SaveChangesAsync(ct);
    }

    public async Task EnqueueEmailAsync(EmailNotification notification, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(notification);
        db.Outbox.Add(NotificationMessage.ForEmail(
            ids.New(),
            notification.BrandId,
            notification.EventCode,
            JsonSerializer.Serialize(notification.Values),
            clock.GetCurrentInstant(),
            notification.ScheduledUtc,
            notification.Reference.Type,
            notification.Reference.Id));
        await db.SaveChangesAsync(ct);
    }

    public async Task EnqueueStaffPushAsync(StaffPushNotification notification, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(notification);
        if (!PushTemplates.TryRender(notification.EventCode, notification.Values, notification.Variant, out _, out _))
        {
            throw new InvalidOperationException($"Push şablonu yok: {notification.EventCode} {notification.Variant}");
        }

        // Kural: durum-makinesi.md § 10 Sistem işleri (askıda personel ve sahip push'u gitmez; panel kaydı çağıranda yazılır)
        if (await suspension.IsSuspendedAsync(notification.BrandId, ct))
        {
            return;
        }

        var zone = DateTimeZoneProviders.Tzdb.GetZoneOrNull(notification.TimeZoneId) ?? DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];
        var now = clock.GetCurrentInstant();
        var userIds = notification.UserIds.Distinct().ToList();
        var preferences = await db.NotificationPreferences.AsNoTracking()
            .Where(p => p.BrandId == notification.BrandId && userIds.Contains(p.UserId))
            .ToDictionaryAsync(p => p.UserId, ct);
        var payload = JsonSerializer.Serialize(notification.Values);
        foreach (var userId in userIds)
        {
            // Kural: sözleşme MyNotificationPreferences — kapalı anahtarın olayı push olarak gitmez (panel kaydı çağıranda).
            var preference = preferences.GetValueOrDefault(userId) ?? NotificationPreference.Defaults(notification.BrandId, userId);
            if (!StaffPushPreferences.AllowsPush(preference, notification.EventCode))
            {
                continue;
            }

            // Kural: bildirimler.md § Sessiz saatler — işletme push'u sessiz saatte gönderilmez, sabaha ertelenir (kullanıcı kapatabilir).
            var scheduled = preference.QuietHoursEnabled ? QuietHours.Defer(now, zone) : now;
            if (notification.NotAfterUtc is { } notAfter && scheduled >= notAfter)
            {
                continue;
            }

            db.Outbox.Add(NotificationMessage.ForUser(
                ids.New(), notification.BrandId, notification.EventCode, userId, payload, now, scheduled,
                notification.Reference?.Type, notification.Reference?.Id, notification.Variant));
        }

        await db.SaveChangesAsync(ct);
    }

    // Kural: bildirimler.md § Kanal planı — push metni olan müşteri mesajı push ile başlar; giriş kodu ve kapora mesajları
    // (deposit.*: IBAN ve tutar içerir, V3) push'suz gider.
    /// <summary>
    /// Müşteri SMS'i seçtiyse veya salon WhatsApp anahtarını kapattıysa WhatsApp denenmez (KARAR-GUNLUGU K3 ve ek): istekteki seçim
    /// (doğrulama kodu), salon mesajında markanın anahtarı ve markadaki son kanal tercihi. SMS kapalıyken ikisi de yok sayılır: WhatsApp
    /// tek kanaldır.
    /// </summary>
    private async Task<bool> PrefersSmsAsync(SmsNotification notification, string phoneE164, CancellationToken ct) =>
        sms.Value.IsEnabled
        && (notification.PreferSms
            || (notification.BrandId is { } brandId
                && (!await tenants.AllowsCustomerWhatsAppAsync(brandId, ct) || await channelPreferences.PrefersSmsAsync(brandId, phoneE164, ct))));

    private static Guid? PushCustomer(SmsNotification notification) =>
        notification.CustomerId is { } customerId
        && !string.Equals(notification.EventCode, NotificationEvents.OtpCode, StringComparison.Ordinal)
        && !notification.EventCode.StartsWith(DepositEventPrefix, StringComparison.Ordinal)
        && PushTemplates.Has(notification.EventCode, notification.Variant)
            ? customerId
            : null;

    private const string DepositEventPrefix = "deposit.";

    // Yalnız push ile giden müşteri olayları (ürün sahibi kararı, 15.12.2026: değerlendirme daveti SMS'e ve WhatsApp'a düşmez).
    private static readonly HashSet<string> PushOnlyEvents = new(StringComparer.Ordinal) { NotificationEvents.ReviewInvite };

    public Task<int> CancelPendingAsync(string eventCode, NotificationReference reference, CancellationToken ct)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(eventCode);
        ArgumentNullException.ThrowIfNull(reference);
        return db.Outbox
            .Where(m => m.Status == NotificationStatus.Pending && m.EventCode == eventCode
                && m.ReferenceType == reference.Type && m.ReferenceId == reference.Id)
            .ExecuteUpdateAsync(set => set.SetProperty(m => m.Status, NotificationStatus.Cancelled), ct);
    }
}
