using System.Globalization;
using NodaTime;
using NodaTime.Text;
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
        var builder = Start(a, "Talebiniz alındı", "İşletme onayladığında haber vereceğiz.")
            .Summary(EmailTone.Notr, "Onay bekliyor", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph($"Merhaba {a.CustomerFirstName}, talebiniz işletmeye iletildi. İşletme onayladığında size haber vereceğiz.");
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
            builder.Note("Kapora iadesi için işletme sizinle iletişime geçecek.");
        }

        builder.Button("Başka bir saat seç", a.BookingUrl);
        return Finish(builder, to, a, $"Randevunuz iptal edildi · {Short(a.Start)}", NotificationEvents.AppointmentCancelledEmail);
    }

    // Kural: brif D4 (randevunuz yarın; bir gün önceki hatırlatmayla aynı anda); tasarım EpostaD4Yarin
    public static EmailMessage Reminder(string to, CustomerAppointmentEmail a)
    {
        ArgumentNullException.ThrowIfNull(a);
        var staff = Staff(a);
        var builder = Start(a, "Randevunuz yarın", $"{(staff is null ? string.Empty : $"{staff} ile ")}{Services(a)}. {a.AddressLine}.")
            .Summary(EmailTone.Marka, "Randevunuz yarın", Time(a.Start), LongDate(a.Start.Date))
            .Paragraph($"Merhaba {a.CustomerFirstName}, yarınki randevunuzu hatırlatmak istedik.");
        Details(builder, a);
        if (a.DirectionsUrl is { } directions)
        {
            builder.Button("Yol tarifi", directions);
        }

        if (a.ManageUrl is { } manage)
        {
            builder.Button("Randevuyu görüntüle", manage, primary: a.DirectionsUrl is null);
        }

        return Finish(builder, to, a, $"Randevunuz yarın · {Short(a.Start)}", NotificationEvents.AppointmentReminderEmail);
    }

    // Kural: brif D5 (hesap silindi; guvenlik-kvkk.md § Silme); gönderen OMVILA, salon değil; tasarım EpostaD5HesapSilindi
    public static EmailMessage AccountDeleted(string to, LocalDate deletedOn, int brandCount, int cancelledAppointments)
    {
        var preview = cancelledAppointments > 0
            ? $"Profiliniz ve tercihleriniz silindi; yaklaşan {StaffText.Count(cancelledAppointments)} randevunuz iptal edildi."
            : "Profiliniz ve tercihleriniz silindi.";
        return new EmailBuilder("OMVILA hesabınız silindi", preview)
            .Paragraph($"Merhaba, OMVILA müşteri uygulamasındaki hesabınızı {deletedOn.ToString("d MMMM yyyy", Turkish)} tarihinde sildiniz. Bu e-posta, silme işleminin özetidir.")
            .Row("Profil", "Ad, telefon, e-posta silindi")
            .Row("İşletmelerim ve bildirim tercihleri", "Silindi")
            .Row("İşletmelerdeki kartlarınız", brandCount > 0 ? $"{StaffText.Count(brandCount)} işletmede anonimleştirildi" : "Yok")
            .Row("Yaklaşan randevular", cancelledAppointments > 0 ? $"{StaffText.Count(cancelledAppointments)} randevu iptal edildi" : "Yok")
            .Note("Randevu ve ödeme kayıtları işletmelerde kişisel bilgileriniz olmadan, yasal saklama süresi boyunca tutulur. Bu kayıtlarla ilgili talepleriniz için işletmeye başvurabilirsiniz.")
            .Build(to, "OMVILA hesabınız silindi", NotificationEvents.CustomerAccountDeletedEmail,
                "OMVILA · Bu e-posta, hesabınızın silindiğini bildirmek için bir kez gönderildi. Kampanya e-postası değildir; hesabınızla ilgili bilgilendirmedir.");
    }

    /// <summary>Bildirim kuyruğundaki e-posta satırının değerleri (<see cref="ToQueue"/>; T-150).</summary>
    public static IReadOnlyDictionary<string, string> ToQueue(string to, CustomerAppointmentEmail a) =>
        new Dictionary<string, string>(StringComparer.Ordinal)
        {
            ["eposta"] = to,
            ["salon"] = a.BrandName,
            ["adres"] = a.AddressLine,
            ["ad"] = a.CustomerFirstName,
            ["başlangıç"] = LocalDateTimePattern.GeneralIso.Format(a.Start),
            ["hizmet"] = string.Join("\n", a.ServiceNames),
            ["personel"] = string.Join("\n", a.StaffNames),
            ["bağlantı"] = a.ManageUrl?.AbsoluteUri ?? string.Empty,
            ["yol"] = a.DirectionsUrl?.AbsoluteUri ?? string.Empty,
            ["rezervasyon"] = a.BookingUrl.AbsoluteUri,
        };

    /// <summary>Kuyruk satırından e-posta; bilinmeyen olay veya eksik değer istisnadır (gönderimde kalıcı hata).</summary>
    public static EmailMessage FromQueue(string eventCode, IReadOnlyDictionary<string, string> v)
    {
        ArgumentNullException.ThrowIfNull(v);
        if (!string.Equals(eventCode, NotificationEvents.AppointmentReminderEmail, StringComparison.Ordinal))
        {
            throw new InvalidOperationException($"Kuyrukta bilinmeyen e-posta olayı: {eventCode}");
        }

        var a = new CustomerAppointmentEmail(
            v["salon"], v["adres"], v["ad"], LocalDateTimePattern.GeneralIso.Parse(v["başlangıç"]).GetValueOrThrow(),
            Lines(v["hizmet"]), Lines(v["personel"]), Url(v["bağlantı"]), Url(v["yol"]), new Uri(v["rezervasyon"]));
        return Reminder(v["eposta"], a);
    }

    private static string[] Lines(string value) => value.Split('\n', StringSplitOptions.RemoveEmptyEntries);

    private static Uri? Url(string value) => value.Length == 0 ? null : new Uri(value);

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
