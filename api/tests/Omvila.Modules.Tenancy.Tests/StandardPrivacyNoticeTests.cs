using Omvila.Modules.Tenancy.Features.Privacy;

namespace Omvila.Modules.Tenancy.Tests;

// Kural: salon adına standart aydınlatma metni (docs/hukuk/aydinlatma-taslak.md § 2; Aydınlatma Tebliği md. 4): veri sorumlusu salon,
// OMVILA veri işleyen; her amaç için hukuki sebep; aktarım ve yurt dışı; saklama süresi salonun ayarından; md. 11 hakları ve başvuru;
// kampanya yalnız ayrı onayla; aydınlatma için onay istenmez; ses tonu (ünlem, "lütfen", "başarıyla", "sadece" yok).
public sealed class StandardPrivacyNoticeTests
{
    private static string Render(string? legalName = "Defne Kaya Kuaförlük", string? email = "iletisim@kuafordefne.test", string? phone = null, int years = 3) =>
        StandardPrivacyNotice.Render("Kuaför Defne", legalName, email, phone, years);

    [Fact]
    public void NamesSalonAsController_AndOmvilaAsProcessor()
    {
        var text = Render();

        text.ShouldStartWith("Kuaför Defne (Defne Kaya Kuaförlük) olarak");
        text.ShouldContain("veri sorumlusu Kuaför Defne (Defne Kaya Kuaförlük)");
        text.ShouldContain("OMVILA");
        text.ShouldContain("veri işleyen");
    }

    [Fact]
    public void WithoutLegalName_UsesBrandName()
    {
        Render(legalName: null).ShouldStartWith("Kuaför Defne olarak");
    }

    [Fact]
    public void ListsLegalBasisTransferAbroadAndRights()
    {
        var text = Render();

        text.ShouldContain("sözleşmenin kurulması ve ifası");
        text.ShouldContain("kanuni yükümlülük");
        text.ShouldContain("Kampanya ve indirim mesajları yalnız ayrıca onay verirseniz gönderilir");
        text.ShouldContain("yurt dışındadır");
        text.ShouldContain("standart sözleşme");
        text.ShouldContain("KVKK'nın 11. maddesi");
        text.ShouldContain("30 gün");
        text.ShouldNotContain("onaylıyorum");
    }

    // Kural: kisisel-veri-envanteri.md § 7 E8 (ürün sahibi kararı 2026-12-08, T-169): takvim başlığındaki kısaltılmış ad
    // Google Takvim'e (ABD) gider; telefon ve not gitmez.
    [Fact]
    public void ListsGoogleCalendarAsSubprocessorAbroad()
    {
        var text = Render();

        text.ShouldContain("Google Takvim");
        text.ShouldContain("kısaltılmış adınız (ad ve soyadın baş harfi)");
        text.ShouldContain("telefonunuz ve notunuz aktarılmaz");
        text.ShouldContain("mobil bildirim, takvim ve e-posta sağlayıcılarının sunucuları yurt dışındadır (ABD, Avrupa Birliği)");
    }

    // Kural: kisisel-veri-envanteri.md § 5 WhatsApp satırı, acik-sorular.md T-176 ve H-07 (ürün sahibi kararı 2026-12-12): WhatsApp
    // mesajında telefon ve mesaj bilgileri Verimor'a ve Meta'ya (yurt dışı) gider.
    [Fact]
    public void ListsWhatsAppAndMetaAsRecipientsAbroad()
    {
        var text = Render();

        text.ShouldContain("randevu ve kapora mesajlarını (SMS veya WhatsApp)");
        text.ShouldContain("(sunucu, SMS, WhatsApp, bildirim, takvim)");
        text.ShouldContain("cep telefonu numaranız ve mesajdaki bilgiler");
        text.ShouldContain("mesaj sağlayıcısı Verimor'a ve WhatsApp'ı sağlayan Meta'ya aktarılır");
    }

    // Kural: KARAR-GUNLUGU § WhatsApp hukuk kararları K1 ve K4 (ürün sahibi kararı 2026-12-17; aydinlatma-taslak.md § 2 sürüm
    // 2026-12-17): Meta'nın konumu yalnız ABD değil; Meta teslim bilgisi gibi verileri kendi sorumluluğunda da işler; aktarım
    // standart sözleşmelere dayanır, Kurul'a bildirildiği söylenmez.
    [Fact]
    public void DescribesMetaLocationOwnProcessingAndTransferBasis()
    {
        var text = Render();

        text.ShouldContain("Meta'nın sunucuları ABD'de ve hizmet verdiği diğer ülkelerdedir");
        text.ShouldContain("kendi sorumluluğunda da işleyebilir");
        text.ShouldContain("Meta'nın gizlilik politikası geçerlidir");
        text.ShouldContain("Kurulu'nun yayımladığı standart sözleşmelere dayanır");
        text.ShouldNotContain("bildirilir");
    }

    // Kural: KARAR-GUNLUGU § WhatsApp hukuk kararları K3 ve K4 (aydinlatma-taslak.md § 2 sürüm 2026-12-19): müşteri WhatsApp
    // yerine SMS seçebilir (rezervasyon ve uygulama); SMS yurt içinden gönderilir.
    [Fact]
    public void OffersSmsInsteadOfWhatsApp()
    {
        var text = Render();

        text.ShouldContain("WhatsApp yerine SMS seçebilirsiniz");
        text.ShouldContain("SMS seçerseniz mesajlar yurt içinden gönderilir");
    }

    // Kural: aydinlatma-taslak.md § 2 tablo (doğum yılı, isteğe bağlı; ürün kuralı 4: doğum tarihi değil yalnız yıl).
    [Fact]
    public void ListsOptionalBirthYear()
    {
        Render().ShouldContain("doğum yılınızı (isterseniz)");
    }

    [Theory]
    [InlineData(3)]
    [InlineData(10)]
    public void RetentionComesFromSalonSetting(int years)
    {
        Render(years: years).ShouldContain($"son randevunuzdan sonra {years} yıl");
    }

    [Fact]
    public void Contact_EmailThenPhoneThenSalon()
    {
        Render().ShouldContain("iletisim@kuafordefne.test");
        Render(email: null, phone: "+905321234567").ShouldContain("0532 123 45 67");
        Render(email: null, phone: null).ShouldContain("işletmeye doğrudan başvurabilirsiniz");
    }

    // Kural: T-191 (6), aydinlatma-taslak.md § 2 sürüm 2026-12-29 (ürün sahibi kararı 2026-12-29): müşteriye "salon" denmez, "işletme" denir.
    [Fact]
    public void CallsTheControllerBusiness_NotSalon()
    {
        Render(email: null, phone: null).ShouldNotContain("salon", Case.Insensitive);
        Render().ShouldContain("(adınız, işletme, hizmet, randevu saati, kapora tutarı)");
    }

    [Fact]
    public void Tone_NoExclamationOrBannedWords()
    {
        var text = Render();

        text.ShouldNotContain("!");
        foreach (var word in new[] { "lütfen", "başarıyla", "kolayca", "sadece" })
        {
            text.ShouldNotContain(word, Case.Insensitive);
        }
    }
}
