using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.Privacy;

/// <summary>
/// OMVILA standart aydınlatma metni (guvenlik-kvkk.md § Roller: salon veri sorumlusu, OMVILA veri işleyen; taslak ve gerekçe
/// docs/hukuk/aydinlatma-taslak.md § 2). Metin salon adına gösterilir; veri sorumlusunun adı, iletişim bilgisi ve saklama süresi
/// salonun ayarlarından eklenir. Metin değişince "Legal:StandardPrivacyNoticeVersion" yükselir (OMVILA'nın kendi metninin sürümü
/// "Legal:PrivacyNoticeVersion" ayrıdır, T-156 (5)). Paragraflar boş satırla ayrılır.
/// </summary>
internal static class StandardPrivacyNotice
{
    public static string Render(string brandName, string? legalName, string? email, string? phoneE164, int retentionYears)
    {
        var controller = string.IsNullOrWhiteSpace(legalName) ? brandName : $"{brandName} ({legalName})";
        var contact = email ?? (phoneE164 is not null && PhoneNumber.TryParse(phoneE164, out var phone) ? phone.Display : null);
        var reach = contact is null ? "işletmeye doğrudan başvurabilirsiniz" : $"{contact} üzerinden bize başvurabilirsiniz";
        string[] paragraphs =
        [
            $"{controller} olarak, randevunuz için paylaştığınız kişisel verileri 6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK) "
                + "uyarınca aşağıda anlatıldığı gibi işliyoruz.",
            $"Veri sorumlusu: Randevu kayıtlarınızın veri sorumlusu {controller}. Randevu sistemi OMVILA tarafından sağlanır; OMVILA "
                + "verilerinizi veri işleyen olarak yalnız bizim adımıza ve talimatımızla işler.",
            "İşlenen veriler ve amaçlar: Ad soyad ve cep telefonu numaranızı randevuyu oluşturmak, onaylamak ve size ulaşmak için; randevu "
                + "bilgilerini (hizmet, personel, tarih, durum, notunuz) randevuyu yerine getirmek ve geçmiş randevularınızı göstermek için; "
                + "doğum yılınızı (isterseniz) size uygun hizmet sunmak için; randevu ve kapora mesajlarını (SMS veya WhatsApp) ve "
                + "hatırlatmaları randevunuzu bildirmek için işliyoruz; WhatsApp yerine SMS seçebilirsiniz. Bunların hukuki sebebi sözleşmenin kurulması ve "
                + "ifasıdır (KVKK md. 5/2-c). Kapora ve ödeme kayıtlarını ödemeyi takip etmek için sözleşmenin ifası ve kanuni yükümlülük "
                + "(md. 5/2-ç) sebebiyle işliyoruz. Değerlendirme yazarsanız hizmeti iyileştirmek için meşru menfaatimize (md. 5/2-f) "
                + "dayanarak işleriz; yayımlanırsa adınız kısaltılarak gösterilir.",
            "Kampanya ve indirim mesajları yalnız ayrıca onay verirseniz gönderilir. Onay vermemeniz randevu almanızı etkilemez.",
            "Aktarım: Verileriniz randevu sistemini sağlayan OMVILA'ya ve onun altyapı sağlayıcılarına (sunucu, SMS, WhatsApp, bildirim, takvim) yalnız "
                + "hizmet için gerektiği kadar, kanunen zorunlu hallerde yetkili kurumlara aktarılır. Personelimiz randevularını Google Takvim'de "
                + "izliyorsa randevunun tarihi, hizmeti ve kısaltılmış adınız (ad ve soyadın baş harfi) Google Takvim'e aktarılır; telefonunuz ve "
                + "notunuz aktarılmaz. Mesajlar WhatsApp ile gönderilirse cep telefonu numaranız ve mesajdaki bilgiler (adınız, işletme, hizmet, "
                + "randevu saati, kapora tutarı) mesaj sağlayıcısı Verimor'a ve WhatsApp'ı sağlayan Meta'ya aktarılır; SMS seçerseniz mesajlar yurt "
                + "içinden gönderilir. Meta, WhatsApp'ın "
                + "işletme şartlarına göre mesajların teslim bilgisi gibi bazı verileri güvenlik ve kötüye kullanımı önleme için kendi "
                + "sorumluluğunda da işleyebilir; bunun için Meta'nın gizlilik politikası geçerlidir. Hizmet Türkiye'deki sunucularda "
                + "çalışır; mobil bildirim, takvim ve e-posta sağlayıcılarının sunucuları yurt dışındadır (ABD, Avrupa Birliği), "
                + "Meta'nın sunucuları ABD'de ve hizmet verdiği diğer ülkelerdedir. Bu aktarımlar KVKK md. 9 uyarınca Kişisel Verileri "
                + "Koruma Kurulu'nun yayımladığı standart sözleşmelere dayanır.",
            $"Saklama: Verileriniz son randevunuzdan sonra {retentionYears} yıl, fatura ve muhasebe kayıtları kanuni süre boyunca saklanır; "
                + "süre dolunca silinir veya anonim hale getirilir.",
            "Haklarınız: KVKK'nın 11. maddesi uyarınca verilerinizin işlenip işlenmediğini öğrenme, bilgi isteme, düzeltilmesini veya "
                + "silinmesini isteme, aktarıldığı kişileri bilme, itiraz etme ve zararınızın giderilmesini isteme haklarınız vardır. "
                + $"Başvuru için {reach}. Başvurunuz en geç 30 gün içinde ücretsiz yanıtlanır.",
        ];
        return string.Join("\n\n", paragraphs);
    }
}
