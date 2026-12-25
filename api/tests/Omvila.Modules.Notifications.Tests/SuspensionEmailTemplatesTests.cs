using NodaTime;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: bildirimler.md owner.brand_suspended, owner.brand_reopened (T-189); tasarım EpostaAski, EpostaAskiKalkti.
public sealed class SuspensionEmailTemplatesTests
{
    private static readonly Uri Panel = new("https://salon.omvila.com/");
    private static readonly LocalDate Day = new(2026, 11, 20);

    [Fact]
    public void Suspended_ShowsNoteAndState_ExportAndContactButtons()
    {
        var mail = SuspensionEmailTemplates.Suspended("a@ornek.com", "Kuaför Defne", Day, "Görüşmek için bize yazın.", subscriptionPaused: true, Panel);

        mail.Subject.ShouldBe("Hesabınız askıya alındı");
        mail.TextBody.ShouldContain("Kuaför Defne için açtığınız OMVILA hesabını 20 Kasım 2026'da askıya aldık.");
        mail.TextBody.ShouldContain("OMVILA'nın notu: Görüşmek için bize yazın.");
        mail.TextBody.ShouldContain("Abonelik süreniz: Durdu");
        mail.TextBody.ShouldContain("mailto:info@omvila.com.tr");
        mail.TextBody.ShouldContain("bildirim tercihlerinden bağımsız");
        SuspensionEmailTemplates.Suspended("a@ornek.com", "Kuaför Defne", Day, "Not", subscriptionPaused: false, Panel).TextBody.ShouldNotContain("Abonelik süreniz");
    }

    [Fact]
    public void Reopened_TrialAndUnmarkedRowsOnlyWhenTheyApply()
    {
        var full = SuspensionEmailTemplates.Reopened("a@ornek.com", "Kuaför Defne", Day, trialDaysLeft: 9, onlineBookingOpen: true, unmarkedAppointments: 4, Panel);
        full.Subject.ShouldBe("Hesabınız yeniden açıldı");
        full.HtmlBody.ShouldContain("Salon paneli ve online rezervasyon açık. 4 randevu işaretlemenizi bekliyor.");
        full.TextBody.ShouldContain("Deneme süreniz: 9 gün kaldı");
        full.TextBody.ShouldContain("Gelen müşterileri takvimde Geldi olarak işaretleyip tamamlayın; gelmeyenler Onaylandı kalır.");

        var plain = SuspensionEmailTemplates.Reopened("a@ornek.com", "Kuaför Defne", Day, trialDaysLeft: null, onlineBookingOpen: false, unmarkedAppointments: 0, Panel);
        plain.TextBody.ShouldContain("Online rezervasyon: Kapalı");
        plain.TextBody.ShouldNotContain("Deneme süreniz");
        plain.TextBody.ShouldNotContain("İşaretlenecek");
        plain.TextBody.ShouldNotContain("Gelen müşterileri");
    }
}
