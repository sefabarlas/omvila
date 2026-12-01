using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Persistence;
using Omvila.Modules.Customers.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.Templates;
using Omvila.Modules.Scheduling.Contracts;
using Omvila.Modules.Tenancy.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.IntegrationEventHandlers;

/// <summary>
/// Randevu SMS'lerinin ortak işleri (bildirimler.md § Müşteri olayları): kiracı bağlamı, değişkenler (salon adı, şube
/// saat diliminde tarih/saat, /r/ bağlantısı), müşterinin "Randevu bilgilendirme SMS'leri" tercihi ve hatırlatma planı.
/// Telefon yalnız outbox satırına yazılır; günlüğe yazılmaz.
/// </summary>
internal sealed class AppointmentSms(
    IDbSession session,
    IAppointmentQueries appointments,
    IPublicBookingQueries booking,
    ICustomerDirectory customers,
    ITenantQueries tenants,
    INotificationOutbox outbox,
    IClock clock)
{
    /// <summary>İşleyici kendi transaction'ında çalışır; kiracı bağlamı olaydaki markadan kurulur.</summary>
    public Task EnterBrandAsync(Guid brandId, CancellationToken ct) => session.SetTenantAsync(TenantScope.ForBrand(brandId), ct);

    /// <summary>Randevu, şube veya marka bulunamazsa null (silinmiş / başka marka): bildirim yazılmaz.</summary>
    public async Task<AppointmentSmsContext?> LoadAsync(Guid brandId, Guid appointmentId, CancellationToken ct)
    {
        await EnterBrandAsync(brandId, ct);
        var appointment = await appointments.GetNotificationInfoAsync(brandId, appointmentId, ct);
        if (appointment is null)
        {
            return null;
        }

        var branch = await booking.GetBranchCardAsync(brandId, appointment.BranchId, ct);
        if (branch is null)
        {
            return null;
        }

        var cards = await customers.GetDisplayInfoAsync(brandId, [appointment.BrandCustomerId], ct);
        var zone = DateTimeZoneProviders.Tzdb.GetZoneOrNull(branch.TimeZoneId) ?? DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId];
        return new AppointmentSmsContext(brandId, appointment, branch, cards.GetValueOrDefault(appointment.BrandCustomerId), zone);
    }

    /// <summary>
    /// Müşteriye SMS yazılabilir mi: kart var, "Randevu bilgilendirme SMS'leri gönderilsin" açık (T-46 (3)), numara
    /// anonimleştirilmemiş ve geçerli.
    /// </summary>
    public static bool CanText(AppointmentSmsContext context) =>
        context.Customer is { AppointmentSmsEnabled: true, PhoneMasked: not null } customer
        && PhoneNumber.TryParse(customer.PhoneE164, out _);

    /// <summary>
    /// Müşteri mesajını yazar. Müşterinin global kaydı her zaman verilir (T-66 (5), T-103): olayın push metni varsa plan
    /// [Push, Sms] olur ve uygulamada aktif cihaz varsa push gider, yoksa SMS; kapora mesajları ve push metni olmayanlar yalnız
    /// SMS kalır (NotificationOutbox).
    /// </summary>
    public Task EnqueueAsync(
        AppointmentSmsContext context,
        string eventCode,
        IReadOnlyDictionary<string, string> values,
        CancellationToken ct,
        Instant? scheduledUtc = null,
        string? variant = null,
        Guid? customerId = null) =>
        outbox.EnqueueSmsAsync(
            new SmsNotification(
                eventCode,
                context.Customer!.PhoneE164!,
                values,
                context.BrandId,
                NotificationReference.ForAppointment(context.Appointment.AppointmentId),
                scheduledUtc,
                variant,
                customerId ?? context.Customer!.CustomerId),
            ct);

    /// <summary>"Değişiklik ve iptal" bağlantısı (/r/{kod}); kod yoksa null.</summary>
    public string? ManageLink(AppointmentSmsContext context) =>
        context.Appointment.ManageAccessCode is { } code ? SmsFormat.Link(booking.AppointmentPageUrl(code)) : null;

    /// <summary>Rezervasyon sayfası bağlantısı (iptal mesajında "Başka bir saat seçin").</summary>
    public string BookingLink(AppointmentSmsContext context) => SmsFormat.Link(booking.BookingPageUrl(context.Branch.BrandSlug));

    /// <summary>Müşteri randevu e-postasının ortak verisi (T-149, T-150).</summary>
    public CustomerAppointmentEmail EmailData(AppointmentSmsContext context)
    {
        var branch = context.Branch;
        var appointment = context.Appointment;
        var firstName = context.Customer?.FullName.Split(' ', StringSplitOptions.RemoveEmptyEntries).FirstOrDefault() ?? string.Empty;
        var directions = branch is { Latitude: { } lat, Longitude: { } lon }
            ? new Uri(string.Create(CultureInfo.InvariantCulture, $"https://www.google.com/maps/search/?api=1&query={lat},{lon}"))
            : null;
        return new CustomerAppointmentEmail(
            branch.BrandName,
            string.IsNullOrWhiteSpace(branch.District) ? branch.AddressLine : $"{branch.AddressLine}, {branch.District}",
            firstName,
            appointment.StartUtc.InZone(context.Zone).LocalDateTime,
            appointment.ServiceNames,
            appointment.StaffNames,
            appointment.ManageAccessCode is { } code ? booking.AppointmentPageUrl(code) : null,
            directions,
            booking.BookingPageUrl(branch.BrandSlug));
    }

    public static string Date(AppointmentSmsContext context, Instant at) => SmsFormat.Date(at.InZone(context.Zone).Date);

    public static string Time(AppointmentSmsContext context, Instant at) => SmsFormat.Time(at.InZone(context.Zone).TimeOfDay);

    /// <summary>
    /// ScheduleReminders (durum-makinesi.md § Sistem işleri): önce randevunun bekleyen hatırlatmaları düşer, sonra güncel
    /// başlangıca göre yeniden planlanır (olay tekrar veya sırasız işlense de tek takım hatırlatma kalır). Yalnız onaylı
    /// randevuda ve müşteriye SMS yazılabiliyorsa; hatırlatma işlem mesajıdır (H-01), salt okunur abonelikte de gider
    /// (durum-makinesi.md § 8).
    /// </summary>
    public async Task RescheduleRemindersAsync(AppointmentSmsContext context, CancellationToken ct)
    {
        await CancelRemindersAsync(context.Appointment.AppointmentId, ct);
        if (!context.IsConfirmed)
        {
            return;
        }

        // Kural: sureler-ve-ayarlar.md ReminderOffsetsMinutes — markanın bildirim ayarı (kanonik uç notification-settings, T-62 (4)).
        var offsets = (await tenants.GetNotificationSettingsAsync(context.BrandId, ct))?.ReminderOffsetsMinutes ?? [];
        var start = context.Appointment.StartUtc;
        var planned = ReminderPlanner.Plan(start, clock.GetCurrentInstant(), context.Zone, offsets);
        await PlanReminderEmailAsync(context, planned, ct);
        if (!CanText(context) || ManageLink(context) is not { } link)
        {
            return;
        }

        foreach (var reminder in planned)
        {
            var values = new Dictionary<string, string>(StringComparer.Ordinal)
            {
                ["saat"] = Time(context, start),
                ["salon"] = context.Branch.BrandName,
                ["bağlantı"] = link,
            };
            await EnqueueAsync(context, NotificationEvents.AppointmentReminder, values, ct, reminder.ScheduledUtc, reminder.Variant);
        }
    }

    /// <summary>
    /// Talep iptal edildi (A4 red, A5 süre dolumu): bekleyen hatırlatmalar düşer, müşteriye "talep iptal edildi" metni ve
    /// rezervasyon sayfası bağlantısı yazılır. Tarih ve saat iptal edilen talebinkidir.
    /// </summary>
    public async Task NotifyRequestCancelledAsync(Guid brandId, Guid appointmentId, Instant startUtc, string eventCode, CancellationToken ct)
    {
        var context = await LoadAsync(brandId, appointmentId, ct);
        await CancelRemindersAsync(appointmentId, ct);
        if (context is null || !CanText(context))
        {
            return;
        }

        var values = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["salon"] = context.Branch.BrandName,
            ["tarih"] = Date(context, startUtc),
            ["saat"] = Time(context, startUtc),
            ["rezervasyon bağlantısı"] = BookingLink(context),
        };
        await EnqueueAsync(context, eventCode, values, ct);
    }

    /// <summary>"Değerlendirme bağlantısı" (/d/{kod}; review.invite).</summary>
    public string ReviewLink(string accessCode) => SmsFormat.Link(booking.ReviewPageUrl(accessCode));

    /// <summary>
    /// Randevu iptal edildi (A6, A7, A12): bekleyen hatırlatmalar ve değerlendirme daveti düşer (bildirimler.md § İptal). Kiracı
    /// bağlamı kurulmuş olmalı.
    /// </summary>
    public async Task CancelPendingOnCancellationAsync(Guid appointmentId, CancellationToken ct)
    {
        await CancelRemindersAsync(appointmentId, ct);
        await outbox.CancelPendingAsync(NotificationEvents.ReviewInvite, NotificationReference.ForAppointment(appointmentId), ct);
    }

    /// <summary>
    /// Randevunun bekleyen hatırlatmalarını düşürür (bildirimler.md § İptal); müşteri kartından elle yazılıp sessiz saat nedeniyle
    /// bekleyen bağlantı SMS'i (appointment.link, T-140) de düşer. Kiracı bağlamı kurulmuş olmalı.
    /// </summary>
    public async Task<int> CancelRemindersAsync(Guid appointmentId, CancellationToken ct)
    {
        var reference = NotificationReference.ForAppointment(appointmentId);
        return await outbox.CancelPendingAsync(NotificationEvents.AppointmentReminder, reference, ct)
            + await outbox.CancelPendingAsync(NotificationEvents.AppointmentReminderEmail, reference, ct)
            + await outbox.CancelPendingAsync(NotificationEvents.AppointmentLink, reference, ct);
    }

    // Kural: brif D4 (T-150): müşterinin e-postası varsa bir gün önceki hatırlatmayla ("Yarın", varyantsız) aynı anda e-posta;
    // SMS tercihi ve telefon e-postayı etkilemez. Aynı gün hatırlatması e-posta almaz.
    private async Task PlanReminderEmailAsync(AppointmentSmsContext context, IReadOnlyList<PlannedReminder> planned, CancellationToken ct)
    {
        if (planned.FirstOrDefault(r => r.Variant is null) is not { } dayBefore
            || await customers.GetAppointmentEmailAsync(context.BrandId, context.Appointment.BrandCustomerId, ct) is not { Length: > 0 } to)
        {
            return;
        }

        await outbox.EnqueueEmailAsync(
            new EmailNotification(
                NotificationEvents.AppointmentReminderEmail, context.BrandId, CustomerEmailTemplates.ToQueue(to, EmailData(context)),
                dayBefore.ScheduledUtc, NotificationReference.ForAppointment(context.Appointment.AppointmentId)),
            ct);
    }
}
