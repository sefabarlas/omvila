using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Notifications.Contracts;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>Askı e-postaları (tasarım bildirim-dagitim/EpostaAski, EpostaAskiKalkti; T-189).</summary>
internal static class SuspensionEmailTemplates
{
    private const string SupportEmail = "info@omvila.com.tr";
    private const string PanelRow = "Salon paneli, OMVILA İşletme";
    private const string BookingRow = "Online rezervasyon";
    private const string Footer = EmailBuilder.OwnerFooter
        + " Bu e-posta hesap durumunuzla ilgili olduğu için bildirim tercihlerinden bağımsız gönderilir.";
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    // Kural: bildirimler.md owner.brand_suspended
    public static EmailMessage Suspended(string to, string brandName, LocalDate on, string messageToBrand, bool subscriptionPaused, Uri panel)
    {
        const string title = "Hesabınız askıya alındı";
        var builder = new EmailBuilder(title, "Salon paneli ve online rezervasyon kapandı. Kayıtlarınız duruyor.")
            .Paragraph($"Merhaba, {brandName} için açtığınız OMVILA hesabını {TurkishSuffix.Locative(Day(on))} askıya aldık.")
            .Note(messageToBrand, "OMVILA'nın notu")
            .Row(PanelRow, "Kapalı")
            .Row(BookingRow, "Kapalı")
            .Row("Onaylı randevular ve hatırlatmaları", "Sürüyor");
        if (subscriptionPaused)
        {
            builder.Row("Abonelik süreniz", "Durdu");
        }

        return builder
            .Row("Verileriniz", "Silinmez")
            .Paragraph($"Görüşmek için {SupportEmail} adresine yazın. Panele giriş yapıp verilerinizi dışa aktarabilirsiniz.")
            .Button("OMVILA'ya yaz", new Uri($"mailto:{SupportEmail}"))
            .Button("Verileri dışa aktar", panel, primary: false)
            .Build(to, title, NotificationEvents.OwnerBrandSuspended, Footer);
    }

    // Kural: bildirimler.md owner.brand_reopened (deneme satırı yalnız denemede, işaretlenecek randevu yalnız varsa)
    public static EmailMessage Reopened(
        string to, string brandName, LocalDate on, int? trialDaysLeft, bool onlineBookingOpen, int unmarkedAppointments, Uri panel)
    {
        const string title = "Hesabınız yeniden açıldı";
        var opened = onlineBookingOpen ? "Salon paneli ve online rezervasyon açık." : "Salon paneli açık.";
        var builder = new EmailBuilder(title, unmarkedAppointments > 0 ? $"{opened} {unmarkedAppointments} randevu işaretlemenizi bekliyor." : opened)
            .Paragraph($"Merhaba, {brandName} için açtığınız OMVILA hesabını {TurkishSuffix.Locative(Day(on))} yeniden açtık.")
            .Row(PanelRow, "Açık")
            .Row(BookingRow, onlineBookingOpen ? "Açık" : "Kapalı");
        if (trialDaysLeft is { } days)
        {
            builder.Row("Deneme süreniz", $"{days} gün kaldı");
        }

        if (unmarkedAppointments > 0)
        {
            builder.Row("İşaretlenecek randevu", unmarkedAppointments.ToString(CultureInfo.InvariantCulture))
                .Paragraph($"Hesabınız askıdayken saati geçen {unmarkedAppointments} randevu Onaylandı durumunda kaldı. "
                    + "Gelen müşterileri takvimde Geldi olarak işaretleyip tamamlayın; gelmeyenler Onaylandı kalır.");
        }

        return builder.Button("Paneli aç", panel).Build(to, title, NotificationEvents.OwnerBrandReopened, Footer);
    }

    private static string Day(LocalDate date) => date.ToString("d MMMM yyyy", Turkish);
}
