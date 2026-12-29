# Dilim 10: işletme uygulamasında yönetim — tasarım karşılaştırması

Bu kayıt, Dilim 10 ([dilim-10-isletme-uygulamasi-yonetim.md](dilim-10-isletme-uygulamasi-yonetim.md)) ekranlarını tasarımla karşılaştırır ve kabul kriterlerini testlerle eşler. Tasarım üç parçada ürün sahibince onaylandı: Parça 1 (#416), Parça 2 (#441), Parça 3 (#461).

## Yöntem
- **Görüntüler:** her ekranın golden testi vardır: açık, koyu ve 1.3× yazı boyutu, 390×844 (`test/helpers/screen_golden.dart`).
  - CI görüntüleri `test/goldens/ci/` altındadır.
  - Gerçek yazı tipiyle çizilenler `test/goldens/macos/` altındadır (`OMVILA_PLATFORM_GOLDENS=1`).
- **Karşılaştırma:** macOS görüntüleri `design/ekranlar/isletme-uygulamasi/` altındaki görüntüyle (açık + koyu) yan yana, gözle karşılaştırıldı. Otomatik piksel karşılaştırması yok.
- **Veri ve saat:** test verisi tasarımdaki adlar ve tutarlardır. Saat sabittir: Çarşamba 25 Kasım 2026 12:10 İstanbul. Oturum sahibi Defne Kaya'dır.
- **Farklar:** her PR "Bilinçli farklar" bölümünde farklarını yazdı. Aşağıdaki tablolar bunların özetidir; ayrıntı PR'dadır.

## Parça 1: kayıt ve kurulum

| Ekranlar | PR | Sonuç |
|---|---|---|
| Kayit, GirisKod, Profil (Menü) | #417, #419 | **Uyumlu.** İşletme türleri panelle aynı yedi çip (tasarım #419'da güncellendi). Koşullar kutusu boş başlar (T-156). |
| MainKurulum | #418 | **Uyumlu.** "İLK RANDEVUNUZA 4 ADIM", 1 / 5, adımlar ilgili ekranı açar. |
| IsletmeBilgileri | #419 | **Uyumlu.** Adres + İlçe + İl (tasarım güncellendi). |
| CalismaSaatleri, CalismaSaatleriAralik, OzelGunEkle, OzelGunEkleOzelSaat | #420 | **Uyumlu.** "O gün için alınmış randevu yok." satırı tasarımdan çıkarıldı; bunu ucuzca söyleyen uç yok. |
| Hizmetler, HizmetlerBos, HizmetSablon, KategoriEkle | #422 | **Uyumlu.** **Sapma:** hazır liste alt satırı "8 seçili · fiyatı girilen 2" olarak yazıyor. |
| HizmetEkle, HizmetEkleAsama, HizmetEkleKapora, AsamaEkle | #424 | **Uyumlu.** **Sapmalar:** <ul><li>Süre dakikayla girilir.</li><li>"Gelişmiş" satırının tasarımı olmadığı için o satır yok.</li></ul> |
| Personel, PersonelBos, PersonelEkle | #427 | **Uyumlu.** **Sapmalar:** <ul><li>Plan sınırı satırı yok (S-14).</li><li>Ek ücret yoksa hizmet satırı boş kalır.</li></ul> |
| PersonelDetay, IzinEkle, IzinEkleSaatli, Personel alt ekranları | #429 | **Uyumlu.** Sahipte Rol satırı yok. Rapor izni yoksa sayılar "—". |
| RandevuKurallari, KaporaIban | #430 | **Uyumlu.** **Sapma:** ek yetkiler notu "salon panelinde Roller ve yetkiler'de" diyordu; Parça 3'te uygulamaya geldi (#463). |
| RezervasyonSayfasi, RezervasyonGaleriFoto, GaleriKirp | #431, #433, #434 | **Uyumlu.** Galeri en çok 10 fotoğraf (tasarım ayara göre düzeltildi). Golden'daki hikâye görselinde amblem yok, çünkü eşzamansız yükleniyor. |

## Parça 2: kapora, kasa, paket ve müşteri

| Ekranlar | PR | Sonuç |
|---|---|---|
| KaporaOnay (Kaporasız onayla), RandevuDetayIade, KaporaIade | #442, #460 | **Uyumlu.** **Sapma:** başlık kartı, iptal rozetli koyu marka kartı olarak kalır. |
| Kasa, KasaBos, GunKapat | #443 | **Uyumlu.** **Sapmalar:** <ul><li>Kapatılmış gün panelle aynı özet kartıyla gösterilir; tasarımı yok.</li><li>Tahsilatsız gün uygulamadan kapatılmaz.</li></ul> |
| MusterilerTekrar, MusterilerTekrarBos | #444 | **Uyumlu.** İlk 50 satır gösterilir. |
| Bekleme, BeklemeBos, BeklemeSaatOner, BeklemeEkle | #445, #446 | **Uyumlu.** **Sapmalar:** <ul><li>Satırda "⋯" yok (çıkarma ucu yok).</li><li>Teklif notu "… için teklif gönderildi" biçiminde.</li><li>Yeni müşteri bu sayfadan eklenmez.</li></ul> |
| Degerlendirmeler, DegerlendirmeYanit | #447 | **Uyumlu.** Boş hâl panelin metinleriyle. |
| Paketler, PaketlerBos, PaketOlustur, PaketSat | #448, #449, #450 | **Uyumlu.** Düzenlemede "Satışta" anahtarı form içinde. |
| HediyeCekleri, HediyeCekiSat | #451, #452 | **Uyumlu.** Boş hâl panelin metinleriyle; çek kodu sonuç mesajında. |
| OdemeAlHediyeCeki, OdemeAlHediye | #453, #454 | **Uyumlu.** **Sapmalar:** <ul><li>Bir randevuda tek çek kullanılır.</li><li>Hediye açıklaması genel metindir.</li></ul> |
| MusteriKarti (sadakat, sekmeler), MusteriKartiPaketler, MusteriKartiOdemeler, MusteriKartiDegerlendirmeler, SadakatDuzelt, PaketSeansGeriVer, PaketDevret, MusteriSms | #455–#458 | **Uyumlu.** **Sapmalar:** <ul><li>Sekmelerde ilk 50 kayıt gösterilir.</li><li>Paket kartında ve kart başlığında "⋯" yok; menünün tasarımı yok.</li><li>"Paket sat" sekme içeriğinin sonunda.</li></ul> |

## Parça 3: sahip ve hesap

| Ekranlar | PR | Sonuç |
|---|---|---|
| Sadakat, PanelGerekli | #462 | **Uyumlu.** **Sapmalar:** <ul><li>Hediye hizmet ve geçerlilik seçim satırıyla seçilir.</li><li>"Seçili hizmetler" listesi kartın içinde açılır.</li></ul> |
| PersonelYetkileri, BildirimAyarlariMarka | #463 | **Uyumlu.** Bağlam satırı "Bütün şubeler için ortak" (ayar marka geneli). |
| Kontor, KontorAl, KontorAlHavale, GonderenAdi | #464 (KontorAl ve KontorAlHavale mağaza R2 ile kaldırıldı) | **Uyumlu.** **Sapmalar:** <ul><li>Dekont JPG veya PNG seçilir; PDF panelden gönderilir.</li><li>Menü satırında kontör sayısı yazmaz.</li></ul> |
| Abonelik, HavaleBildir | #465 (HavaleBildir ve havale bilgisi mağaza R2 ile kaldırıldı) | **Uyumlu.** **Sapmalar:** <ul><li>Fatura satırında dönem ve tutar yazar.</li><li>1.3×'te "PERSONEL" etiketi iki satıra bölünür.</li></ul> |
| Raporlar, RaporlarBos | #466 | **Uyumlu.** **Sapma:** grafik bugüne kadarki günleri gösterir; Ay görünümünde gün etiketleri gizlenir. |
| MainSahip | #467 | **Uyumlu.** **Sapmalar:** <ul><li>Sahibin personel kaydı varsa prim kartı da görünür.</li><li>"Geldiyse geri al" randevu ayrıntısında yapılır.</li></ul> |

## D2: Hesabı sil ve işletmeyi kapatma talebi (R1)

Mağaza yayını R1 ([magaza-yayini.md](../mimari/magaza-yayini.md) § 8; Apple 5.1.1(v), T-179). Dilim 10'un parçası değil; aynı uygulama ve yöntemle karşılaştırıldığı için burada.

| Ekranlar | PR | Sonuç |
|---|---|---|
| HesapSil, HesapSilKod, HesapSilindi (personel ve şube yöneticisi) | #568 (tasarım ve API), #570 | **Uyumlu.** Personelde Menü satırının alt metni "Giriş hesabınızı silin" (tuvalde personel satırı çizilmedi; varsayım). |
| IsletmeKapat, IsletmeKapatTalep (sahip) | #570, #571 | **Uyumlu.** 19 Aralık 2026'da macOS görüntüsüyle yeniden karşılaştırıldı (açık, koyu, 1.3×). **Sapma:** tuvaldeki HesapSilKod altındaki "İşletme sahibinde bu adım kapatma talebini gönderir." notu tuval açıklaması sayıldı; sahipte buton "Talebi gönder", açıklama "Kod doğrulanınca kapatma talebiniz gönderilir.". Arşiv süresi `manageGetBrandClosureTerms`'ten (`CancelledArchiveDays`); okunamazsa süresiz cümle. |
| POnayKapatma, POnayKapatmaBos, POnayKapatmaOnayla, POnayKapatmaReddet (platform paneli) | #573, #576 | Karşılaştırma [dilim-06-tasarim-karsilastirma.md](dilim-06-tasarim-karsilastirma.md)'de. |

Testler: `account_deletion_test.dart` (personel silme, hatalı kod, sahip talebi, süre okunamazsa, bekleyen talep), `router_test.dart` (HesapSilindi oturumsuz açık), `goldens_account_deletion_test.dart` (beş ekran); API `ManageAccountDeletionTests`, `BrandClosureTests`.

## B8: Hizmeti pasifleştirme (T-193)

Yol haritası B8 ([alan-modeli.md](../alan/alan-modeli.md) § Service "Pasifleştirme"). Dilim 10'un parçası değil; panel ve uygulama birlikte karşılaştırıldığı için burada. Tasarım 28 Aralık 2026'da onaylandı, karşılaştırma aynı gün açık ve koyu temada yapıldı (uygulamada 1,3× yazıyla da).

| Ekran | Salon paneli | OMVILA İşletme |
|---|---|---|
| HizmetlerPasif | **Uyumlu.** Pasif hizmet yoksa satır görünmez. | **Uyumlu.** |
| HizmetDuzenle | **Uyumlu.** Pasifleştir bölümü formun sonunda; form alanları HizmetEkle'deki bilinen farklarla (T-43). | **Uyumlu.** |
| HizmetPasif, HizmetPasifEngel | **Uyumlu.** **Sapma:** pencere "Hizmeti düzenle"nin üstünde açılır (tuvalde sayfanın üstünde); Vazgeç forma döner. | **Uyumlu.** 1,3× yazıda sığmayan değer etiketin altına iner. |

Testler: API `ServiceDeactivationTests`, `ServiceOffersTests`, `PublicAppointmentLinkTests` ve `WaitlistTests` (`InactiveService…`); panel `services.test.tsx`, `e2e/ekranlar.e2e.ts`; uygulama `services_test.dart`, `service_edit_test.dart`, `goldens_screens_test.dart`.

## Kabul kriterleri

| # | Kriter | Kapsayan testler |
|---|---|---|
| 1 | Telefonla kayıt | `signup_test.dart`, `auth_flow_test.dart`; uçtan uca `integration_test/app_test.dart` (kayıt) |
| 2 | Telefonla kurulum | `onboarding_test.dart`, `working_hours_test.dart`, `hours_test.dart`, `services_test.dart`, `service_edit_test.dart`, `staff_test.dart`, `staff_detail_test.dart`, `booking_page_test.dart`, `rules_test.dart`; uçtan uca (Çalışma saatleri) |
| 3 | Aynı kurallar (sunucunun hata kodu ve paneldeki metin) | `hours_test.dart`, `service_form_test.dart`, `rules_test.dart`, `staff_test.dart` |
| 4 | Yetki | `profile_test.dart`, `router_test.dart`, `owner_settings_test.dart` ve her özellik testindeki "personelde yok" vakası |
| 5 | Kapora | `appointment_detail_test.dart` (Kaporasız onayla, Salon iade etti) |
| 6 | Kasa | `cash_test.dart`; uçtan uca (Kasa) |
| 7 | Paket | `packages_test.dart`, `customers_test.dart` (Paketler sekmesi, geri ver, devret) |
| 8 | Eşitlik | Uygulama panelle aynı uçları ve If-Match / Idempotency-Key kurallarını kullanır; her özellik testi istek gövdesini ve başlığını denetler. |
| 9 | Webde kalan işler, panel 375 px | `loyalty_test.dart` (Salon paneli alt sayfası); panel 375 px `web/salon-panel/e2e/telefon.e2e.ts` (#476) |
| 10 | Görsel | `goldens_test.dart`, `goldens_screens_test.dart`, `goldens_owner_test.dart` (açık, koyu, 1.3×); bu kayıt |
| 11 | Uçtan uca | `integration_test/app_test.dart`: kayıt → kurulum (Çalışma saatleri) → ilk randevu → tamamla ve ödeme al → Kasa, Prism'e karşı |

## Uçtan uca test notları
- Prism durumsuzdur. Kayıtlı olmayan numara için test, `manageVerifyOtp`'nin `kayitGerekli` adlı örneğini `Prefer: example=` başlığıyla ister (`PreferExampleAdapter`).
- Oluşturulan randevunun ayrıntısı sözleşmedeki Geldi örneğidir (Selin Öztürk, Boya ve Fön, 200 ₺ kapora). Bu yüzden "Tamamla ve ödeme al" 1.240 ₺ gösterir.
- Akış için sözleşmeye eksik başarı örnekleri eklendi: `manageGetAppointment`, `manageSearchSlots`, `manageSignup`, `manageVerifyOtp`.
- Mevcut örnekler düzeltildi:
  - Kurulum listesi beş adımlı oldu.
  - Oturum örneğine sahibin bütün izinleri eklendi.
  - Haftalık saat örneğine `version` eklendi; uygulama If-Match için onu okuyor.
- Panelin Playwright testleri (295) yeni örneklerle geçti.

## Panel 375 px (kriter 9)
- İlk denemede Müşteriler (487 px), müşteri kartı (450 px) ve Şubeler ve saatler (448 px) yatay taşıyordu. Kenar menü daralmıyor, üst bar düğmeleri başlığın üstüne biniyordu.
- Panele telefon kırılımı eklendi: tasarım #472 ve #474, kod #476.
  - 599 px ve altında kenar menü çekmecede açılır.
  - Üst bar eylemleri alt satıra sarılır; tablolar kendi kutusunda kayar.
- `web/salon-panel/e2e/telefon.e2e.ts` bu sayfaları 375×812'de denetler: Müşteriler, müşteri kartı, KVKK ve veri, Roller, Şubeler, Personel. Google Takvim bağlantısı Profil'de değil, Personel'deki kişinin kendi kaydındadır.
