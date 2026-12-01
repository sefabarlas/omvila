using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// Müşteriye salon adına giden randevu e-postaları (bildirimler.md appointment.*.email; tasarım EpostaOnay ve brif D1–D3; T-149).
/// Gönderen adı salonun adıdır; altbilgi "OMVILA, {salon} adına" ve kampanya olmadığı. SMS ve push'un yerine geçmez, onlara eklenir.
/// Müşteriye "reddedildi" yazılmaz.
/// </summary>
internal static class CustomerEmailTemplates
{
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    // Kural: bildirimler.md appointment.confirmed.email; tasarım EpostaOnay (B1)
    public static EmailMessage Confirmed(string to, CustomerAppointmentEmail a)
    {
        ArgumentNullException.ThrowIfNull(a);
        var staff = Staff(a);
        var builder = Start(a, "Randevunuz onaylandı", $"{Services(a)}{(staff is null ? string.Empty : $", {staff} ile")}.")
            .Summary(EmailTone.Marka, "Randevunuz onaylandı", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph(staff is null ? $"Merhaba {a.CustomerFirstName}, randevunuz hazır." : $"Merhaba {a.CustomerFirstName}, randevunuz hazır. Sizi {staff} karşılayacak.");
        Details(builder, a);
        Links(builder, a);
        return Finish(builder, to, a, $"Randevunuz onaylandı · {Short(a.Start)}", NotificationEvents.AppointmentConfirmedEmail);
    }

    // Kural: brif D1 (talep alındı; onay bekliyor); tasarım EpostaD1Talep
    public static EmailMessage Requested(string to, CustomerAppointmentEmail a, string? depositAwaiting)
    {
        ArgumentNullException.ThrowIfNull(a);
        var builder = Start(a, "Talebiniz alındı", "Salon onayladığında haber vereceğiz.")
            .Summary(EmailTone.Notr, "Onay bekliyor", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph($"Merhaba {a.CustomerFirstName}, talebiniz salona iletildi. Salon onayladığında size haber vereceğiz.");
        Details(builder, a);
        if (depositAwaiting is not null)
        {
            builder.Row("Kapora", $"Kapora bekleniyor · {depositAwaiting}").Note("Kapora için havale bilgisi SMS ile gönderildi.");
        }

        if (a.ManageUrl is { } manage)
        {
            builder.Button("Talebi görüntüle", manage);
        }

        return Finish(builder, to, a, $"Talebiniz alındı · {Short(a.Start)}", NotificationEvents.AppointmentRequestedEmail);
    }

    // Kural: brif D2 (saat değişti; durum-makinesi.md A14); tasarım EpostaD2SaatDegisti
    public static EmailMessage Rescheduled(string to, CustomerAppointmentEmail a, LocalDateTime previous, bool changedBySalon)
    {
        ArgumentNullException.ThrowIfNull(a);
        var staff = Staff(a);
        var builder = Start(a, "Randevunuzun saati değişti", staff is null ? $"Yeni saat {Time(a.Start)}." : $"Yeni saat {Time(a.Start)}. Sizi {staff} karşılayacak.")
            .Summary(EmailTone.Marka, "Yeni saat", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph(changedBySalon
                ? $"Merhaba {a.CustomerFirstName}, {a.BrandName} randevunuzun saatini değiştirdi."
                : $"Merhaba {a.CustomerFirstName}, randevunuzun saati değişti.")
            .Row("Eski saat", $"{LongDate(previous.Date)} · {Time(previous)}");
        Details(builder, a);
        if (a.ManageUrl is { } manage)
        {
            builder.Button("Randevuyu görüntüle", manage);
        }

        builder.Note("Yeni saat size uymuyorsa randevuyu görüntüleyip değiştirebilir ya da iptal edebilirsiniz.");
        return Finish(builder, to, a, $"Randevunuzun saati değişti · {Short(a.Start)}", NotificationEvents.AppointmentRescheduledEmail);
    }

    // Kural: brif D3 (iptal; salon iptali, onaylanmayan ve süresi dolan talep aynı dil: "iptal edildi"); tasarım EpostaD3Iptal
    public static EmailMessage Cancelled(string to, CustomerAppointmentEmail a, bool depositReceived)
    {
        ArgumentNullException.ThrowIfNull(a);
        var builder = Start(a, "Randevunuz iptal edildi", $"{Services(a)} randevunuz iptal edildi. Başka bir saat seçebilirsiniz.")
            .Summary(EmailTone.Notr, "İptal edildi", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph($"Merhaba {a.CustomerFirstName}, randevunuz iptal edildi. Size uyan başka bir saati rezervasyon sayfasından seçebilirsiniz.");
        Details(builder, a);
        if (depositReceived)
        {
            builder.Note("Kapora iadesi için salon sizinle iletişime geçecek.");
        }

        builder.Button("Başka bir saat seç", a.BookingUrl);
        return Finish(builder, to, a, $"Randevunuz iptal edildi · {Short(a.Start)}", NotificationEvents.AppointmentCancelledEmail);
    }

    private static EmailBuilder Start(CustomerAppointmentEmail a, string heading, string preview) =>
        new EmailBuilder(heading, preview).ForBrand(a.BrandName, a.AddressLine);

    private static void Details(EmailBuilder builder, CustomerAppointmentEmail a)
    {
        builder.Row("Hizmet", Services(a));
        if (Staff(a) is { } staff)
        {
            builder.Row("Personel", staff);
        }

        builder.Row("Adres", a.AddressLine);
    }

    private static void Links(EmailBuilder builder, CustomerAppointmentEmail a)
    {
        if (a.ManageUrl is { } manage)
        {
            builder.Button("Randevuyu görüntüle", manage);
        }

        if (a.DirectionsUrl is { } directions)
        {
            builder.Button("Yol tarifi", directions, primary: a.ManageUrl is null);
        }
    }

    private static EmailMessage Finish(EmailBuilder builder, string to, CustomerAppointmentEmail a, string subject, string eventCode) =>
        builder.Build(
            to, subject, eventCode,
            $"Bu e-postayı OMVILA, {a.BrandName} adına gönderdi. {a.BrandName} · {a.AddressLine}. Kampanya e-postası değildir; randevunuzla ilgili bilgilendirmedir.",
            a.BrandName);

    private static string Services(CustomerAppointmentEmail a) => string.Join(", ", a.ServiceNames);

    private static string? Staff(CustomerAppointmentEmail a) => a.StaffNames.Count == 0 ? null : string.Join(", ", a.StaffNames);

    private static string Time(LocalDateTime at) => SmsFormat.Time(at.TimeOfDay);

    private static string Short(LocalDateTime at) => $"{SmsFormat.Date(at.Date)} {Time(at)}";

    private static string LongDate(LocalDate date) => date.ToString("dddd, d MMMM yyyy", Turkish);
}
