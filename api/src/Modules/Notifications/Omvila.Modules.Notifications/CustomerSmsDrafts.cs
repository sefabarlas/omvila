using NodaTime;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Notifications.IntegrationEventHandlers;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications;

/// <summary>
/// Müşteri kartı "SMS gönder" metinleri (T-140; bildirimler.md § Elle gönderilen SMS'ler). Hatırlatma (appointment.reminder çeşit
/// manual) ve bağlantı (appointment.link) yalnız SMS'tir (push metni yok) ve sessiz saatte 08:00'e kayar (QuietHours); kapora
/// hatırlatması deposit.awaiting metnidir ve Scheduling'in "Hatırlat" akışıyla gider (burada yalnız önizlenir). Randevu durumu
/// ve yetki çağıranda denetlenir; burada metnin yazılabilirliği (müşteri, bağlantı, aktif hesap) denetlenir. Telefon ve metin
/// günlüğe yazılmaz.
/// </summary>
internal sealed class CustomerSmsDrafts(AppointmentSms sms, DepositSms depositSms, IClock clock) : ICustomerSmsDrafts
{
    public async Task<CustomerSmsDraft?> DraftAsync(Guid brandId, Guid appointmentId, CustomerSmsKind kind, CancellationToken ct) =>
        (await PrepareAsync(brandId, appointmentId, kind, ct))?.Draft;

    public async Task<CustomerSmsDraft?> EnqueueAsync(Guid brandId, Guid appointmentId, CustomerSmsKind kind, CancellationToken ct)
    {
        if (kind == CustomerSmsKind.DepositReminder)
        {
            throw new ArgumentException("Kapora hatırlatması AppointmentDepositReminded akışıyla gider.", nameof(kind));
        }

        if (await PrepareAsync(brandId, appointmentId, kind, ct) is not { } prepared)
        {
            return null;
        }

        await sms.EnqueueAsync(
            prepared.Context, prepared.EventCode, prepared.Values, ct, prepared.Draft.DeferredUntilUtc, prepared.Variant);
        return prepared.Draft;
    }

    // Kural: bildirimler.md § Sessiz saatler (müşteri hatırlatması 08:00'e kayar; kapora kaydırılmaz) ve § SMS (≤ 155 = 1 kontör)
    private async Task<Prepared?> PrepareAsync(Guid brandId, Guid appointmentId, CustomerSmsKind kind, CancellationToken ct)
    {
        var context = await sms.LoadAsync(brandId, appointmentId, ct);
        if (context is null || !AppointmentSms.CanText(context))
        {
            return null;
        }

        if (kind == CustomerSmsKind.DepositReminder)
        {
            if (context.Appointment.Deposit is not { } deposit
                || await depositSms.AwaitingValuesAsync(context, deposit, maskIban: false, ct) is not { } real
                || await depositSms.AwaitingValuesAsync(context, deposit, maskIban: true, ct) is not { } masked)
            {
                return null;
            }

            var credits = SmsEncoding.Measure(SmsTemplates.Render(NotificationEvents.DepositAwaiting, real)).Segments;
            var preview = SmsTemplates.Render(NotificationEvents.DepositAwaiting, masked);
            return new Prepared(context, NotificationEvents.DepositAwaiting, null, real, new CustomerSmsDraft(preview, credits, null));
        }

        if (sms.ManageLink(context) is not { } link)
        {
            return null;
        }

        var now = clock.GetCurrentInstant();
        var start = context.Appointment.StartUtc;
        var sendAt = QuietHours.Defer(now, context.Zone);
        if (sendAt >= start)
        {
            return null;
        }

        var values = new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["salon"] = context.Branch.BrandName,
            ["tarih"] = AppointmentSms.Date(context, start),
            ["saat"] = AppointmentSms.Time(context, start),
            ["bağlantı"] = link,
        };
        var (eventCode, variant) = kind == CustomerSmsKind.AppointmentReminder
            ? (NotificationEvents.AppointmentReminder, SmsTemplates.ManualVariant)
            : (NotificationEvents.AppointmentLink, (string?)null);
        var text = SmsTemplates.Render(eventCode, values, variant);
        var draft = new CustomerSmsDraft(text, SmsEncoding.Measure(text).Segments, sendAt > now ? sendAt : null);
        return new Prepared(context, eventCode, variant, values, draft);
    }

    private sealed record Prepared(
        AppointmentSmsContext Context, string EventCode, string? Variant, IReadOnlyDictionary<string, string> Values, CustomerSmsDraft Draft);
}
