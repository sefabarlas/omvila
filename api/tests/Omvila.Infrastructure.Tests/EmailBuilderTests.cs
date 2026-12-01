using Omvila.Infrastructure.Email;

namespace Omvila.Infrastructure.Tests;

// Kural: e-posta görünümü tasarım bildirim-dagitim/Eposta* (brif docs/eposta-tasarim-brifi.md): HTML ve aynı içerikte düz metin,
// değerler kaçırılır, renkler tasarım tokenlarından (EmailColors), işletme e-postalarında tercih cümlesi yok (kapatılamaz).
public sealed class EmailBuilderTests
{
    private static readonly Uri Panel = new("https://salon.omvila.com/ayarlar/abonelik");

    [Fact]
    public void Build_WritesSameContentToHtmlAndText()
    {
        var mail = Sample();

        foreach (var expected in new[] { "Havaleniz eşleşti", "Merhaba, Kuaför Defne için", "Eklenen", "5.000 SMS", "Açıklama kodu", "ABN-KD-4821", "Aboneliği aç" })
        {
            mail.HtmlBody.ShouldContain(expected);
            mail.TextBody.ShouldContain(expected);
        }

        mail.TextBody.ShouldContain("Eklenen: 5.000 SMS");
        mail.TextBody.ShouldContain("Açıklama kodu: ABN-KD-4821");
        mail.TextBody.ShouldContain($"Aboneliği aç: {Panel.AbsoluteUri}");
        mail.To.ShouldBe("defne@ornek.com");
        mail.Subject.ShouldBe("Havaleniz eşleşti");
        mail.EventCode.ShouldBe("owner.payment_notice_matched");
    }

    [Fact]
    public void Build_UsesOwnerFooterWithoutPreferenceSentence()
    {
        var mail = Sample();

        mail.TextBody.ShouldEndWith($"--{Environment.NewLine}{EmailBuilder.OwnerFooter}{Environment.NewLine}");
        mail.HtmlBody.ShouldContain(EmailBuilder.OwnerFooter);
        mail.HtmlBody.ShouldNotContain("tercih");
    }

    [Fact]
    public void Build_PutsPreviewInHiddenPreheader()
    {
        Sample().HtmlBody.ShouldContain("<div style=\"display:none;max-height:0;overflow:hidden\">5.000 SMS kontörü hesabınıza eklendi.</div>");
    }

    [Fact]
    public void Build_EscapesValuesInHtml()
    {
        var mail = new EmailBuilder("Başlık", "Önizleme")
            .Paragraph("<script>alert(1)</script> & \"tırnak\"")
            .Row("Ad", "<b>Kalın</b>")
            .Build("a@ornek.com", "Konu", "owner.test");

        mail.HtmlBody.ShouldNotContain("<script>");
        mail.HtmlBody.ShouldNotContain("<b>Kalın</b>");
        mail.HtmlBody.ShouldContain("&lt;script&gt;");
        mail.TextBody.ShouldContain("<script>alert(1)</script> & \"tırnak\"");
    }

    [Fact]
    public void Summary_ToneSelectsTokenColors()
    {
        var marka = new EmailBuilder("B", "Ö").Summary(EmailTone.Marka, "Etiket", "Değer").Build("a@ornek.com", "K", "e");
        var uyari = new EmailBuilder("B", "Ö").Summary(EmailTone.Uyari, "Etiket", "Değer").Build("a@ornek.com", "K", "e");

        marka.HtmlBody.ShouldContain($"background:{EmailColors.ZeminMarka};color:{EmailColors.MetinTers}");
        uyari.HtmlBody.ShouldContain($"background:{EmailColors.UyariZemin};color:{EmailColors.Uyari}");
    }

    [Fact]
    public void Rows_AreGroupedIntoOneTable()
    {
        var html = new EmailBuilder("B", "Ö").Row("Bir", "1").Row("İki", "2").Paragraph("Ara").Row("Üç", "3").Build("a@ornek.com", "K", "e").HtmlBody;

        // Art arda iki satır tek tablo, paragraftan sonraki satır ikinci tablo (kart + logo + iki liste).
        CountOf(html, "<table role=\"presentation\" width=\"100%\" cellpadding=\"0\" cellspacing=\"0\">").ShouldBe(2);
    }

    [Fact]
    public void Button_SecondaryUsesNeutralColors()
    {
        var html = new EmailBuilder("B", "Ö")
            .Button("Verileri dışa aktar", Panel)
            .Button("Havale ile öde", Panel, primary: false)
            .Build("a@ornek.com", "K", "e").HtmlBody;

        html.ShouldContain($"background:{EmailColors.Marka};color:{EmailColors.MarkaUstu}");
        html.ShouldContain($"background:{EmailColors.ZeminIkincil};color:{EmailColors.Metin}");
    }

    [Fact]
    public void Note_WritesTitleBeforeTextInPlainText()
    {
        var mail = new EmailBuilder("B", "Ö").Note("Havaleyi hesabımızda göremedik.", "OMVILA ekibinin notu").Build("a@ornek.com", "K", "e");

        mail.TextBody.ShouldContain("OMVILA ekibinin notu: Havaleyi hesabımızda göremedik.");
    }

    private static EmailMessage Sample() =>
        new EmailBuilder("Havaleniz eşleşti", "5.000 SMS kontörü hesabınıza eklendi.")
            .Paragraph("Merhaba, Kuaför Defne için bildirdiğiniz kontör havalesi eşleşti.")
            .Summary(EmailTone.Marka, "Eklenen", "5.000 SMS", "Kontör hesabınıza eklendi")
            .Row("Açıklama kodu", "ABN-KD-4821")
            .Button("Aboneliği aç", Panel)
            .Build("defne@ornek.com", "Havaleniz eşleşti", "owner.payment_notice_matched");

    private static int CountOf(string text, string value)
    {
        var count = 0;
        for (var i = text.IndexOf(value, StringComparison.Ordinal); i >= 0; i = text.IndexOf(value, i + value.Length, StringComparison.Ordinal))
        {
            count++;
        }

        return count;
    }
}
