using NodaTime;
using Omvila.Modules.Notifications.Templates;

namespace Omvila.Modules.Notifications.Tests;

// Kural: brif C9 (T-146): sayılar ve önceki haftaya göre değişim; boş haftada sayı yok.
public sealed class WeeklySummaryEmailTests
{
    private static readonly Uri Panel = new("https://salon.omvila.com/");
    private static readonly LocalDate Week = new(2026, 11, 23);

    [Fact]
    public void WeeklySummary_WritesFiguresAndChanges()
    {
        var mail = EmailTemplates.WeeklySummary("a@ornek.com", "Kuaför Defne", Week, new WeeklyFigures(64, 52, 4, 3_840_000), new WeeklyFigures(56, 46, 5, 3_520_000), Panel);

        mail.Subject.ShouldBe("Geçen hafta Kuaför Defne: 64 randevu");
        mail.TextBody.ShouldContain("Randevu: 64 (+8)");
        mail.TextBody.ShouldContain("Tamamlanan: 52 (+6)");
        mail.TextBody.ShouldContain("Gelmeyen: 4 (−1)");
        mail.TextBody.ShouldContain("Net tahsilat: 38.400 ₺ (+3.200 ₺)");
        mail.TextBody.ShouldContain("Raporları aç: https://salon.omvila.com/raporlar");
    }

    [Fact]
    public void WeeklySummary_UnchangedFigure_SaysUnchanged()
    {
        var same = new WeeklyFigures(10, 8, 1, 100_000);

        EmailTemplates.WeeklySummary("a@ornek.com", "Kuaför Defne", Week, same, same, Panel).TextBody.ShouldContain("Randevu: 10 (değişmedi)");
    }

    [Fact]
    public void WeeklySummary_EmptyWeek_ShowsNoFigures()
    {
        var mail = EmailTemplates.WeeklySummary("a@ornek.com", "Kuaför Defne", Week, new WeeklyFigures(0, 0, 0, 0), new WeeklyFigures(5, 4, 0, 50_000), Panel);

        mail.Subject.ShouldBe("Geçen hafta Kuaför Defne: randevu yok");
        mail.TextBody.ShouldNotContain("Net tahsilat");
        mail.TextBody.ShouldContain("Bağlantıyı paylaş: https://salon.omvila.com/ayarlar/rezervasyon");
    }
}
