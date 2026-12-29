using NodaTime;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: brif B1, D2, D3 (T-149): salon adına, gönderen adı salon; "reddedildi" yok; kapora alındıysa iade notu.
public sealed class CustomerEmailTemplatesTests
{
    private static readonly CustomerAppointmentEmail Sample = new(
        "Kuaför Defne", "Moda Cad. 42, Kadıköy", "Ayşe", new LocalDateTime(2026, 12, 8, 16, 0), ["Saç kesimi", "Fön"], ["Mert Demir"],
        new Uri("https://omvila.com/r/AbCd"), new Uri("https://www.google.com/maps/search/?api=1&query=40.98,29.03"), new Uri("https://omvila.com/kuafor-defne"));

    [Fact]
    public void Confirmed_FromSalon_WithStaffAndLinks()
    {
        var mail = CustomerEmailTemplates.Confirmed("ayse@ornek.com", Sample);

        mail.FromName.ShouldBe("Kuaför Defne");
        mail.Subject.ShouldBe("Randevunuz onaylandı · Sal 8 Ara 16:00");
        mail.TextBody.ShouldContain("Sizi Mert Demir karşılayacak.");
        mail.TextBody.ShouldContain("Salı, 8 Aralık 2026");
        mail.TextBody.ShouldContain("Randevuyu görüntüle: https://omvila.com/r/AbCd");
        mail.TextBody.ShouldContain("Bu e-postayı OMVILA, Kuaför Defne adına gönderdi.");
        mail.HtmlBody.ShouldContain(">KD<");
    }

    [Fact]
    public void Rescheduled_ShowsOldTime_BySalon()
    {
        var mail = CustomerEmailTemplates.Rescheduled("ayse@ornek.com", Sample, new LocalDateTime(2026, 12, 8, 14, 30), changedBySalon: true);

        mail.Subject.ShouldBe("Randevunuzun saati değişti · Sal 8 Ara 16:00");
        mail.TextBody.ShouldContain("Kuaför Defne randevunuzun saatini değiştirdi.");
        mail.TextBody.ShouldContain("Eski saat: Salı, 8 Aralık 2026 · 14:30");
    }

    [Fact]
    public void Cancelled_DepositNote_AndNeverDeclinedWording()
    {
        var mail = CustomerEmailTemplates.Cancelled("ayse@ornek.com", Sample, depositReceived: true);

        mail.TextBody.ShouldContain("Kapora iadesi için işletme sizinle iletişime geçecek.");
        mail.TextBody.ShouldContain("Başka bir saat seç: https://omvila.com/kuafor-defne");
        mail.TextBody.ShouldNotContain("reddedildi");
    }

    [Fact]
    public void Confirmed_WithoutStaff_OmitsStaffSentence()
    {
        var mail = CustomerEmailTemplates.Confirmed("ayse@ornek.com", Sample with { StaffNames = [], ManageUrl = null });

        mail.TextBody.ShouldNotContain("karşılayacak");
        mail.TextBody.ShouldContain("Yol tarifi: https://www.google.com/maps/");
    }

    // Kural: T-150: hatırlatma e-postası kuyruk değerlerinden aynı e-postayı kurar; bilinmeyen olay kalıcı hatadır.
    [Fact]
    public void Reminder_QueueRoundTrip()
    {
        var values = CustomerEmailTemplates.ToQueue("ayse@ornek.com", Sample);

        var mail = CustomerEmailTemplates.FromQueue("appointment.reminder.email", values);

        mail.ShouldBe(CustomerEmailTemplates.Reminder("ayse@ornek.com", Sample));
        mail.Subject.ShouldBe("Randevunuz yarın · Sal 8 Ara 16:00");
        mail.TextBody.ShouldContain("Hizmet: Saç kesimi, Fön");
        Should.Throw<InvalidOperationException>(() => CustomerEmailTemplates.FromQueue("appointment.unknown.email", values));
    }

    [Fact]
    public void AccountDeleted_NoAppointments_SaysNone()
    {
        var mail = CustomerEmailTemplates.AccountDeleted("ayse@ornek.com", new LocalDate(2026, 12, 1), 0, 0);

        mail.FromName.ShouldBeNull();
        mail.TextBody.ShouldContain("Yaklaşan randevular: Yok");
        mail.TextBody.ShouldContain("Kampanya e-postası değildir");
    }
}
