# mobile/isletme/: OMVILA İşletme ajan kuralları

Salon çalışanının uygulaması: "İşim cebimde." Gün içinde ayakta, hızlı, durum odaklı. Önce kök [AGENTS.md](../../AGENTS.md)'yi okuyun.

Zorunlu okuma: [kodlama-flutter.md](../../docs/standartlar/kodlama-flutter.md), [design/tasarim-sistemleri/mobil/README.md](../../design/tasarim-sistemleri/mobil/README.md) ve `flutter.md`, [roller-yetkiler.md](../../docs/alan/roller-yetkiler.md).
Ekranlar: `design/ekranlar/isletme-uygulamasi/` (Acilis, Giris, GirisKod, BildirimIzni → Main(Bugün), MainBos, MainBildirimKapali, MainSaltOkunur → Takvim, TakvimBos, TakvimKapali → RandevuDetay, RandevuIslem, KaporaOnay, OdemeAl, YeniRandevu → Sira, SiraEkle, SiraBos → Musteriler, MusterilerAramaYok, MusterilerBos, MusteriKarti, MusteriKartiYeni → Bildirimler, BildirimlerBos, Profil (Menü), Profilim, FotografKirp, Ayarlar, LogoKirp, BildirimAyar). Dilim 10 Parça 1: Kayit → GirisKod → MainKurulum; Menü › Kurulum: IsletmeBilgileri, CalismaSaatleri, CalismaSaatleriAralik, OzelGunEkle, OzelGunEkleOzelSaat, Hizmetler, HizmetlerBos, HizmetSablon, HizmetEkle, KategoriEkle, Personel, PersonelBos, PersonelEkle, PersonelDetay, IzinEkle, RezervasyonSayfasi, KaporaIban, RandevuKurallari.

## Yapı ve yığın
Flutter 3.50+, Riverpod (elle sağlayıcı; kod üretimi neden yok: T-107), go_router, `omvila_ui` (tema + ortak widget'lar), `omvila_api` (`packages/api-client-dart`), `flutter_secure_storage`, `lucide_icons_flutter`, `flutter_svg`, `share_plus`, `url_launcher` ("Ara"/"SMS": tel:/sms:), `image_picker` (Profilim fotoğrafı ve işletme logosu; galeriden, `imagePickerProvider`, testte sahte), `image` (yalnız kırpılan fotoğrafı JPEG'e kodlamak; çözme ve çizim `dart:ui`'da). `firebase_core` + `firebase_messaging` (`FirebasePushService`; Firebase yapılandırması yoksa ve testte `FakePushService`), `sms_autofill` imzalı Android derlemesiyle eklenir.

Yapı: `lib/app/` (uygulama, router, sağlayıcılar: `apiProvider`, `clockProvider`, `keyValueStoreProvider`, `pushServiceProvider`), `lib/features/<özellik>/{data,presentation}`, `lib/shared/`. Testler `test/helpers/fake_api.dart` (`Harness`: sözleşme uçlarını taklit eden HTTP bağdaştırıcısı, bellekte depo, sahte push, sahte `ExternalLauncher`, sabit saat; takvim/randevu verisi `appointment_fixtures.dart`) ve `test/helpers/screen_golden.dart` (390×844, açık/koyu/1.3×; `test/goldens/ci/`). Uygulama kimliği `com.omvila.isletme`; ad "OMVILA İşletme"; ikon mercan zemin (`design/ekranlar/bildirim-dagitim/Ikonlar.png`, `packages/design-tokens/assets/app/app-icon-isletme.svg`; ikon ve açılış görselleri `pnpm --filter @omvila/design-tokens app-icons` ile üretilir, elle düzenlenmez).

## Özel kurallar
- API yüzeyi `/api/v1/manage` (salon paneliyle aynı uçlar ve izinler). Menü ve eylemler `session.permissions` ile.
- Sekmeler: Bugün, Takvim, Müşteriler, Bildirimler, Menü (eski Profil; Dilim 10, S-30; ikon `menu`). Menü bölümleri: İşletme, Kurulum, Hesap; Kurulum ve Hesap yalnız `settings.manage` ile görünür; Personel rolünde yalnız başlıksız Bildirim ayarları ve Ayarlar (tema) satırları kalır. Uygulamada ekranı henüz olmayan satır gösterilmez. Prim kutuları Primim ekranını açar (ayrıntı, hafta, son primler). Alt sekme çubuğu yüzen koyu hap (64 pt, kenarlardan 16, alttan 24); içerik altında 104 boşluk.
- **Bugün:** bento (sıradaki randevu `blok-marka`, onay bekleyen `blok-vurgu`, sıra `blok-kum`), gün akışı listesi, kaydırma eylemleri (Geldi, Ara) ve her birinin buton karşılığı.
- **Personel rolü:** yalnız kendi randevuları ve kendi primi; müşteri telefonu maskeli (arama butonu yine çalışır); onay butonları yok.
- **Bildirim izni:** kendi ekranımızla istenir. "Şimdi değil" → Bugün'de kapatılabilir şerit ("onay bekleyen talepler kaçabilir").
- **Kapora geldi mi?** alt sayfası: tutar, açıklama kodu, müşteri havale bildirdiyse saati, kalan süre; "Kapora geldi" birincil, "Henüz gelmedi, hatırlat" ikincil (Dilim 4).
- **Tamamla ve ödeme al:** yöntemler Nakit / Kart (salonun POS'u) / Havale / Paketten; "İkinci ödeme ekle"; uygulamada ödeme alınmaz, yalnız kaydedilir (Dilim 5).
- **Kapıda sıra:** numara her gün 1'den; "Başlat" randevuya çevirir.
- Salt okunur abonelikte kırmızı şerit; yeni randevu pasif.
- Sözleşmede `format: date` olan alanlara ve sorgulara gün olarak düz `DateTime` verilir (`parseLocalDate("2026-11-25")`, omvila_ui); üretilmiş istemci "yyyy-MM-dd" yazar, dizi sorguları sözleşmedeki biçimle gider (T-110). Yanıttaki günü metne `localDateOf` (omvila_ui) çevirir.
- Push bildirimine dokununca ilgili ekran açılır (randevu detayı, kapora, değerlendirme).
- **Fotoğraf ve logo kırpma** (ürün sahibi kararı, 6 Aralık 2026; FotografKirp, LogoKirp): galeriden seçim (uzun kenar 2048'e küçültülür) → tam ekran kırpma sayfası (`lib/shared/image_crop_screen.dart`; saf Flutter, yerel kırpıcı yok). Çerçeve ikisinde de kare; sürükleme ve iki parmakla yakınlaştırma, kaydırıcı yok; ekran okuyucuda artır/azalt eylemi yakınlaştırır. Fotoğraf çerçeveyi her zaman doldurur (en küçük ölçek = kaplama), yuvarlak maskeyle önizlenir, JPEG gider. Logo sığacak kadar uzaklaştırılabilir, boş alan saydam (dama deseni), PNG gider. 400 × 400 alt sınırı kırpılan bölgenin kaynak kenarına uygulanır (logoda dolgu sayılmaz; resmin çerçevedeki uzun kenarı ölçülür); küçükse büyütme yapılmaz, "en az 400" hatası kırpma sayfasında görünür. Çıktı kenarı = min(kırpılan kaynak kenarı, 1024). İmza denetimi seçilen dosyada, imza + 2 MB denetimi kırpılmış çıktıda. Hesap saf fonksiyonlarda (`lib/shared/image_crop.dart`); testte `FakeImageCropper` (`test/helpers/fake_cropper.dart`).

## Komutlar
```bash
cd mobile/isletme
fvm flutter run --dart-define=API_URL=http://10.0.2.2:4010   # Prism mock (Android emülatör)
fvm flutter test
fvm flutter test --update-goldens   # yalnız bilinçli görsel değişiklikte
fvm flutter analyze --fatal-infos
fvm flutter --show-test-device test integration_test -d flutter-tester --dart-define=API_URL=http://127.0.0.1:4010   # uçtan uca, Prism'e karşı (önce kökte `pnpm --filter @omvila/contracts mock`); emülatörsüz
```
Yayın imzası: `android/app/build.gradle.kts` upload key'i `OMVILA_UPLOAD_STORE_FILE` ve `OMVILA_UPLOAD_STORE_PASSWORD` ortam değişkenlerinden okur; yoksa hata ayıklama anahtarı (mağazaya yüklenemez). Anahtar, parola, `google-services.json` depoya girmez; imzalı app bundle CI'da `mobil-yayin` iş akışında üretilir (T-134).

Push (T-134 (6)): `android/settings.gradle.kts` `com.google.gms.google-services` eklentisini `apply false` ile tanımlar, `android/app/build.gradle.kts` yalnız `android/app/google-services.json` varsa uygular. Dosyayı `mobil-yayin` gizli değerden (`GOOGLE_SERVICES_JSON_ISLETME_B64`) yazar; yerelde ve `ci.yml`'de dosya yoktur, `main` `createPushService` ile Firebase'i açamayınca jetonsuz `FakePushService`'e düşer. Gerçek push denemek için dosyayı Firebase konsolundan indirip yerelde aynı yola koyun; depoya eklemeyin. Jeton oturum ve izin varken açılışta ve yenilenince kaydedilir (`deviceRegistrationProvider`); bildirime dokunma `referenceType` `Appointment` ise randevu detayını açar.

iOS (A6): Team ID `N42G98X64W` (ürün sahibinin bireysel hesabı), otomatik imza. `ios/Runner/Runner.entitlements` push yetkisini taşır (`aps-environment`; App Store dışa aktarımında `production`). `ios/Runner/GoogleService-Info.plist` depoya girmez (kasada); Runner hedefindeki "Firebase yapılandırması" derleme adımı dosya varsa paket kimliğini denetleyip pakete kopyalar, yoksa uygulama push'suz açılır. TestFlight'a yükleme (yapı numarası her yüklemede artar; `--dart-define` değerleri `mobil-yayin`'deki gibi): `fvm flutter build ipa --release --build-number=<n> --dart-define=…`, ardından `xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive -exportOptionsPlist ios/ExportOptions.plist -exportPath build/ios/upload -allowProvisioningUpdates` (`destination=upload`, Xcode'da oturum açık Apple hesabıyla). iOS CI işi yok (App Store Connect API anahtarı gerekir; sonraki adım).
