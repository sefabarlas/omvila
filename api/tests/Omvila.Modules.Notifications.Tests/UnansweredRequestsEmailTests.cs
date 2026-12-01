using NodaTime;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: brif C10 (T-147): müşteri "Ad S.", hizmet ve istenen saat; önizlemede en çok iki ad ve kalan sayı.
public sealed class UnansweredRequestsEmailTests
{
    private static readonly Uri Panel = new("https://salon.omvila.com/");
    private static readonly string[] FourNames = ["Ayşe Y.", "Selin K.", "Deniz A.", "Ece T."];

    [Fact]
    public void UnansweredRequests_ListsRowsAndSettingsLink()
    {
        var mail = EmailTemplates.UnansweredRequests(
            "a@ornek.com", "Kuaför Defne", new LocalDate(2026, 11, 30),
            [Row("Ayşe Y.", "Saç kesimi", 2, 11), Row("Selin K.", "Boya, Fön", 3, 14), Row("Deniz A.", "Manikür", 5, 10)],
            Panel);

        mail.Subject.ShouldBe("Dün 3 randevu talebi yanıtlanmadığı için iptal oldu");
        mail.HtmlBody.ShouldContain("Ayşe Y., Selin K. ve Deniz A. talepleri onay süresinde yanıtlanmadı.");
        mail.TextBody.ShouldContain("Selin K.: Boya, Fön · Per 3 Ara 14:00");
        mail.TextBody.ShouldContain("Ayarları aç: https://salon.omvila.com/ayarlar/randevu-kurallari");
    }

    [Fact]
    public void UnansweredRequests_ManyCustomers_PreviewShortens()
    {
        var rows = FourNames.Select((n, i) => Row(n, "Fön", 2, 10 + i)).ToList();

        EmailTemplates.UnansweredRequests("a@ornek.com", "Kuaför Defne", new LocalDate(2026, 11, 30), rows, Panel).HtmlBody
            .ShouldContain("Ayşe Y., Selin K. ve 2 kişi daha talepleri");
    }

    private static UnansweredRequestRow Row(string name, string services, int day, int hour) =>
        new(name, services, new LocalDateTime(2026, 12, day, hour, 0));
}
