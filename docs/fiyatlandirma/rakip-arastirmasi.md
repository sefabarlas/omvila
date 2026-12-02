# Fiyatlandırma: rakip araştırması ve S-14 karar önerisi

Durum: **öneri**. Ürün sahibinin onayını bekliyor. Bu belge kodu, sözleşmeyi, `docs/urun/` belgelerini ve `docs/acik-sorular.md`'yi değiştirmez. Onaydan sonra değerler plan verisine (platform paneli veya seed), yapılandırmaya (`Platform:*`) ve `web/tanitim/content/pricing.json`'a işlenir.

Erişim tarihi: tüm kaynaklar için **2026-12-02**. Rakam yalnız satıcının kendi sayfasından alınmıştır; sayfada yoksa "açıklanmamış" yazılmıştır. Rakiplerde hesap açılmadı, form doldurulmadı, iletişime geçilmedi.

## 1. Neyi fiyatlandırıyoruz (koddaki karşılıklar)

| Alan | Yer | Kodda uygulanıyor mu |
|---|---|---|
| `Plan.MonthlyPriceMinor`, `Plan.YearlyPriceMinor` | Platform `Domain/Plan.cs`; fatura `Domain/InvoiceAmount.cs` | Evet. Fiyat **KDV hariç** saklanır, faturada KDV üstüne eklenir |
| `Plan.StaffLimit` (sahip dahil; boş = sınırsız) | Tenancy `PlanLimits` (personel eklerken) | Evet |
| `Plan.IncludedBranchCount` (boş = sınırsız) | Tenancy `PlanLimits` (şube açarken) | Evet |
| `Plan.ExtraBranchPriceMinor` (aylık, ek şube başı; boşsa ek şube açılamaz) | `InvoiceAmount` (yıllıkta × 12) | Evet |
| `Plan.IncludedSmsCredits` | Yalnız saklanıyor ve panelde düzenleniyor | **Hayır**: aylık kontör yükleyen iş yok |
| `Plan.Features` (`walkInQueue`, `waitlist`, `packages`, `crossBranchReports`, `prioritySupport`) | Yalnız saklanıyor | **Hayır**: özellikler plana göre kapatılmıyor |
| `CreditPackage.PriceMinor` (`sms_1000`, `sms_5000`, `sms_20000`) | Kontör satın alma, havale bildirimi | Evet |
| `Platform:TrialCredits` | Kayıtta deneme hediyesi | Evet (boşsa hediye yok) |
| `Platform:TrialPlanCode` (varsayılan `salon_plus`), `TrialDays` (14) | Kayıt, abonelik durum makinesi | Evet |
| `Platform:VatRatePercent` | `InvoiceAmount` | Evet (boşsa vergi 0) |
| `VatNote` (`pricing.json` `vatNote`) | Tanıtım sitesi | Evet (boşsa metin yok) |

Plan kodları sabit: `solo` (Tekil), `salon` (Salon), `salon_plus` (Salon Plus). Tanıtım sitesindeki özellik listesi bu üç plana göre yazılı (`web/tanitim/content/pricing.json`).

## 2. Rakipler

### 2.1 Yerli salon yazılımları (fiyat yayımlayanlar)

TL; "dahil/hariç" sayfada yazdığı gibi. "—" sayfada bilgi yok demektir.

| Ürün | Planlar | Aylık | Yıllık | KDV | Personel / şube | SMS | Deneme | Kaynak |
|---|---|---|---|---|---|---|---|---|
| UsualBook (Kuaförüm) | Başlangıç / Pro / Premium | 899 / 1.390 / 2.490 | 8.990 / 13.900 / 24.900 | dahil | 5 / 10 / sınırsız; Premium ek şube +990/ay | Ayda 500 / 1.500 / 4.000 mesaj dahil | 14 gün | [usualbook.com/tr/fiyatlar](https://usualbook.com/tr/fiyatlar) |
| Salon Randevu | Ücretsiz / Silver / Gold / Platinum / Full Diamond | 0 / 779 / 1.590 / 2.400 / 3.480 (ilk alım indirimi: 1.134 / 1.692 / 2.988) | açıklanmamış (yıllıkta 1 ay hediye) | "vergiler dahil" | 3 / 5 / 7 / 10 personel; ek personel 225/ay; Gold'dan itibaren çok şube | Hediye 100 / 250 / 500 / 1.000; paket fiyatları açıklanmamış | belirtilmemiş | [salonrandevu.com](https://salonrandevu.com/randevu-takip-programi-fiyatlari) |
| Arvengo | Başlangıç / Standart / Full / Kurumsal | 1.290 / 1.890 / 2.690 / 3.390 (3 ay %50 kampanya) | 13.500 / 19.800 / 27.600 / — | dahil | 2 / 8 / 13 / 20 personel | Var, adet belirtilmemiş | 14 gün | [arvengo.com](https://arvengo.com/) |
| SelfBeauty | Başlangıç / Profesyonel / Kurumsal | 840 / 1.680 (kampanya; liste 2.400 / 4.800) / teklif | açıklanmamış | hariç | 1 şube / çok şube / sınırsız | Var, adet belirtilmemiş | 14 gün | [selfbeauty.tr](https://selfbeauty.tr/#pricing) |
| SalonDEX | Bronz / Gold / Diamond | 300 / 750 / 1.500 ("lansman"; liste 1.000 / 1.250 / 2.500) | açıklanmamış | hariç | 5 / 10 / sınırsız; çok şube dahil | Hediye 100 / 500 / 1.500 | 30 gün | [salondex.com](https://salondex.com/) |
| Salondy | Başlangıç / Standart / Gelişmiş | 2.000 / 2.500 / 3.000 | açıklanmamış | hariç | 1 / 3 / sınırsız kullanıcı | belirtilmemiş | belirtilmemiş | [salondy.net](https://salondy.net/index.html) |
| Saloon Manager | Tek ürün | 999 | 9.990 (6 aylık 4.995) | hariç | belirtilmemiş | Paketler var, fiyat yok | 14 gün | [saloonmanager.com](https://saloonmanager.com/) |
| Kuaför Adisyon | Pro | 900 | 9.000 | belirtilmemiş | Sınırsız personel; ek şube 675/ay | SMS yok (salonun numarasından WhatsApp) | 14 gün | [kuaforadisyon.com](https://www.kuaforadisyon.com/fiyatlandirma) |
| Refresio | Başlangıç / Büyüme / Profesyonel / Kurumsal | 1.800 / 3.000 / 5.400 / teklif | ayda 1.500 / 2.500 / 4.500 (yıllık ödemede) | hariç | 2 / 8 / 16 personel; 1 / 1 / 3 şube | belirtilmemiş | 14 gün | [refresio.com](https://refresio.com/) |
| Piyzi | Pro / Pro Plus / Mega | 1.679 / 2.279 / 2.988 | 15.588 / 21.588 / 28.788 | dahil | 3 / 5 / 10 personel | Var, adet belirtilmemiş | 14 gün | [piyzi.com](https://piyzi.com/en/sektorler/kuafor-randevu-programi) |
| Randevu Servisi | Ücretsiz sayfa / Başlangıç / Premium | 0 / 1.199 / 2.590 | 11.990 / 25.990 | dahil | 1 / 10 personele kadar | Ayda 100 / 1.000 | belirtilmemiş | [randevuservisi.com](https://randevuservisi.com/pricing) |
| Kaçtaydı | Başlangıç / Standart / Full | 449 / 1.999 / 3.499 | 5.388 / 23.988 / 41.988 | hariç | Sınırsız personel; ayda 100 / 300 / sınırsız randevu | belirtilmemiş | belirtilmemiş | [kactaydi.com](https://kactaydi.com/plans) |
| RandevuNet | Basit (ücretsiz) / Profesyonel | 0 / 999 | 9.999 | belirtilmemiş | Sınırsız personel ve şube | Ücretsizde kullandıkça öde; Pro'da sınırsız SMS ve WhatsApp | Yok (ücretsiz plan) | [randevunet.com](https://randevunet.com/) |

Notlar:
- UsualBook'un ek mesaj paketleri için arama sonucunda 500 = 499, 1.000 = 899, 5.000 = 3.999 TL görüldü; sayfada doğrulanamadı.
- Salondy'nin eski arama sonucunda 999 / 1.499 / 1.999 görüldü; canlı sayfadaki değer alındı.
- Yalnız mağaza sayfası özetinde görülen, doğrulanmamış fiyatlar tabloya alınmadı.

### 2.2 Türkiye'de kullanılabilen yabancılar

| Ürün | TL fiyatı | Model ve fiyat | SMS | Deneme | Kaynak |
|---|---|---|---|---|---|
| Fresha | **Var** | Independent 415 TL/ay (1 personel); Team 275 TL/personel/ay; **KDV hariç**; yıllık açıklanmamış | Personel başı ayda 20 otomatik SMS/WhatsApp dahil; aşımda 1,30–2,40 TL/mesaj, pazarlama SMS'i 5,43 TL | 7 gün | [fresha.com/tr/pricing](https://www.fresha.com/tr/pricing) |
| SimplyBook.me | Yok (EUR) | Ücretsiz / €13,9 / €29,9 / €59,9 (yıllıkta €11,9 / €24,9 / €49,9); randevu ve sağlayıcı sayısına göre | Dahil değil; 100 SMS $8 | 7 gün | [simplybook.me](https://simplybook.me/en/pricing) |
| Setmore | Yok (USD) | Ücretsiz (4 kullanıcı); Pro $12/kullanıcı/ay (yıllıkta $5) | Pro'da ayda 500 kredi (TR'de çalıştığı doğrulanmadı) | 30 gün iade | [setmore.com](https://www.setmore.com/pricing) |
| TIMIFY | Yok (EUR, KDV hariç) | Basic €11; Premium €31–116; Enterprise €53–165 | Ek ücretli, fiyat açıklanmamış | 14 gün | [timify.com](https://www.timify.com/en/pricing/) |
| Phorest, Zenoti | — | Fiyat açıklanmamış (teklif) | — | — | [phorest.com](https://www.phorest.com/pricing/), [zenoti.com](https://www.zenoti.com/pricing) |

Booksy, Square, Vagaro, GlossGenius ve Treatwell Türkiye'de satılmıyor görünüyor (TR sitesi veya ülke listesinde Türkiye yok); kıyasa alınmadı. Fresha'nın Türkiye'de pazar yeri yeni müşteri ücreti yok ([yardım sayfası](https://www.fresha.com/help-center/knowledge-base/billing-and-fees/101357-marketplace-new-client-fees)).

### 2.3 Pazarın özeti

- **Giriş planı:** 800–1.300 TL/ay (KDV dahil). Tek kişilik plan ayrı satan az; çoğu giriş planı 2–5 personele izin veriyor.
- **10 personellik plan:** 1.400–3.500 TL/ay (KDV dahil). Medyan 2.400 civarı.
- **Sınırsız / çok şube:** 2.500–3.500 TL/ay (KDV dahil); ek şube 675–990 TL/ay.
- **Yıllık indirim:** neredeyse herkes "2 ay hediye" (yıllık = 10 × aylık).
- **Deneme:** 14 gün standart (13 yerli satıcının 7'si açıkça 14 gün).
- **KDV gösterimi:** yarısı dahil, yarısı "+KDV".
- **SMS:** üst planlarda aylık SMS dahil etmek yaygın (UsualBook, Randevu Servisi, Fresha); birçok rakip WhatsApp'a yöneliyor.
- **Kampanya fiyatları** yaygın ve çoğu zaman liste fiyatıyla karışık gösteriliyor; kıyasta liste fiyatı esas alındı.

## 3. SMS maliyeti

### 3.1 Toplu SMS sağlayıcıları (sürekli alım, yeni abone kampanyası hariç)

Sayfadaki fiyatlar **%20 KDV + %10 ÖİV dahil**. TL/SMS hesaplanmıştır.

| Sağlayıcı | 1.000 | 5.000 | 10.000 | 100.000 | Kaynak |
|---|---|---|---|---|---|
| Netgsm | 370 (0,370) | 1.089 (0,218) | 1.699 (0,170) | 14.798 (0,148) | [netgsm.com.tr](https://www.netgsm.com.tr/fiyatlar/toplu-sms) |
| İleti Merkezi | 359 (0,359) | 1.049 (0,210) | 1.599 (0,160) | 14.499 (0,145) | [iletimerkezi.com](https://www.iletimerkezi.com/toplu-sms-fiyatlari) |
| Verimor (yıllık) | 369 (0,369) | 1.099 (0,220) | 1.699 (0,170) | 14.499 (0,145) | [verimor.com.tr](https://www.verimor.com.tr/sms-paketleri/) |
| Mutlucell | 449 (0,449) | 1.599 (0,320) | 2.199 (0,220) | 15.799 (0,158) | [mutlucell.com.tr](https://www.mutlucell.com.tr/toplu-sms-tarifeleri) |
| Posta Güvercini | 249 (0,249) | 999 (0,200) | 1.499 (0,150) | 13.125 (0,131) | [postaguvercini.com](https://www.postaguvercini.com/AnaSayfa/fiyatlar.aspx) |
| Turkcell (ön ödemeli, kıyas) | 315 (0,315) | 1.395 (0,279) | 2.625 (0,263) | 20.550 (0,206) | [turkcell.com.tr](https://www.turkcell.com.tr/kurumsal/dijital-is-servisleri/diger-kurumsal-cozumler/dijital-mesajlasma-servisleri) |

JetSMS, Organik Haberleşme (yurt içi), Turatel/CodecSMS: açıklanmamış. VatanSMS'te vergi durumu yazılmamış.

**Maliyet varsayımı:** OMVILA tüm salonların gönderimini tek hesaptan aldığı için 100.000'lik paket kademesinde alır: **~0,145 TL/SMS vergiler dahil**, KDV indirilince **~0,12 TL/SMS** (ÖİV dahil). Hesaplarda tampon olarak **0,15 TL/SMS (KDV hariç)** kullanıldı.

### 3.2 Rakiplerin kontör satış fiyatı

| Kaynak | Birim fiyat |
|---|---|
| Fresha aşım ücreti | 1,30–2,40 TL/mesaj (KDV hariç) |
| UsualBook (arama sonucu, doğrulanmadı) | ~0,80–0,90 TL/SMS (KDV dahil) |
| RandevuNet (kendi blog yazısı) | 0,25 TL/bildirim |
| Salonun Netgsm'den doğrudan alımı (1.000) | 0,37 TL/SMS (vergiler dahil) |

## 4. KDV

- Genel oran **%20**: 7346 sayılı Cumhurbaşkanı Kararı, Resmî Gazete 7.7.2023 / 32241, 10.7.2023'ten itibaren ([resmigazete.gov.tr](https://www.resmigazete.gov.tr/eskiler/2023/07/20230707-11.pdf)). Yazılım/SaaS indirimli oran listelerinde yok, genel orana tabi ([özelge örneği](https://www.lexpera.com.tr/mevzuat/ozelgeler/21152195-130-9-2019-1763-161637-sayili-ozelge-1)). 2024–2026 arasında genel oranı değiştiren karar bulunamadı; yayından önce GİB'in güncel listesinden bir kez daha teyit edilmeli.
- Fiyat Etiketi Yönetmeliği tüketiciye satışı kapsar ([lexpera](https://www.lexpera.com.tr/mevzuat/yonetmelikler/fiyat-etiketi-yonetmeligi)); salon işletme olarak alır, "+KDV" gösterimi bu yüzden kabul gören uygulamadır. Hukuki yorumdur, avukat teyidi önerilir (H-01…H-05 ile birlikte).

## 5. Karar önerisi

### 5.1 Konumlandırma

**Orta segment, giriş fiyatı pazarın altında.** Gerekçe:
- OMVILA'nın kapsamı (kapora havalesi, kapıda sıra, bekleme listesi ve teklif motoru, paketler, prim, işletme ve müşteri mobil uygulamaları, çok şube) üst plan rakiplerle (Refresio, Salondy, SelfBeauty Profesyonel) aynı düzeyde; ucuz uçtaki ürünlerle (Kaçtaydı Başlangıç, SalonDEX lansman, ücretsiz planlar) fiyat yarışına girmek gelir modelini zayıflatır.
- Buna karşılık OMVILA'da planlara **SMS dahil değil** (`IncludedSmsCredits` uygulanmıyor) ve v1'de WhatsApp yok. Rakiplerin bir kısmı aylık SMS veriyor. Bu açığı fiyatla kapatmak için plan fiyatları rakiplerin KDV dahil fiyatlarının biraz altına konur ve kontör paketleri pazar ortalamasının belirgin altında satılır.
- Fiyatlar **KDV hariç** önerilir: kod fiyatı hariç saklıyor ve faturada üstüne ekliyor; alıcı işletme ve KDV'yi indirebiliyor; rakiplerin yarısı da böyle gösteriyor. Sitede ikisi birlikte gösterilmeli (aşağıda `vatNote`).

### 5.2 Planlar

Tutarlar kuruş (`amountMinor`), para birimi `TRY`. KDV dahil = hariç × 1,20.

| Plan (`Code`) | Aylık hariç | Aylık dahil | Yıllık hariç | Yıllık dahil | `StaffLimit` | `IncludedBranchCount` | `ExtraBranchPriceMinor` (aylık, hariç) | `IncludedSmsCredits` |
|---|---|---|---|---|---|---|---|---|
| Tekil (`solo`) | 54900 (549 TL) | 65880 (658,80 TL) | 549000 (5.490 TL) | 658800 (6.588 TL) | 1 | 1 | boş (ek şube yok) | boş |
| Salon (`salon`) | 129000 (1.290 TL) | 154800 (1.548 TL) | 1290000 (12.900 TL) | 1548000 (15.480 TL) | 10 | 1 | boş (ek şube yok; çok şube için Salon Plus) | boş |
| Salon Plus (`salon_plus`) | 249000 (2.490 TL) | 298800 (2.988 TL) | 2490000 (24.900 TL) | 2988000 (29.880 TL) | boş (sınırsız) | 2 | 99000 (990 TL; dahil 1.188 TL); yıllıkta kod × 12 = 11.880 TL | boş |

Gerekçeler:
- **Tekil 549 TL + KDV (658,80 dahil):** tek kişilik plan rakiplerin giriş planlarının (UsualBook 899, Kuaför Adisyon 900, Salon Randevu Silver 779; hepsi KDV dahil ve birden çok personel) altında olmalı; Fresha Independent (415 + KDV = 498 dahil, ayda 20 SMS dahil) ile arasındaki fark mobil işletme uygulaması, kapora ve bekleme listesiyle savunulabilir. Berber ve tek çalışan güzellik uzmanı en kalabalık hedef kitledir; burada fiyat engeli düşük tutulur.
- **Salon 1.290 TL + KDV (1.548 dahil), 10 personel:** 10 personellik rakip planlarının KDV dahil aralığı 1.390–3.000 TL (UsualBook Pro 1.390, Salon Randevu Platinum 2.400, Piyzi Mega 2.988, Refresio Büyüme 3.000 + KDV). Fresha'da 10 personel 2.750 + KDV. Öneri aralığın alt üçte birinde: SMS dahil olmamasını telafi eder, "önerilen" plan olduğu için dönüşümü kolaylaştırır. 10 sınırı pazarın en sık kullandığı eşik (UsualBook, SalonDEX, Salon Randevu, Piyzi, Randevu Servisi).
- **Salon Plus 2.490 TL + KDV (2.988 dahil), sınırsız personel, 2 şube, ek şube 990 TL + KDV:** sınırsız/çok şubeli rakipler 2.490–3.480 TL KDV dahil (UsualBook Premium 2.490 ve ek şube 990 dahil, Salon Randevu Full Diamond 3.480, Arvengo Kurumsal 3.390). Tanıtım sitesi bu planı "çok şubeli işletmeler" için sunduğundan 2 şube dahil edilir; böylece 2 şubeli bir işletme şube başına 1.245 TL öder, Salon planıyla tutarlıdır. Ek şube 990 TL, rakiplerin 675–990 TL (dahil) aralığının üstünde görünse de KDV hariç olduğu için dahil hâli 1.188 TL; personel sınırsız olduğundan savunulabilir. İstenirse 790 TL'ye indirilebilir (bkz. § 6).
- **Yıllık = 10 × aylık** ("2 ay hediye", %16,7 indirim): pazarın neredeyse tamamı aynı oranı kullanıyor. Ek şube ücretinde yıllık indirim yok, çünkü kod ek şubeyi aylık ücret × 12 hesaplıyor; indirim istenirse yeni geliştirme gerekir.

### 5.3 Deneme

| Ayar | Öneri | Gerekçe |
|---|---|---|
| `TrialDays` | 14 (mevcut varsayılan) | Pazar standardı |
| `Platform:TrialPlanCode` | `salon_plus` (mevcut) | Denemede her şey açık; işletme en geniş özellik setini görür |
| `Platform:TrialCredits` | **200** | Rakiplerin hediye kontörü 100–1.000 (Salon Randevu 100–1.000, SalonDEX 100–1.500). Randevu başına onay + hatırlatma ile ~2 SMS hesabıyla 200 kontör 14 günde ~100 randevuya yeter; maliyeti ~30 TL (0,15 TL/SMS). Kayıt telefon + SMS koduyla yapıldığından kötüye kullanım sınırlı |

### 5.4 SMS kontör paketleri

Tutarlar kuruş, `TRY`. 1 kontör = 1 SMS.

| Paket (`Code`, `Name`) | Kontör | `PriceMinor` hariç | KDV dahil | Birim (hariç) | Brüt marj (0,15 TL maliyetle) |
|---|---|---|---|---|---|
| `sms_1000`, Başlangıç | 1.000 | 34900 (349 TL) | 41880 (418,80 TL) | 0,349 TL | ~%57 |
| `sms_5000`, Orta | 5.000 | 149000 (1.490 TL) | 178800 (1.788 TL) | 0,298 TL | ~%50 |
| `sms_20000`, Büyük | 20.000 | 499000 (4.990 TL) | 598800 (5.988 TL) | 0,250 TL | ~%40 |

Gerekçeler:
- Rakiplerin kontör satışı 0,80 TL (UsualBook, doğrulanmadı) ile 1,30–2,40 TL (Fresha) arasında; OMVILA bunların çok altında kalır. Bu, planlara SMS dahil olmamasının asıl telafisidir ve tanıtım sitesinde açıkça söylenebilir.
- Salonun Netgsm'den doğrudan 1.000 SMS alması 370 TL (vergiler dahil); OMVILA'nın 1.000'lik paketi 418,80 TL dahil. Fark (%13) salon adına gönderen adı onayı, İYS ve entegrasyon zahmetinin karşılığıdır; daha büyük paketlerde salonun doğrudan alım fiyatına yaklaşır (5.000: OMVILA 1.788 dahil, Netgsm 1.089).
- Marj, sağlayıcı fiyat artışına (§ 6) karşı tampon bırakır. Maliyet 0,20 TL'ye çıksa bile en büyük pakette marj %20 kalır.

### 5.5 KDV ayarları

| Ayar | Öneri |
|---|---|
| `Platform:VatRatePercent` | 20 |
| `vatNote` (tanıtım sitesi) | "Fiyatlara KDV dahil değildir; faturada %20 KDV eklenir." Sitede her fiyatın altında KDV dahil tutarın da gösterilmesi önerilir (yarısı KDV dahil gösteren rakiplerle kıyası kolaylaştırır). Metin ürün sahibi onayına bağlı; dahil tutarın gösterimi tasarımda yok, istenirse önce tasarım güncellenir |

### 5.6 Yeni geliştirme gerektiren öneriler (bu sürümde uygulanmaz)

| Öneri | Neden | Gerekli iş |
|---|---|---|
| Planlara aylık SMS dahil etmek (ör. Salon 300, Salon Plus 1.000) | Rakiplerin bir kısmı SMS dahil satıyor | `IncludedSmsCredits`'i her dönem başında kontör olarak yükleyen sistem işi (devretme kuralı, iade, denetim kaydı) |
| Plana göre özellik kapatma (Tekil'de kapıda sıra, bekleme listesi, paketler kapalı; şubeler arası rapor ve öncelikli destek yalnız Salon Plus'ta) | Tanıtım sitesindeki plan listesi bu ayrımı vaat ediyor | `Plan.Features` bayraklarının API'de ve istemcilerde uygulanması; şu an bayraklar saklanıyor ama hiçbir özellik kapanmıyor |
| Ek şubeye yıllık indirim | Yıllık ödemede tutarlılık | `InvoiceAmount` ek şubeyi aylık × 12 hesaplıyor |
| Salon planında ücretli ek personel (Salon Randevu 225 TL/ay, Refresio 750 TL/ay gibi) | 11–15 personelli salonun Salon Plus'a geçmeden büyüyebilmesi | Plan modelinde ek personel ücreti alanı yok |

Özellik bayrakları için önerilen değerler (uygulandığında kullanılmak üzere; şimdilik yalnız veri ve tanıtım sitesiyle tutarlılık için): Tekil hepsi kapalı; Salon `walkInQueue`, `waitlist`, `packages` açık; Salon Plus hepsi açık.

## 6. Riskler ve açık noktalar

1. **Özellik bayrakları uygulanmıyor.** Tanıtım sitesi Tekil'de kapıda sıra ve paket olmadığını ima ediyor; kod bunları kapatmıyor. Tekil'in Salon'dan farkı şu an yalnız personel sınırı (1 / 10). Fiyat farkı bu sınırla da savunulabilir, ancak sitedeki liste ile uygulama ayrışır. Karar: bayrakları uygulamak (§ 5.6) veya sitedeki listeyi yalnız sınırlara göre yazmak.
2. **Deneme sonrası plan düşürme.** Deneme `salon_plus` ile başlıyor. 3 personel ekleyip Tekil'e geçmek isteyen işletme personel sınırına takılır (mevcut davranış: yeni personel eklenemez, mevcutlar kalır; platform panelinde "sınır aşıldı" görünür). Deneme bitiş e-postasında plan seçimi bu sınırları göstermeli.
3. **SMS karakter sınırı.** Kodda 155 Türkçe karakter = 1 kontör (`SmsMaxCharsSingleCredit`). İleti Merkezi ve Mutlucell Türkçe karakterli tek SMS'i **150** karakter sayıyor; bu sağlayıcılardan biri seçilirse 151–155 karakterlik mesajlar 2 SMS ücretlenir, kontör 1 düşer. T-03 (SMS sağlayıcısı) seçilirken bu sınır doğrulanmalı.
4. **ÖİV.** SMS alımında %10 ÖİV ödeniyor. OMVILA'nın kontör satışında ÖİV'in tekrar doğup doğmadığı, maliyetin indirilip indirilemeyeceği mali müşavir sorusu. Marj hesabı ÖİV'i maliyete katarak yapıldı (kötümser varsayım).
5. **SMS fiyat artışı.** Mutlucell sayfasında BTK tarifesi nedeniyle kredi fiyatlarının yeni yılda revize edileceği yazıyor (tarih tutarsız). 2027 başında maliyet artabilir; paket fiyatları veride olduğundan platform panelinden güncellenebilir.
6. **BTK 2026 kuralları.** Toplu SMS'te güvenli e-imza ile kimlik doğrulama ve bağlantılı SMS kısıtı haberleri var; rezervasyon bağlantılı SMS'lerin teslimini etkileyebilir. Ayrıntı doğrulanamadı; T-03 ile birlikte sağlayıcıya sorulmalı.
7. **İYS.** Randevu onayı ve hatırlatması bilgilendirme iletisi sayılırsa İYS izni gerekmez; bu bir yorumdur, hukuk teyidi gerekir (H-01…H-05).
8. **Platformun kendi SMS maliyeti.** Salon girişi ve kayıt SMS kodları kontörden düşmüyorsa OMVILA'nın gideridir; deneme kontörüyle birlikte kayıt başına ~30–35 TL edinme maliyeti olarak hesaba katılmalı.
9. **Kampanya fiyatları.** Rakiplerin çoğu kalıcı indirim gösteriyor (SalonDEX lansman, Arvengo %50, SelfBeauty %65). Kıyas liste fiyatına göre yapıldı; gerçek ödenen fiyat daha düşük olabilir. OMVILA'nın da açılışta kampanya yapıp yapmayacağı ayrı karar; kodda kupon/indirim alanı yok (yeni geliştirme gerektirir).
10. **WhatsApp eğilimi.** Birçok rakip hatırlatmayı WhatsApp'a taşıyor ve SMS maliyetini salona yüklemiyor. v1'de WhatsApp yok (ürün kuralı 3); bu, kontör fiyatının düşük tutulmasının bir nedeni daha.
11. **Fresha.** Türkiye'de TL fiyatlı, personel başı ucuz ve pazar yeri ücreti almayan tek yabancı rakip. Küçük işletmede (1–3 personel) fiyatı OMVILA'nın altında; fark ürün özellikleri ve Türkçe destekle anlatılmalı.
12. **Doğrulanmamış veriler.** UsualBook kontör paketleri ve bazı "belirtilmemiş" KDV durumları; satıcı sayfaları değişebilir. Yayından önce tablonun yeniden kontrol edilmesi önerilir.

## 7. Onaydan sonra işlenecekler (ana oturum)

- Plan verisi: üç planın fiyat, sınır ve özellik değerleri (platform paneli "Planı düzenle" veya üretim seed'i), `IsPublic = true`.
- `CreditPackage.PriceMinor`: üç paket.
- Yapılandırma: `Platform:VatRatePercent = 20`, `Platform:TrialCredits = 200`.
- `web/tanitim/content/pricing.json`: `monthlyPriceMinor`, Salon personel sınırı (10), Salon Plus dahil şube (2), kontör paketi fiyatları, `vatNote`.
- `docs/acik-sorular.md` S-14 ve `docs/alan/sureler-ve-ayarlar.md` yer tutucuları.
