# KVKK metinleri: taslak (inceleme için)

Durum: **ürün sahibi onayladı (2026-12-03)**, yayına hazırlanıyor. Hukukçu incelemesinden geçmedi; mevzuat araştırmasıyla yazıldı (6698 sayılı KVKK, Aydınlatma Yükümlülüğü Tebliği, Kurul'un 18.02.2026 tarihli 2026/347 sayılı ilke kararı, 6563 sayılı Kanun ve Ticari İletişim Yönetmeliği, yurt dışı aktarım yönetmeliği, RG 10.07.2024).

Veri sorumlusunun kimliği depoda yazılmaz. Sayfada `{AD_SOYAD}`, `{ADRES}`, `{EPOSTA}` alanları derleme sırasında sunucudaki ortam dosyasından doldurulur (`NEXT_PUBLIC_VERI_SORUMLUSU_*`). Şirket kurulunca bu alanlar ticaret unvanı, MERSİS no ve KEP adresiyle değişir.

Üç ayrı metin var. İlke kararı gereği aydınlatma ile rıza aynı metinde birleşmez ve aydınlatma için "kabul ediyorum" istenmez.

---

## 1. OMVILA aydınlatma metni (`/yasal/kvkk/`)

**Sürüm:** 2026-12-19 (23.12.2026'da sürüm yükseltilmeden iki düzeltme, ürün sahibi kararı: açılışa kadarki Almanya sunucusu cümlesi kalktı, doğrulama kodu "SMS veya WhatsApp ile" oldu; sürüm sabit, çünkü sunucu kayıtta sürümü birebir karşılaştırır ve mağazaya giden OMVILA İşletme yapısı 2026-12-19 gönderir. SMS seçeneği eklendi, H-07 K3; 2026-12-17: WhatsApp ile doğrulama kodu ve Meta aktarımının dayanağı, H-07 K4; önceki 2026-12-12)

### Veri sorumlusu
Bu metin, OMVILA'nın veri sorumlusu olarak işlediği kişisel veriler içindir. Veri sorumlusu: {AD_SOYAD}, {ADRES}. İletişim: {EPOSTA}.

Salonların müşterilerine ait randevu, iletişim ve ödeme kayıtlarında veri sorumlusu ilgili salondur; OMVILA bu verileri salon adına, salonun talimatıyla işler (veri işleyen). Bu kayıtlar için salonun aydınlatma metni geçerlidir (bkz. 2. metin).

### Hangi verileri, hangi amaçla ve hangi hukuki sebeple işliyoruz

| Kimden | Veri | Amaç | Hukuki sebep (KVKK md. 5) |
|---|---|---|---|
| Açılış duyurusuna kaydolanlar | E-posta adresi, kayıt zamanı, onay metninin sürümü, IP adresi | Açılışı e-postayla duyurmak | Açık rıza ve 6563 sayılı Kanun kapsamında ticari ileti onayı |
| İşletme hesabı açanlar (salon sahibi, yönetici, personel) | Ad soyad, cep telefonu, işletme adı ve türü, şube bilgileri, çalışma saatleri, rol | Hesabı açmak, telefonla giriş yapmak, hizmeti sunmak | Sözleşmenin kurulması ve ifası (md. 5/2-c) |
| İşletme hesabı sahipleri | Fatura bilgileri, abonelik ve ödeme (havale) kayıtları | Abonelik ücretini tahsil etmek, fatura düzenlemek | Sözleşmenin ifası; kanuni yükümlülük (md. 5/2-ç, VUK) |
| İşletme hesabı sahipleri | Kapora için IBAN ve hesap sahibi adı (şifreli saklanır) | Müşterinin kaporayı salona göndermesi için IBAN'ı göstermek | Sözleşmenin ifası |
| Tüm kullanıcılar | Cep telefonu, doğrulama kodu ve gönderim durumu | Girişte kimliğinizi doğrulamak; kod SMS veya WhatsApp ile gönderilir | Sözleşmenin kurulması ve ifası |
| Tüm kullanıcılar | Giriş kayıtları, IP adresi, cihaz ve tarayıcı bilgisi, işlem kayıtları | Güvenlik, kötüye kullanımı önleme, hata ayıklama | Meşru menfaat (md. 5/2-f); kanuni yükümlülük |
| Müşteri uygulaması kullanıcıları | Ad soyad, cep telefonu, doğum yılı, bildirim tercihleri, cihaz bildirim anahtarı | Uygulama hesabını açmak, randevularını göstermek, bildirim göndermek | Sözleşmenin kurulması ve ifası |
| Bize yazanlar | Ad, iletişim bilgisi, mesaj içeriği | Başvuruyu ve soruyu yanıtlamak | Meşru menfaat; başvurular için kanuni yükümlülük |

Sağlık verisi ve özel nitelikli kişisel veri işlemiyoruz. Ödeme kartı bilgisi almıyoruz.

### Nasıl topluyoruz
Verileri siz formları doldurduğunuzda, uygulamayı ve paneli kullandığınızda elektronik ortamda topluyoruz. Personel bilgilerini personeli ekleyen işletme yöneticisi girer.

### Kimlere aktarıyoruz
- **Altyapı hizmet sağlayıcıları:** sunucu barındırma (Türkiye), e-posta gönderimi, SMS gönderimi (Türkiye), WhatsApp mesajları (mesaj sağlayıcısı Verimor, Türkiye; WhatsApp'ı sağlayan Meta), mobil bildirim (Google Firebase). Yalnız hizmetin gerektirdiği kadar ve sözleşmeyle.
- **Yetkili kamu kurumları:** kanunun zorunlu kıldığı hallerde.
- **Muhasebe hizmeti:** fatura ve kayıtlar için.

### Yurt dışına aktarım
Hizmet Türkiye'deki sunucularda çalışır. Şu hizmet sağlayıcılarının sunucuları yurt dışındadır: mobil bildirim (Google Firebase, ABD), e-posta gönderimi (AB) ve WhatsApp (Meta, ABD ve hizmet verdiği diğer ülkeler).

Giriş için doğrulama kodu WhatsApp ile gönderildiğinde cep telefonu numaranız ve kod Meta'ya aktarılır; bu aktarımın veri sorumlusu OMVILA'dır. Salonların müşterilerine salon adına gönderilen randevu ve kapora mesajları da WhatsApp ile gidebilir; bu durumda müşterinin cep telefonu numarası ve mesajdaki bilgiler Verimor'a ve Meta'ya aktarılır. Bu mesajların veri sorumlusu salondur; salonun aydınlatma metni geçerlidir. WhatsApp yerine SMS seçebilirsiniz; SMS yurt içinde gönderilir.

Yurt dışına aktarımlar KVKK md. 9 uyarınca Kişisel Verileri Koruma Kurulu'nun yayımladığı standart sözleşmelere dayanır; Meta'ya aktarımda Meta'nın WhatsApp Business veri aktarım şartlarına ekli standart sözleşme hükümleri uygulanır. Meta, WhatsApp'ın işletme şartlarına göre mesajların teslim bilgisi gibi bazı verileri güvenlik ve kötüye kullanımı önleme için kendi sorumluluğunda da işleyebilir; bunun için Meta'nın gizlilik politikası geçerlidir.

### Ne kadar saklıyoruz
- Açılış duyurusu kaydı: duyuru gönderilince ya da onayınızı geri aldığınızda kullanılmaz hale gelir. Onayın ispatı için onay kaydı (adres, onay zamanı, metin sürümü, IP adresi) yalnız bu amaçla 3 yıl saklanır, sonra silinir.
- İşletme hesabı: hesap açık olduğu sürece; kapandıktan sonra ilgili kanunlardaki süre kadar (fatura ve muhasebe kayıtları 5 yıl, VUK).
- Güvenlik ve işlem kayıtları: 2 yıl.
- Süre dolunca veriler silinir, yok edilir veya anonim hale getirilir.

### Çerezler ve yerel depolama
Tanıtım sitesi reklam veya ölçüm çerezi kullanmaz. Tema seçiminiz (açık, koyu, sistem) yalnız tarayıcınızda saklanır, bize gönderilmez. Salon panelindeki oturum çerezi girişinizi sürdürmek için zorunludur.

### Haklarınız (KVKK md. 11)
Kişisel verinizin işlenip işlenmediğini öğrenme, işlenmişse bilgi isteme, amacını ve amaca uygun kullanılıp kullanılmadığını öğrenme, aktarıldığı üçüncü kişileri bilme, eksik veya yanlışsa düzeltilmesini, KVKK md. 7 şartlarıyla silinmesini veya yok edilmesini, bu işlemlerin aktarılan kişilere bildirilmesini isteme, yalnız otomatik sistemlerle analiz sonucu aleyhinize bir sonuç çıkmasına itiraz etme ve kanuna aykırı işleme nedeniyle zarara uğrarsanız tazminat isteme haklarınız vardır.

Başvurunuzu {EPOSTA} adresine, kimliğinizi doğrulayabileceğimiz bilgilerle (ad soyad, sistemde kayıtlı telefon veya e-posta) ya da yazılı olarak {ADRES} adresine iletebilirsiniz. Başvurunuzu en geç 30 gün içinde ücretsiz yanıtlarız. Açılış duyurusu onayınızı her e-postadaki bağlantıdan da geri alabilirsiniz.

---

## 2. Salon adına müşteri aydınlatma metni (standart metin, `StandardPrivacyNotice`)

Salon "Standart metin" seçtiğinde rezervasyon sayfasında ve müşteri uygulamasında bu metin gösterilir. Köşeli değişkenler salonun kendi ayarlarından doldurulur: `{MARKA}`, `{YASAL_UNVAN}`, `{SALON_EPOSTA}`, `{SALON_TELEFON}`, `{SAKLAMA_YIL}`.

**Sürüm:** 2026-12-29 (`Legal:StandardPrivacyNoticeVersion`; Google Takvim eklendi T-169, WhatsApp/Meta eklendi H-07, Meta'nın konumu ve aktarımın dayanağı eklendi H-07 K4 (2026-12-17); SMS seçeneğinin iki cümlesi K3 ekranlarıyla koda girdi (2026-12-19); metindeki "salon" "işletme" oldu, ürün sahibi kararı T-191 (6) (2026-12-29)). Kod ayrıca bu tablodaki doğum yılı satırını içerir

### Veri sorumlusu
Randevu kayıtlarınızın veri sorumlusu {YASAL_UNVAN} ({MARKA}). İletişim: {SALON_EPOSTA}, {SALON_TELEFON}. Randevu sistemi OMVILA tarafından sağlanır; OMVILA verilerinizi yalnız işletme adına ve işletmenin talimatıyla işler.

### Hangi verileri, neden işliyoruz
| Veri | Amaç | Hukuki sebep |
|---|---|---|
| Ad soyad, cep telefonu | Randevuyu oluşturmak, onaylamak, size ulaşmak | Sözleşmenin kurulması ve ifası (md. 5/2-c) |
| Randevu bilgileri (hizmet, personel, tarih, durum, notunuz) | Randevuyu yerine getirmek, geçmiş randevularınızı göstermek | Sözleşmenin ifası |
| Doğum yılı (isterseniz) | Size uygun hizmet sunmak | Sözleşmenin ifası |
| Kapora ve ödeme kayıtları (tutar, tarih, havale açıklaması) | Kaporayı ve ödemeyi takip etmek | Sözleşmenin ifası; kanuni yükümlülük |
| Randevu ve kapora mesajları (WhatsApp veya SMS) ve hatırlatmalar | Randevunuzu bildirmek ve hatırlatmak; WhatsApp yerine SMS seçebilirsiniz | Sözleşmenin ifası |
| Değerlendirmeniz (isterseniz) | Hizmeti iyileştirmek; yayımlanırsa adınız kısaltılarak gösterilir | Meşru menfaat |

Kampanya ve indirim mesajları yalnız ayrıca onay verirseniz gönderilir; onay vermemeniz randevu almanızı etkilemez.

### Kimlere aktarılır
Randevu sistemini sağlayan OMVILA ve onun altyapı sağlayıcıları (sunucu, SMS, WhatsApp, bildirim, takvim), yalnız hizmet için gerektiği kadar. Personel randevularını Google Takvim'de izliyorsa randevunun tarihi, hizmeti ve kısaltılmış ad (ad ve soyadın baş harfi) Google Takvim'e gider; telefon ve not gitmez. Mesajlar WhatsApp ile gönderilirse cep telefonu numarası ve mesajdaki bilgiler (ad, işletme, hizmet, randevu saati, kapora tutarı) mesaj sağlayıcısı Verimor'a ve WhatsApp'ı sağlayan Meta'ya gider; SMS seçerseniz mesajlar yurt içinden gönderilir. Meta, WhatsApp'ın işletme şartlarına göre mesajların teslim bilgisi gibi bazı verileri güvenlik ve kötüye kullanımı önleme için kendi sorumluluğunda da işleyebilir; bunun için Meta'nın gizlilik politikası geçerlidir. Hizmet Türkiye'deki sunucularda çalışır; mobil bildirim, takvim ve e-posta sağlayıcılarının sunucuları yurt dışında (ABD, AB), Meta'nınki ABD'de ve hizmet verdiği diğer ülkelerdedir; bu aktarımlar KVKK md. 9 uyarınca Kurul'un yayımladığı standart sözleşmelere dayanır. Kanunen zorunlu hallerde yetkili kurumlar.

### Ne kadar saklanır
Son randevunuzdan sonra {SAKLAMA_YIL} yıl; fatura ve muhasebe kayıtları kanuni süre kadar. Sonra silinir veya anonim hale getirilir.

### Haklarınız
KVKK md. 11'deki haklarınızı (bilgi isteme, düzeltme, silme, itiraz, tazminat) kullanmak için {SALON_EPOSTA} adresine yazabilir veya işletmeye başvurabilirsiniz. Başvurunuz en geç 30 gün içinde ücretsiz yanıtlanır.

---

## 3. Açık rıza ve ticari ileti onay metinleri

Aydınlatmadan ayrı gösterilir; kutucuk işaretsiz gelir; onay verilmemesi hizmeti engellemez.

### 3a. Açılış duyurusu (Yakında yayında formu)
Kutucuk metni (aydınlatma bağlantısı ayrı satırda):

> ☐ OMVILA'nın açılış duyurusunu e-postayla almak istiyorum.
>
> Verilerinizi nasıl işlediğimizi [KVKK aydınlatma metninde](/yasal/kvkk/) anlatıyoruz.

Kayıtla birlikte saklanacaklar: onay zamanı, onay metninin sürümü (`2026-12-03`), IP adresi (ürün sahibi kararı, T-153 güncellemesi). Her duyuru e-postasında ücretsiz "Abonelikten çık" bağlantısı.

### 3b. Salonun kampanya mesajları (müşteri)
> ☐ {MARKA}'nın kampanya ve indirim duyurularını SMS ile almak istiyorum. Onayımı istediğim zaman geri alabilirim.

v1'de kampanya gönderimi yok (T-09); metin ileride gönderim açılınca kullanılır. Gönderen salon olduğu için İYS kaydı ve onay yüklemesi salonun yükümlülüğüdür.

---

## Metin dışı yükümlülükler (karar bekleyenler)

1. **Yurt dışı aktarım.** Canlı ortam Türkiye'deki sunucularda çalışacak (ürün sahibi kararı). Kalan yurt dışı aktarımlar: Firebase (ABD), WhatsApp/Meta (ABD ve diğer ülkeler), Google Takvim (ABD), e-posta sağlayıcısı (AB) ve açılışa kadar test sunucusu (Hostinger, Almanya). Meta için karar (17.12.2026, KARAR-GUNLUGU § WhatsApp hukuk kararları K1): Meta'nın veri aktarım ekindeki SS-2, aktaran ve bildiren OMVILA. Yayındaki metinler bildirim yapılmadan "Kurum'a bildirildi" demez. Her biri için Kurul'un Türkçe standart sözleşmesi + imzadan sonra 5 iş günü içinde Kurul'a bildirim; sağlayıcı yalnız AB SCC sunuyorsa KVKK için yetmez.
2. **İYS.** Açılış duyurusu ticari iletidir. Göndermeden önce İYS'ye kayıt ve onayların 3 iş günü içinde yüklenmesi gerekir; yüklenmeyen onay geçersiz sayılır. Şahıs olarak kayıt olunup olunamayacağı İYS'ye sorulmalı.
3. **Onay kaydı.** Karar: zaman, metin sürümü ve IP saklanır (T-153 güncellenir).
4. **Veri işleme eki.** Yazıldı (19.12.2026): kullanım koşullarının parçası, `/yasal/veri-isleme-eki/` ([veri-isleme-eki-taslak.md](veri-isleme-eki-taslak.md)); OMVILA'nın veri işleyen olduğunu, alt işleyenleri ve ülkelerini sayar.
5. **İhlal planı** (72 saat içinde Kurul'a bildirim) ve **saklama-imha politikası**.
6. VERBİS: bugünkü eşiklerle (50 çalışan, 100 milyon TL bilanço altı) kayıt zorunlu değil. Ayrıntı ve kaynaklar: [kisisel-veri-envanteri.md](kisisel-veri-envanteri.md) § 9 (T-169).
