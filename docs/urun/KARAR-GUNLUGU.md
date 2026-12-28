# OMVILA karar günlüğü

Eski hesaptaki tasarım sohbetinde alınan kararlar, gerekçeleri ve çalışma tercihleri. Teslim notları "ne"yi anlatır; bu dosya "neden"i ve "nasıl çalışıyoruz"u anlatır. Yeni oturum bu dosyayı teslim notlarıyla birlikte okumalı.

## Ürün kararları

| Karar | Gerekçe / not |
|---|---|
| **Online ödeme yok.** Kapora müşteriden salonun IBAN'ına havale ile alınır; uygulama kart bilgisi istemez, ödeme almaz. | Sektörde online ödeme az kullanılıyor; müşteriler IBAN'a havale ya da nakit ödüyor (Kasım 2026 kararı). Daha önce tasarımda iyzico alt üye işyeri / kartla kapora vardı; tamamen çıkarıldı. |
| Kapora akışı: randevu oluşur → müşteriye IBAN, alıcı, tutar, açıklama kodu (OMV-xxxx) gösterilir → müşteri "Havaleyi yaptım" der → salon "Kapora geldi" ile işaretler. Süre dolarsa otomatik iptal. | Banka entegrasyonu yok; eşleştirmeyi salon elle yapar. Açıklama kodu eşleştirmeyi kolaylaştırır. |
| Havale süresi varsayılan **2 saat**, salon 1 / 2 / 4 saat seçebilir. | Tasarımda varsayım olarak konuldu; kullanıcı onayı bekliyor. |
| **Abonelik** (salon → OMVILA): kartla otomatik çekim **ve** havale/EFT seçeneği (açıklama ABN-…). Havale platform panelinde banka hareketiyle elle eşleştirilir. | Kullanıcı "Havale/EFT seçeneği de ekle" dedi; kart kaldırılmadı, yanına eklendi. |
| "Kartla, salonda" ödemesi kalabilir. | Salonun kendi POS'u; OMVILA üzerinden ödeme değil. |
| Randevu durumları: Draft, PendingApproval, Confirmed, CheckedIn, Completed, Cancelled, NoShow. "Kapora bekleniyor" ayrı durum değil, türetilmiş gösterim. | Backend durum makinesiyle uyum. |
| Onay süresi 120 dk; dolarsa "iptal" (asla "reddedildi" denmez). | Müşteriye suçlayıcı olmayan dil. |
| Müşteri iptalde neden seçmek zorunda; iptal ve saat değişikliğinin ayrı son süreleri var. | |
| Bekleme listesinde açılan saat 15 dk tutulur. | |
| Salon keşfi yok; müşteri salonu bağlantı veya QR ile ekler. | Ürün pazar yeri değil, salonun kendi aracı. |
| WhatsApp v1'de, yalnız işlem mesajı için. Kanallar SMS, push, e-posta, WhatsApp. | 6 Aralık 2026'da v2'ye ertelenmişti; ürün sahibi 11 Aralık 2026'da v1'e aldı. Rakiplerin çoğu hatırlatmayı WhatsApp'tan gönderiyor. Ayrıntı § WhatsApp kararları. |
| Sağlık verisi tutulmaz; doğum tarihi yerine yalnız doğum yılı. Telefon maskesi yalnız Personel rolünde. | KVKK riski. |
| Prim, randevu Completed olunca doğar. | |

## Tasarım kararları

- Her ekranın açık ve koyu ("Koyu") hali var; koyu kopyalar tuvalde sağda durur.
- Tuvaller **akışa göre satırlara** dizilir (salon panelinde başlayan düzen tüm tuvallere uygulandı). Her satırın üstünde başlık notu var.
- Listesi olan her ekranın **boş hali** var ve dolu ekranın hemen sağında durur (ör. müşteri ana ekranı ilk giriş, paketlerim boş, kapalı gün). Boş ekranda sahte sayı, sayaç veya rozet yok.
- Renkler yalnız semantik tokenlarla; ham palet kullanılmaz. `zemin-vurgu-yumusak` üzerindeki metin `metin-vurgu` tokenını kullanır (koyu temadaki kontrast hatası bu yüzden eklendi).
- Hareket tokenları (`--sure-*`, `--egri-*`) ve azaltılmış hareket kuralı tasarım sistemlerinde.
- Mobilde küçük buton ve çiplerin dokunma alanı 44 px; panelde dokunmatik ekranda aynı kural. Panelin tablet kırılımları 1199 ve 899 px.
- Tanıtım sitesinde **uydurma iddia yok**: sahte sayı, müşteri yorumu, marka logosu kullanılmaz. "En çok seçilen" gibi kanıtsız ifadeler yerine "Önerilen" kullanıldı. KDV gibi bilinmeyen bilgiler köşeli parantezli yer tutucu.
- Sitenin menüsündeki Özellikler / Nasıl çalışır aynı sayfada bölüme kaydırır.
- Bilinmeyen değerler her yerde aynı yer tutucuyla yazılır: [AYLIK FİYAT], [FİYAT], [PLAN SINIRI], [DENEME KONTÖRÜ], [KDV NOTU], [OMVILA ŞİRKET UNVANI], [OMVILA IBAN]. Değer gelince hepsi birlikte değiştirilir.

### Tanıtım sitesi yenilemesi (3 Aralık 2026)

Gerekçe ve ayrıntı: [rakip site araştırması](../tanitim/rakip-site-arastirmasi.md) § 9.
- Açılış başlığı "Saatiniz boş kalmasın"; slogan "Her randevu tek yerde." logo yanında ve alt bilgide.
- Açılışta "Örnek sayfayı aç": canlıda gerçek kişi içermeyen demo salon; talepleri kimseye SMS göndermez (demo kipi ayrı geliştirme işi).
- Planlar işletme büyüklüğüne (personel, şube) göre ayrılır, özellik kapatılmaz. "Öncelikli destek" kaldırılır.
- Fiyat büyük rakamla KDV hariç, altında küçük "KDV dahil" tutar. Fiyatlar sayfasında ilk aşamada SMS maliyet hesaplayıcısı.
- **Görsel yön A: sakin ürün vitrini** (3 Aralık 2026). Tuvalde üç yön çalışıldı (A sakin ürün vitrini, B editoryal fotoğraf, C koyu marka blokları); ürün sahibi A'yı seçti, B ve C tuvalden kaldırıldı. Görseller gerçek ürün ekranları; fotoğraf ve koyu tam genişlik bloklar yok (marka zemini yalnız deneme şeridinde ve alt bilgide). Hafif hareket (açılışta giriş, kaydırınca belirme, yapışkan menü) eklendi; azaltılmış harekette kapalı. Uygulama [PR #255](https://github.com/sefabarlas/omvila/pull/255), varsayımlar T-152.
- İkinci aşama sayfalar sırayla: kapora → işletme türü sayfaları → müşteriler için.

### Yakında yayında (3 Aralık 2026)

- Açılışa kadar `omvila.com.tr` "Yakında yayında" sayfasını gösterir: tanıtım sitesinin diliyle tek ekran, başlık "Saatiniz boş kalmasın", slogan "Her randevu tek yerde." alt bilgide (sitedeki başlık ve sloganla aynı, ayrı bir slogan yazılmadı).
- Sayfada "Haber al" e-posta formu var. Onay kutusu zorunlu, çift onay yok. Adres yalnız açılış duyurusu için kullanılır. Onayın ispatı için (KVKK, 6563) onay zamanı, gösterilen metnin sürümü ve IP adresi saklanır; bu onay kaydı yalnız ispat için 3 yıl tutulur, sonra silinir. Tarayıcı bilgisi tutulmaz (ürün sahibi kararı 2026-12-03; önce "IP tutulmaz" denmişti).
- Üretim ortamı kurulana kadar `omvila.com.tr` ve `www` test sunucusundan sunulur (Cloudflare A kaydı, Netlify'daki eski sayfanın yerine). Formdan gelen gerçek adresler test veritabanına yazılır; bu, test ortamındaki "gerçek kişi verisi yok" kuralına bilerek tanınmış bir istisnadır. Üretime geçişte adresler taşınır ve test ortamından silinir. (23 Aralık 2026: tek kayıt ürün sahibinindi, taşınmadan silindi.)
- Onay kutucuğu yalnız rıza beyanıdır ("OMVILA'nın açılış duyurusunu e-postayla almak istiyorum."); aydınlatma bağlantısı kutucuğun dışında durur (Kurul ilke kararı 2026/347). Veri sorumlusu, şirket kurulana kadar ürün sahibinin şahsıdır; adı ve adresi depoda yazılmaz, sunucudaki ortam dosyasından gelir.
- Canlı ortam Türkiye'deki sunucularda çalışır (yurt dışı aktarımı azaltmak için).
- Uygulama [PR #259](https://github.com/sefabarlas/omvila/pull/259) ve [PR #260](https://github.com/sefabarlas/omvila/pull/260); varsayımlar T-153 (onaylandı). KVKK metinleri: [docs/hukuk/aydinlatma-taslak.md](../hukuk/aydinlatma-taslak.md).

## Yazılım kararları (Kasım 2026)

- Eski backend bırakıldı; **.NET ile sıfırdan** yazılacak.
- Mobil uygulamalar Flutter. Web panellerin çatısı henüz seçilmedi.
- Kodun tamamı yapay zekâ ajanlarıyla yazılacak; bu yüzden önce kurallar, CLAUDE.md / AGENTS.md dosyaları, alan modeli ve OpenAPI sözleşmesi hazırlanacak.
- Önerilen yaklaşım: sözleşme önce (contracts/openapi.yaml tek doğru kaynak), modüler monolit + PostgreSQL + zamanlanmış iş kuyruğu, monorepo, dikey dilimlerle ilerleme (bkz. YAZILIM-OTURUMU-ILK-MESAJ.md).
- Tasarım ve yazılım ayrı oturumlarda yürür.

## Yer tutucu kararları (Aralık 2026, S-14)

- **Alan adı `omvila.com.tr`; rezervasyon çıplak alan adında, tanıtım sitesiyle aynı kökte** (2 Aralık 2026; 19 Aralık 2026'da yeniden). Rezervasyon sayfası ve SMS/WhatsApp bağlantıları `omvila.com.tr/{salon}`, `/r/{kod}`, `/b/{kod}`, `/d/{kod}`. Tanıtım sitesi de çıplak alan adında (`/`, `/fiyatlar/`, `/yasal/…`; `www` köke yönlenir); kenardaki Caddy tanıtım sitesinin yollarını tek tek sayar, geri kalan her yol rezervasyona gider. Tanıtım sitesinin üst düzey yolları ve müşteri uygulamasının ekran yolları salon adı olamaz (ayrılmış adlar; `scripts/check_kok_yollari.py` listelerin eşitliğini denetler). Panel `salon.omvila.com.tr`. Test ortamında aynı düzen `www.test.omvila.com.tr`'de. Geçmiş: 2 Aralık'ta çıplak alan adı seçilmişti; 6 Aralık'ta rezervasyon `r.omvila.com.tr` alt alan adına alındı (`randevu.` onay SMS'ini tek kontörün dışına taşıdığı için kısa `r.`); ürün sahibi 19 Aralık'ta, bağlantı bir kez dağıldıktan sonra değiştirilemeyeceği için açılıştan önce `r.`'yi tümüyle bıraktı. `r.omvila.com.tr` ve `r.test.omvila.com.tr` eski bağlantılar için köke 301 ile yönlenir; bağlantı içeren WhatsApp şablonları yeni adresle yeniden onaya gider. Çıplak alan adı bağlantıyı `r.`'ye göre 2 karakter kısaltır; SMS şablonları yine tek kontöre sığar. Müşteri uygulaması `omvila.com.tr`, eski `r.omvila.com.tr` ve kısa `omvila.com` bağlantılarını tanır. Kök alan adı 19 Aralık'ta canlıya çevrildi; ürün sahibi aynı gün açılışa kadar da Yakında sayfası yerine tam tanıtım sitesinin (Fiyatlar dahil) gösterilmesini seçti. `SITE_YAKINDA` canlıda tanımlı değildir; yalnız acil geri dönüş anahtarı olarak kalır.
- **KDV oranı %20** (2 Aralık 2026); abonelik faturasında uygulanır. Fiyatın KDV dahil mi hariç mi gösterileceği fiyat kararıyla verilir.
- **OMVILA banka hesabı** canlı ortamın yapılandırmasına girer (depoya girmez). 15 Aralık 2026'dan beri canlıda yalnız bu iş için kullanılan bireysel hesap bağlı; şirket ticari hesabı açılınca değer değiştirilir.
- **Fiyatlar** (2 Aralık 2026; [rakip araştırması](../fiyatlandirma/rakip-arastirmasi.md) önerisi onaylandı). Orta segment; fiyatlar KDV hariç, yıllık ödeme 10 ay bedeli:
  - Tekil: 549 TL/ay, 5.490 TL/yıl; 1 personel, 1 şube.
  - Salon: 1.290 TL/ay, 12.900 TL/yıl; 10 personel, 1 şube.
  - Salon Plus: 2.490 TL/ay, 24.900 TL/yıl; sınırsız personel, 2 şube; ek şube 990 TL/ay.
  - SMS kontörü: 1.000 = 349 TL, 5.000 = 1.490 TL, 20.000 = 4.990 TL.
    - **Kontör fiyatları değişmez** (ürün sahibi kararı, 24 Aralık 2026). Mutlucell'den 10.000 SMS 999 TL'ye alınınca (vergilerin dahil olup olmadığı teyit edilmedi) paketleri 299 / 1.190 / 3.990 TL'ye indirmek değerlendirildi, yapılmadı: Mutlucell'in zam yapacağı varsayılıyor. Liste fiyatına %30 zam varsayımıyla 10.000'lik alımda (KDV hariç yaklaşık 0,24 TL/SMS) brüt marj şimdiki fiyatlarla %31 / %19 / %3, indirimli fiyatlarla %19 / -%2 / -%21 olurdu. Yeni tarife açıklanınca yeniden bakılır; zam yaklaşık %34'ü aşarsa 20.000'lik paket 10.000'lik alımla zarar eder.
  - Deneme 14 gün, Salon Plus olarak; 200 deneme kontörü.
    - **Açılış kampanyası** (ürün sahibi kararı, 24 Aralık 2026): 31 Ocak 2027'ye kadar kaydolan salona 30 gün deneme ve 400 SMS. Platform panelindeki deneme kampanyasıyla verilir (T-188); 26 Aralık'a yetişmezse `TrialDays` ve `TrialCredits` geçici olarak değiştirilir. Fiyat indirimi yok.
- Planlara aylık SMS dahil edilmedi (yükleme işi yok). Plan özelliklerinin (kapıda sıra, bekleme listesi, paketler, şubeler arası rapor) plana göre kapatılması ayrı karar: şu an planları yalnız personel ve şube sınırı ayırıyor.
- Fiyatlar veridir: canlıda platform panelinden girilir, kodda yazılmaz.

## Çalışma tercihleri

- İletişim Türkçe.
- Kullanıcı gece boyu bırakılan işlerde Claude'un kendi kararıyla ilerlemesini, varsayımları sonunda bildirmesini istiyor; geri dönüşü zor kararlarda sorulur.
- İş bitince son kontrol yapılır (ekranlar render edilip gözle bakılır, taşma ve kontrast kontrol edilir).
- Yayınlarken yalnız değişen dosyalar gönderilir; önce sürüm kontrol edilir ki kullanıcının tuvalde yaptığı düzenlemeler ezilmesin.
- Bir karar değişince (ör. online ödemenin kaldırılması) tüm yüzeyler birlikte güncellenir: uygulamalar, paneller, bildirim şablonları, site, tasarım sistemi README'leri ve teslim notları.

## Faz C kararları (8 Aralık 2026)

Ürün sahibi yol haritasındaki sekiz fikri değerlendirdi. Sıra ve kapsam notları [yol-haritasi.md](yol-haritasi.md) § Faz C'dedir; A7 (prototip testi) sırayı değiştirebilir.

| Fikir | Karar | Gerekçe / not |
|---|---|---|
| C1 Tekrar randevu listesi | Onaylandı, sıra 1; Dilim 7 olarak uygulandı ve ürün sahibince kapatıldı (9 Aralık 2026) | En ucuz kazanç; veri (`LastVisitOn`) hazır. Mesaj gitmez, salon arar; bu yüzden İYS gerekmez. Dilim belgesindeki varsayımlar kapanışla onaylandı |
| C5 Rezervasyon düğmesi ve paylaşım görselleri | Onaylandı, sıra 2 | Bağlantı/QR kuralını güçlendirir. Hikâye görseli tasarımı hazır |
| C6 Sadakat kartı | Onaylandı, sıra 3 | Ödeme yok. İlerleme yalnız ekranda; SMS/push ile hatırlatılmaz (kampanya iletisi) |
| C4 Hediye çeki | Onaylandı, sıra 4; Dilim 9 olarak uygulandı. Tasarım ve T-174 kuralları ürün sahibince onaylandı (11 Aralık 2026) | Yalnız salonda satış ve kullanım (kural 1). Rakipteki online hediye kartı satışı yapılmaz. Onaylanan kurallar: geçerlilik 180/365/730 gün, tutar 50–50.000 ₺, kısmi kullanım, bir randevuda en çok 2 çek, hamiline kod, satış günü tahsilat, bildirim yok ([T-174](../acik-sorular.md)). Hukuk teyidi H-06 açık |
| C3 Ürün satışı ve stok | Onaylandı, sıra 5; Dilim 11 olarak uygulanıyor. Tasarım ve T-175 kuralları ürün sahibince onaylandı (12 Aralık 2026) | Salonlar ürün satıyor; büyük iş olduğu için hızlı kazançlardan sonra. Yalnız salonda satış (kural 1); online satış, fiş/fatura yok. Onaylanan kurallar: Kasa › Ürünler alt sayfası, katalog ve fiyat marka geneli, stok şube başına ve eksiye düşebilir, azalma eşiği varsayılan 3 ve bildirim yok, iki satış yolu (Tamamla ve ödeme al, randevusuz Ürün sat), hediye çeki/paket/sadakat ürünü ödemez, satış primi ürün oranı yoksa personel oranı, süresiz iade ve stoka geri ekleme, indirim yok, `product.manage` ve `stock.manage` izinleri ([T-175](../acik-sorular.md)) |
| C2 Paralel kalem | Onaylandı, sıra 6 | Güzellik salonu ve spa ihtiyacı; müsaitlik motorunun çekirdeğini değiştirdiği için en son |
| C7 Birden çok markaya üyelik (S-16) | Ertelendi | Çok şubeli zincir tek markada destekleniyor; ayrı markalar için gerçek talep görülmedi. Kiracı izolasyonuna dokunur |
| C8 Müşteri fotoğrafı (S-28) | Önce/sonra fotoğrafı reddedildi; profil resmi ertelendi | Önce/sonra (cilt, epilasyon, dövme…) sağlık verisine kayar, kural 4. Profil resmi hukukçu görüşünden (H-02) sonra yeniden değerlendirilir; o zamana kadar müşteri fotoğrafı "tutulmayan veri"dir (guvenlik-kvkk.md) |

## Canlıya hazırlık kararları (Aralık 2026)

| Karar | Gerekçe / not |
|---|---|
| **A2 izleme ve hata takibi onaylandı** (11 Aralık 2026). Kendi sunucumuzda OpenTelemetry Collector, Prometheus, Loki, Alertmanager, Grafana; uyarılar e-postayla; iki sunucu birbirinin erişilebilirliğini denetler. İz (trace) ve tarayıcı/mobil hata bildirimi v1'de yok. | Veri yurt dışına çıkmaz, harici SaaS yok (ADR-0011, T-10 hedefi 8 Aralık 2026). Araç seçimi ve kaynak ölçüsü [ADR-0012](../mimari/adr/0012-izleme-ve-hata-takibi.md). |
| **Grafana alt alan adında açılır** (11 Aralık 2026). Canlıda `grafana.omvila.com.tr`, testte `grafana.test.omvila.com.tr`; tek koruma Grafana'nın kendi girişi (önde basic auth ve IP kısıtı yok; kayıt ve anonim erişim kapalı, kaba kuvvet koruması açık). ADR-0012'deki "yalnız SSH tüneli" kararının yerine geçer; tünel yedek yol olarak kalır. | Ekip panoya tarayıcıdan bakabilsin; canlıdaki dağıtım anahtarı tünel açamaz. Risk (giriş sayfası açık) uzun, rastgele yönetici parolası ve Grafana'nın kilidiyle kabul edildi. Canlıda A kaydı ürün sahibince Cloudflare'de eklenir (proxy kapalı). |
| **Salon yönetimi OMVILA İşletme'de (A8, Dilim 10) onaylandı** (11 Aralık 2026). Ekranlar uygulamada yerel Flutter; salon paneli telefona uyarlanmaz, WebView yok (S-29). Beş sekme kalır, Profil sekmesi Menü olur (S-30). CSV, birleştirme, KVKK işlemleri, Google Takvim, rol matrisi ve ikinci şube webde kalır (S-31). Parça 1 (telefonla kayıt ve kurulum) canlıya çıkış koşuludur (S-32). | Çoğu salonda bilgisayar yok; bugün bilgisayarı olmayan salon hesap açamıyor. Uçlar ve izinler panelle aynı, yeni uç gerekmez |
| **Ürün satışı ve stok OMVILA İşletme'de de yapılır** (12 Aralık 2026). Dilim 11'in panel ekranlarının tamamı (Ürünler, ürün ekle ve düzenle, stok girişi ve çıkışı, sayım, Ürün sat, Tamamla ve ödeme al'da ürün, ürün iadesi) uygulamaya da gelir; dilim belgesindeki "uygulamada ürün ekranları yok" kapsam dışı maddesinin yerine geçer. Kamerayla barkod okuma yok. | Salon ürünü tezgâhta, telefonla satıyor; A8'in "bilgisayarı olmayan salon" gerekçesi ürün satışı için de geçerli. Uçlar ve izinler panelle aynı, yeni uç gerekmez |
| **SMS sağlayıcısı Mutlucell** (15 Aralık 2026; T-03). 10 Aralık'taki Verimor kararının yerine geçer. OMVILA başlığı Mutlucell'de onaylandı, gerçek SMS test sunucusundan gönderildi. Adaptör `Sms:Provider=Mutlucell`; Verimor SMS adaptörü yedek olarak kalır. WhatsApp sağlayıcısı değişmez (Verimor, § WhatsApp kararları). Canlıda SMS 15 Aralık 2026'da açıldı (`SMS_PROVIDER=Mutlucell`); doğrulama kodu canlıdan gerçek telefona ulaştı (T-177). | Verimor OMVILA başlığını reddetti (14 Aralık 2026): ticari unvanı gösteren esnaf ve sanatkârlar sicil belgesi istedi, vergi levhası yetmedi. Mutlucell başvuruyu vergi levhasıyla kabul etti. Mutlucell teslim raporunu web kancasıyla vermez, sorguyla alınır (#522) |
| **OMVILA İşletme'de hesap silme** (17 Aralık 2026; R1, T-179). Menü › Hesap › "Hesabı sil", doğrulama koduyla. Personel kendi üyeliğini bitirir: o markadaki erişimi kapanır, giriş bilgileri silinir; marka verisine dokunulmaz. İşletme sahibi anında silmez; "işletmeyi kapatma talebi" gönderir, talep platform ekibine düşer ve sahibe e-postayla bilgi gider. | Apple 5.1.1(v) ve Play: hesap açılabilen uygulama hesabı uygulamadan silebilmeli. Sahipte anında silme yok: abonelik, yasal saklama süreleri ve müşteri verisinin salona ait olması. Platform tarafı da ürün sahibince olduğu gibi onaylandı (17 Aralık 2026): talep doğrulama koduyla gönderilir, platform onay kuyruğunda "Kapatma talebi" sekmesine düşer ve sahibe "talebiniz alındı" e-postası gider; onayda abonelik `Cancelled` olur, mevcut salt okunur ve `CancelledArchiveDays` sonra arşiv yolu işler, sahibe iptal e-postası gider; ekip neden yazarak reddedebilir. Sahibin kendi giriş kaydının anonimleşmesi v1'de yok (T-179 (5)). |
| **OMVILA ekibine iş bildirimleri** (19 Aralık 2026; T-180). Yeni işletme kaydında, havale bildiriminde, SMS başlığı başvurusunda ve işletmeyi kapatma talebinde ekibe anında e-posta gider (`Platform:OpsAlertEmail`). Abonelik salt okunura geçince veya iptal edilince ve her sabah "kurulumda takılan işletmeler" listesiyle de e-posta gider. Kayıt, kayıp ve takılanlar e-postalarında sahibin adı ve telefonu yazılır. Push, SMS ve panelde zil yok; günlük onay kuyruğu özeti yine yok. | Açılışın ilk haftalarında yeni salonları anında görmek ve kurulumda takılanı aramak; havalesi bekleyen salonu bekletmemek; ödemeyen salonu kaybetmeden önce aramak. T-116'daki "ekibe bildirim yok" kararının yerine. Teknik uyarılar Alertmanager'da kalır. |
| **OMVILA İşletme'de şube seçici ve şube ekleme** (19 Aralık 2026; #492). Uygulama artık hep ilk şubeyi göstermez: birden çok şubeye erişen kullanıcı Bugün başlığındaki şube adından şube seçer, seçim cihazda hatırlanır ve şubeye bağlı bütün ekranlar (takvim, yeni randevu, kasa, sıra, bekleme, ürünler, raporlar, ayarlar) seçili şubeyi gösterir. İşletme sahibi (settings.manage) şube seçimi ve İşletme bilgileri'nden "Şube ekle" ile şube açar; saatler ve fiyatlar seçili şubeden kopyalanır veya sonra girilir, plan sınırında uyarı çıkar. S-31'deki "ikinci şube ekleme webde kalır" maddesinin yerine geçer. | Çok şubeli işletme uygulamada ikinci şubesini hiç göremiyordu; API ve panel çok şubeyi zaten destekliyor, sözleşme değişmez. Ek şube ücreti şeridi S-14'e kadar yok (T-42 (7)). |

## Bekleyen işler

- Yer tutucuların gerçek değerleri.
- Tanıtım sitesinin yasal sayfaları (KVKK, kullanım koşulları, iletişim).
- SSS, hesap silme ve kapora/iade metinleri için hukuk kontrolü.
- 3–4 salon sahibi ve birkaç müşteriyle prototip testi.
- Backend açık sorular notu (yazılım oturumunda alan modeliyle birlikte ele alınacak).

## WhatsApp kararları (11–12 Aralık 2026)

6 Aralık'ta v2'ye ertelenen WhatsApp bildirimleri ürün sahibi kararıyla v1'e alındı. Sıra ve durum [yol-haritasi.md](yol-haritasi.md) A10'da, varsayımlar [acik-sorular.md](../acik-sorular.md) T-176'te.

- **Sağlayıcı Verimor.** SMS ile aynı hesap; Verimor mesajı Connexease aracılığıyla Meta Cloud API'ye iletir. Gönderim `wapi.verimor.com.tr` REST API'siyle (`X-API-Key`), yalnız OTP ve hizmet (utility) şablonu; pazarlama şablonu API'den gönderilemez.
- **Ücret SMS kredisinden düşer.** Verimor fiyat listesi (Aralık 2026), Türkiye: doğrulama 1, hizmet 1, pazarlama 13 kredi/mesaj; WhatsApp'ı olmayan veya mesajı alamayan alıcının kredisi iade edilir. Hizmet mesajı bir SMS ile aynı fiyatta olduğundan kontör modeli (S-14) değişmez: bir WhatsApp mesajı salonun kontöründen bir kontör düşer (varsayım, T-176).
- **Tek OMVILA hesabı.** Mesajlar OMVILA'nın WhatsApp hesabından, görünen ad "OMVILA" ile gider; salon adı metnin içindedir. Salonlar kendi numarasını bağlamaz. Hesap, Meta'nın atadığı sanal numarayla açıldı; kendi numaraya geçiş ayrı karardır.
- **Yalnız işlem mesajı.** Randevu ve kapora bildirimleri Meta onaylı hizmet şablonlarıyla gider (metinler [bildirimler.md](../standartlar/bildirimler.md) § WhatsApp şablonları). Kampanya, pazarlama ve serbest sohbet yoktur.
- **Kapora mesajları da WhatsApp'tan gider** (12 Aralık 2026). Push denenmez: önce WhatsApp, teslim edilmezse SMS. Gerekçe: WhatsApp teslimi raporlanır, teslim edilmeyenin kredisi iade edilir, müşteri tek ücret öder.
- **Canlıya WhatsApp ile çıkılır, SMS kapalı yedektir** (ürün sahibi kararı, 14 Aralık 2026). Gerekçe: SMS gönderici başlığının onayı gecikiyor, açılış onu beklemesin. SMS silinmez; adaptör ve şablonlar durur, başlık onaylanınca ayarla açılır. Başlık başvurusu sürer. Doğrulama kodu da WhatsApp'tan gider; 12 Aralık'taki "kod SMS'te kalır" kararı değişti. Verimor API'sinde kod için ayrı uç var (`POST /v1/messages/otp`, doğrulama şablonu, öncelikli kuyruk). Açık konular T-177'de.
- **Açılış SMS ile yapılır; WhatsApp açılıştan sonra açılır** (ürün sahibi kararı, 23 Aralık 2026; geçici). 14 Aralık'taki "canlıya WhatsApp ile çıkılır" kararının yalnız açılış kısmının yerine geçer; hedef değişmedi: WhatsApp ana kanal, SMS yedek. Gerekçe: Verimor WhatsApp için onaylı SMS başlığı gerekmediğini yazılı teyit etti (22 Aralık 2026, destek kaydı 506149), ama Meta işletme doğrulaması hâlâ değerlendirmede ve 20 Aralık'ta giriş kodu Meta'nın 131037 hatasıyla (görünen ad onayı) gönderilemedi. WhatsApp'ı açma koşulu: doğrulama tamam, görünen ad onaylı, giriş kodu gerçek telefona WhatsApp'tan ulaşmış ([canli-ortam.md](../mimari/canli-ortam.md) § WhatsApp'ı açma). O zamana kadar kod ve bildirim yalnız SMS'ten gider, metinlerde WhatsApp vaat edilmez.
- **Kapora isteği ulaşmadıysa randevu iptal edilmez** (ürün sahibi kararı, 14 Aralık 2026). İstek hiçbir kanaldan teslim edilemediyse havale süresi dolsa da otomatik iptal çalışmaz; salona "müşteriyi arayın" uyarısı gösterilir. Gerekçe: müşteri haberi olmadığı bir ödeme yüzünden randevusunu kaybetmesin.
- **SMS'te kalanlar:** "sıra yaklaştı"; SMS kapalıyken gönderilmez (ürün sahibi kararı, 14 Aralık 2026; T-177).
- **Değerlendirme daveti yalnız push ile gider** (ürün sahibi kararı, 15 Aralık 2026). SMS açık olsa da SMS'e düşmez, WhatsApp'a da geçmez: davet yalnız OMVILA uygulaması olan müşteriye gider, push ulaşmazsa düşer. 14 Aralık'taki "SMS'te kalır, SMS kapalıyken yalnız push" kararının yerine geçer. Gerekçe: salonun kontörü davete harcanmasın; WhatsApp'ta Meta geri bildirim isteğini pazarlama sayabilir (13 kredi, API'den gönderilemez, ürün kuralı 3).
- **Meta tarafı (12 Aralık 2026):** işletme portföyü "Omvila" açıldı, işletme bilgileri vergi levhasıyla girildi, `omvila.com.tr` DNS kaydıyla doğrulandı, WhatsApp hesabı Verimor'a bağlandı. 16 Aralık 2026: numara +1 555-936-2707 bağlı, görünen ad "Omvila", kalite yüksek, sınır günde 250 müşteri; 11 hizmet şablonu ve `giris_kodu` onaylı; işletme doğrulaması başvurusu yapıldı (değerlendirmede, yaklaşık 2 iş günü); portföye ikinci yönetici eklendi. Meta'nın WhatsApp Yöneticisi portföy kullanıcılarıyla açılmıyor (hesap Verimor üzerinden kuruldu); şablonlar Verimor panelinden izlenir, hesabın sahipliği Verimor'a soruldu. Tanıtım sitesinin iletişim sayfası vergi levhasıyla eşitlendi (Meta siteyle belgeyi karşılaştırır).
- **Önce tasarım:** müşteriye WhatsApp bildirimi onayı (Meta opt-in politikası), bildirim ayarlarında kanal, şablon metinleri tuvale girer; kod sahte sağlayıcıyla tasarımı beklemeden başlayabilir, görünen kısım beklemez.

### WhatsApp hukuk kararları (17 Aralık 2026; H-01, H-07)

Hukukçu yokken ürün sahibi ve ajan birlikte verdi; mevzuat ve Meta'nın yayımlanmış şartlarına dayanır, hukuk görüşü değildir. İlk hukukçu görüşmesinde "Kabul edilen riskler" sorulur ([kisisel-veri-envanteri.md](../hukuk/kisisel-veri-envanteri.md) § 10).

- **K1. Meta'ya aktarım Türkiye standart sözleşmesine dayanır; eksik imza riski ürün sahibince üstlenildi.** Meta'nın WhatsApp Business veri aktarım eki (`whatsapp.com/legal/DTA`, son güncelleme 22.08.2025), Türkiye mevzuatına tabi verinin aktarımını Kurul'un 04.06.2024 tarihli 2024/959 sayılı kararıyla yayımlanan standart sözleşmeye bağlar: veri sorumlusundan veri işleyene (SS-2); aktaran şartları kabul eden işletme (OMVILA), alan WhatsApp LLC; şartların kabulü iki tarafın imzası sayılır, başlangıç tarihi kabul tarihidir. **Ancak** Kurum'un 05.02.2025 duyurusu iki tarafın Türk Borçlar Kanunu'na uygun imzasını Türkçe metin üzerinde, imza tarihlerini ve imzacıların yetki belgelerini (yabancı belgede apostil ve noter onaylı çeviri) şart koşar; birinin imzası yoksa sözleşme geçerli sayılmaz. WhatsApp LLC'nin imzalı Türkçe metni elimizde yok. **Karar (ürün sahibi, 17.12.2026):** risk alınır, canlıya WhatsApp ile çıkış kararı (14.12.2026) sürer. Azaltma: (a) Meta'dan ve Verimor/Connexease'den WhatsApp LLC imzalı Türkçe SS-2 ve yetki belgesi yazılı istenir, yazışma saklanır; (b) OMVILA SS-2'yi değiştirmeden doldurup imzalar, Meta'nın ekini ve kabul tarihini ekleyerek imzadan sonraki 5 iş günü içinde Standart Sözleşme Bildirim Modülü'nden (`standartsozlesme.kvkk.gov.tr`) iyi niyet bildirimi yapar (Kurum geçersiz sayabilir); (c) metinler aktarımın Meta'nın şartlarındaki standart sözleşme hükümlerine dayandığını söyler, "Kurum'a bildirildi" veya "KVKK uyumlu" demez; (d) imzalı metin gelirse yeniden bildirilir; Meta imza vermezse ve Kurum'dan olumsuz yanıt gelirse WhatsApp ayarı kapatılır, SMS (Mutlucell, canlıda açık) tek kanal olur. Verimor yurt içinde olduğundan yurt dışı aktarım sözleşmesi gerekmez, veri işleme sözleşmesi yeter. Salonlar ayrı sözleşme imzalamaz: salonla yapılan veri işleme eki alt işleyenleri (Verimor, Meta) ve bu aktarımı açıkça sayar.
- **K2. Randevu, hatırlatma, kapora ve doğrulama kodu mesajları bilgilendirme mesajıdır;** İYS kaydı ve ticari ileti onayı gerekmez. SMS için de aynısı geçerli. Kural: hiçbir şablonda indirim, kampanya, yeni hizmet tanıtımı veya böyle bir bağlantı yer almaz; yer alırsa mesaj ticari iletiye döner ve İYS gerekir. Şablonlar Meta'da "Utility" kategorisinde kalır (değerlendirme daveti bu yüzden WhatsApp'a geçmez, § WhatsApp kararları).
- **K3. WhatsApp onayı bir kanal tercihidir, açık rıza değildir.** Mesaj göndermenin hukuki sebebi sözleşmenin ifasıdır (md. 5/2-c). Rezervasyon formunda ve uygulama kaydında telefon alanının yanında, gönder butonundan önce şu bilgi durur: randevu bildirimleri {MARKA} adına OMVILA tarafından WhatsApp ile gönderilir; müşteri SMS'i seçebilir. Formu göndermek Meta'nın istediği onaydır (işletme adı ve kanal açıkça yazılı); onay, metin sürümüyle `consent_records`'a kanal tercihi olarak yazılır, kampanya onayıyla aynı kutuda olmaz, "açık rıza" denmez ve yurt dışı aktarımın dayanağı sayılmaz. Panelden ve OMVILA İşletme'den elle eklenen müşteride müşteriyi bilgilendirme salonun yükümlülüğüdür: kullanım koşullarına madde girer, müşteri ekleme formunda telefon alanının altında kısa not durur. Doğrulama kodunda giriş ekranındaki "kod WhatsApp ile gönderilir, SMS ile al" bilgisi yeter (kodu kişi kendisi ister). Görünen kısımlar önce tasarıma girer. **Ek (ürün sahibi, 19.12.2026):** kanal seçimi müşteride kalır (yurt dışı aktarımdan kaçınma yolu ve Meta opt-in); salon marka düzeyinde WhatsApp'ı kapatabilir (SMS açıkken), bildirim türü başına kanal seçimi v1'de yok. Tasarım onaylandı (acik-sorular.md T-176 (8)(c)).
- **K4. Aydınlatma metinleri güncellenir** ([aydinlatma-taslak.md](../hukuk/aydinlatma-taslak.md), sürüm 2026-12-17): OMVILA'nın metnine WhatsApp ile giden doğrulama kodu (veri sorumlusu OMVILA; salon kullanıcıları ve müşteri uygulaması) ve Meta yurt dışı aktarımı; iki metinde Meta'nın konumu "ABD ve hizmet verdiği diğer ülkeler", Meta'nın bazı verileri kendi şartlarına göre kendi amaçlarıyla da işleyebileceği, SMS seçeneği ve aktarımın dayanağı (standart sözleşme). "Kurum'a bildirildi" ifadesi bildirim yapılmadan yayımlanmaz.
- **Kabul edilen riskler:** (1) Salon müşteri verisinde OMVILA veri işleyendir; doğru tür SS-3 (işleyenden işleyene) olabilir, Meta'nın eki yalnız SS-2'yi kurar. (2) WhatsApp LLC'nin imzası yok; Kurum'un ölçütüne göre sözleşme geçersiz sayılabilir, aktarım md. 9'a aykırı ve bildirim eksik görülebilir (md. 18 idari para cezası; şikâyet veya ihlalle açılır). Ürün sahibi bu riski 17.12.2026'da bilerek üstlendi (K1 (a)–(d)). (3) Formu göndermenin Meta'nın onay politikasına yettiği. (4) 12 Aralık'ta şartlar kabul edildikten sonra bildirim yapılana kadar giden test mesajları.

### Markayı askıya alma kararları (24 Aralık 2026; T-189, [Dilim 13](../dilimler/dilim-13-marka-askiya-alma.md))

Platform ekibi bir markanın kullanımını durdurabilir. Askıda salon paneli ve OMVILA İşletme tamamen kapanır; sahip yalnız verisini dışa aktarır, kapatma talebi gönderir veya hesabını siler. Salona ayrı bir not gösterilir, iç neden denetim kaydında kalır. Abonelik süresi durur. Onaylı randevular ve hatırlatmaları sürer; askıda saati geçen randevu otomatik "Gelmedi" olmaz, Onaylandı kalır; marka açılınca salon gelen müşteriyi "Geldi" ile işaretleyip tamamlar, "Gelmedi" seçemez (K4, aynı gün daraltıldı). Üst süre yoktur.

### Yeni işletme türleri (28 Aralık 2026; E1, [Dilim 14](../dilimler/dilim-14-yeni-isletme-turleri.md))

Ürün sahibi hizmet verilen sektörleri genişletmeye karar verdi. İlk dalga müsaitlik motoru değişmeden çalışan altı türdür: dövme ve piercing, pet kuaförü, kişisel antrenör (birebir), özel ders, fotoğraf stüdyosu, danışmanlık ve koçluk. Müşterinin gördüğü metinlerde "salon" yerine "işletme", tutar satırında "Yerinde ödenecek" yazılır; panelin kalanı ve plan adları değişmez. 18 yaş altı için randevuyu veli kendi adı ve telefonuyla alır. Talep sınaması beklenmez. Sağlık meslekleri, veteriner ve avukat hukukçu görüşünü bekler (H-12, H-13). Faz E'nin diğer maddeleri (E2–E5) öneri olarak kalır.

### Salon planını kendisi seçer (28 Aralık 2026; T-192)

Her deneme Salon Plus ile açılıyordu ve planı yalnız platform ekibi değiştirebiliyordu; deneme bitince tek çalışan salona da Salon Plus faturası çıkardı. Ürün sahibinin kararları:

- **Ne zaman:** salon sahibi planını denemede, ayrıca ilk ödeme gelene kadar gecikmede ve salt okunurda seçer ve değiştirir. Ödemeden sonra planı platform ekibi değiştirir.
- **Dönem:** aylık veya yıllık seçilir.
- **Seçmezse:** fatura kesilmez. Durum yine ilerler (gecikti, 7 gün sonra salt okunur); salon plan seçince fatura o planla kesilir. Kullanım koşullarındaki "plan seçmezseniz hesap kendiliğinden ücretli olmaz" sözü böyle tutulur, metin değişmez.

## v2'ye ertelenenler

Sıra, faz ve durum [yol-haritasi.md](yol-haritasi.md) dosyasındadır; burada kararlar ve gerekçeleri durur.

- **Kampanya SMS'i ve İYS entegrasyonu** (T-09). v1'de kampanya gönderimi yok; aydınlatma metninde ileride kullanılacak bölüm hazır. Gönderen salon olduğu için İYS kaydı salonun yükümlülüğüdür.
- **Abonelikte kartla otomatik çekim** (T-06). Sağlayıcı seçilene kadar abonelik yalnız havaleyle ödenir; canlıya çıkışa yetişmezse v2'ye kalır.
- **Birden çok markaya üyelik** (S-16). v1'de bir kullanıcı yalnız bir markaya üyedir (alan-modeli.md). Faz C'de ertelendi (8 Aralık 2026).
- **Personelin kendi randevusunu iptal etmesi ve kapora işaretlemesi** (S-07). v1'de kapalı; v2'de marka ayarıyla açılabilir (roller-yetkiler.md).
- **Panelden eklenen randevuya kapora** (S-08). v1'de yok.
- **Paralel kalem** (farklı personelle aynı anda iki kalem). v1'de kalemler kesintisiz zincirdir (musaitlik.md). Faz C'de onaylandı, sıra 6 (8 Aralık 2026).
- **Gece yarısını aşan çalışma aralığı.** v1'de yok (alan-modeli.md).
- **Paket:** "Gelmedi" randevuda yanan seansı salonun elle geri vermesi (S-09); paket devri (`IsTransferable`, v1'de yok); kısmi kullanılmış paketin iade hesabı (S-10, karar yok; v1'de tutarı salon elle girer).
