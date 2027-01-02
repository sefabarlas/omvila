# mobile/musteri/: OMVILA (müşteri uygulaması) ajan kuralları

İşletmelerin müşterilerinin uygulaması: "Randevularım bir arada." Ayda bir iki kez açılır; sakin, ferah, güven veren. Önce kök [AGENTS.md](../../AGENTS.md)'yi okuyun.

Zorunlu okuma: [kodlama-flutter.md](../../docs/standartlar/kodlama-flutter.md), [design/tasarim-sistemleri/mobil/README.md](../../design/tasarim-sistemleri/mobil/README.md) (iki ton, rezervasyon akışı, boş durumlar), [urun-kurallari.md](../../docs/urun/urun-kurallari.md).
Ekranlar: `design/ekranlar/musteri-uygulamasi/` (Acilis, Giris, GirisKod, BildirimIzni → Main, MainBos (ilk giriş), MainYaklasanYok, MainBildirimKapali, Paketler(+Bos), Profil → YRSalon(+Bos), YRHizmet, YRPersonel, YRSaat, YROnay, YRHavale, YRBasari → BeklemeKatil, BeklemeTeklif, BeklemeDoldu → RandevuDetay, RandevuErtele, ErteleKapali, Iptal → Gecmis(+Bos), Degerlendir → Odemelerim(+Bos), Izinler, HesapSil, HesapSilindi, ProfilDuzenle, Bildirimler(+Bos), Durumlar).

## Yapı ve yığın
`mobile/isletme` ile aynı yığın. Uygulama kimliği `com.omvila.app`; ad "OMVILA"; ikon petrol zemin (`design/ekranlar/bildirim-dagitim/Ikonlar.png`; ikon ve açılış görselleri `pnpm --filter @omvila/design-tokens app-icons` ile üretilir, elle düzenlenmez). Derin bağlantılar: `omvila.com.tr/{slug}` (salonu ekler, hizmet seçimini açar; online randevu kapalıysa yalnız ekler), `/r/{code}`, `/b/{code}`, `/d/{code}` (K3; yapıştırma ve QR'da eski `r.omvila.com.tr` ve kısa `omvila.com` da tanınır). Alan adını tanıtım sitesi de paylaşır: onun yolları (`siteSegments`, `brand_link.dart`) salon sayılmaz, router onları uygulama içi tarayıcıda açar (`ExternalActions.openWebPage`; dış uygulamada açılırsa bağlantı uygulamaya geri döner). Liste `scripts/check_kok_yollari.py` ile denetlenir. Yeni ekran yolu salon adıyla çakışmasın: üst düzey adı `Slug.cs` ayrılmış adlarına da eklenir.

| Yol | Ne |
|---|---|
| `lib/app/` | `providers.dart` (bütün bağımlılıklar; testler `ProviderScope` ile değiştirir), `router.dart` (adresler, oturum ve bildirim izni yönlendirmesi, derin bağlantılar), `app.dart`, `config.dart` (`--dart-define`: `API_URL`, `PRIVACY_NOTICE_URL` (OMVILA'nın aydınlatma metni), `BOOKING_URL` (rezervasyon sayfası kökü; salonun aydınlatma metni `{kök}/{slug}/aydinlatma`), `PRIVACY_NOTICE_VERSION` (yedek sürüm), `SUPPORT_EMAIL`) |
| `lib/features/<özellik>/{data,domain,presentation}` | `auth` (oturum, giriş, kod), `notifications` (push arayüzü, `FirebasePushService` + sahte, cihaz kaydı, izin, şerit), `appointments` (Randevularım), `brands` (salon ekleme, QR, derin bağlantı), `booking` (randevu alma akışı), `wallet` (Paketlerim, Ödemelerim), `profile` (Profil, Profil bilgilerim, İzinlerim, hesap silme; metinler `domain/hesap_silme_metinleri.dart`), `waitlist` (BeklemeKatil, `/b/` teklifi), `shell` (sekmeler) |
| `lib/shared/` | API çağrısı (`apiCall` → `ApiProblem`), cihaz deposu, dış eylemler (harita, takvim), durum desenleri |
| `test/helpers/` | Sahte depolar (`fakes.dart`), test verisi ve sabit saat (`fixtures.dart`), `screenApp`/`screenGoldenTest` (`harness.dart`) |

Riverpod kod üretimsiz kullanılır (T-106 (1)); "şimdi" yalnız `clockProvider`.

## Özel kurallar
- API: `/api/v1/me` (müşteri jetonu) + randevu almak için `/api/v1/public` uçları müşteri jetonuyla (sözleşmede `meBearer` güvenliği). Uçlar Dilim 5'te sözleşmeye girer.
- Sekmeler: Randevularım, Paketlerim, Profil. **Keşif/arama sekmesi yok.**
- **İlk giriş (boş):** salon keşfi olmadığı için "QR kodu okut" ve "Bağlantıyı yapıştır" (`POST /me/brands`). "Nasıl çalışır" anlatımı.
- **Yaklaşan randevu yoksa** boş ekran değil, son randevudan "Aynısını tekrar al".
- **Aydınlatma (T-154):** Giriş yalnız bilgilendirir ("aydınlatma metninde anlatıyoruz"; onay dili yok), bağlantı OMVILA'nın metnine. Randevu verisinin veri sorumlusu salondur: Son kontrol ve Bekleme listesine katıl `SalonAydinlatmaSatiri` ile salonun metnine bağlanır; istekteki `privacyNoticeVersion` salon kartından (`PublicBrand.privacyNoticeVersion`).
- **Randevu alma** rezervasyon sayfasıyla aynı akış ve kurallar ([web/rezervasyon/AGENTS.md](../../web/rezervasyon/AGENTS.md) § Akış kuralları). Telefon zaten doğrulandığı için kod adımı yoktur.
- **Ödemelerim salt okunur.** Kapora durumları: "Salon onayı bekleniyor", "Alındı", "Salon iade etti". "Havaleyi yaptım" yalnız salona bildirimdir.
- **Bildirim izni** kendi ekranımızla; "Şimdi değil" → "Hatırlatmalar SMS ile gelir" şeridi.
- **İzinlerim:** randevu mesajları kapatılamaz (açıklama metni). Salon bazında kampanya izni anahtarı; WhatsApp ve SMS ikisi de açıkken salon bazında randevu mesajı kanalı (`meUpdateMessageChannel`, KARAR-GUNLUGU K3). Son kontrol'de "SMS ile al" (salon kartının `messageChannels`'ı iki kanalı da açık gösterirken) yalnız dokunulursa `messageChannel` gönderir; dokunulmazsa İzinlerim'deki tercih korunur.
- **Hesap silme:** yaklaşan randevular iptal edilir uyarısı, silinen/korunan veri listesi, SMS koduyla onay.
- **Değerlendirme:** yalnız tamamlanan randevu, bir kez; puan, isteğe bağlı yorum, personel. Etiket yok.
- **İptal:** neden zorunlu. Son süre geçmişse buton yerine "Salonu ara". Saat değişikliği ayrı son süre.
- **Zorunlu güncelleme (T-183):** `lib/features/app_update/` (`appUpdateProvider`, `AppUpdateBoundary` uygulamanın `builder`'ında en düşük sürümün altında GuncellemeZorunlu çizer; Randevularım'daki `AppUpdateBanner` önerilen sürümün şeridi). Her Dio `appVersionInterceptorProvider` ile sürüm başlıklarını gönderir, 426 ekranı açar. Testte platform varsayılan yok (denetim yapılmaz); sürüm testleri `appPlatform` verir.

## Komutlar
```bash
cd mobile/musteri
fvm flutter run --dart-define=API_URL=http://10.0.2.2:4010
fvm flutter test
fvm flutter test --update-goldens test/goldens   # yalnız bilinçli görsel değişiklikte (goldens/ci)
OMVILA_PLATFORM_GOLDENS=1 fvm flutter test --update-goldens test/goldens   # gerçek yazı tipiyle bakmak için (git dışı)
fvm flutter analyze --fatal-infos
fvm flutter --show-test-device test integration_test -d flutter-tester --dart-define=API_URL=http://127.0.0.1:4010   # uçtan uca, Prism'e karşı (önce kökte `pnpm --filter @omvila/contracts mock`); emülatörsüz
fvm flutter build apk --debug                   # CI'da da derlenir
```
Yayın imzası: `android/app/build.gradle.kts` upload key'i `OMVILA_UPLOAD_STORE_FILE` ve `OMVILA_UPLOAD_STORE_PASSWORD` ortam değişkenlerinden okur; yoksa hata ayıklama anahtarı (mağazaya yüklenemez). Anahtar, parola, `google-services.json` depoya girmez; imzalı app bundle CI'da `mobil-yayin` iş akışında üretilir (T-134); elle başlatınca ortam (`test`/`canli`) ve Play dahili test kanalına yükleme seçilir (`PLAY_SERVICE_ACCOUNT_JSON`, D2).

Push (T-134 (6)): `android/settings.gradle.kts` `com.google.gms.google-services` eklentisini `apply false` ile tanımlar, `android/app/build.gradle.kts` yalnız `android/app/google-services.json` varsa uygular. Dosyayı `mobil-yayin` gizli değerden (`GOOGLE_SERVICES_JSON_MUSTERI_B64`) yazar; yerelde ve `ci.yml`'de dosya yoktur, `main` `createPushService` ile Firebase'i açamayınca jetonsuz `FakePushService`'e düşer. Gerçek push denemek için dosyayı Firebase konsolundan indirip yerelde aynı yola koyun; depoya eklemeyin. Jeton oturum ve izin varken açılışta ve yenilenince kaydedilir (`deviceRegistrationProvider`); bildirime dokunma `referenceType` `Appointment` ise randevu detayını açar.

iOS (A6): Team ID `N42G98X64W` (ürün sahibinin bireysel hesabı), otomatik imza. `ios/Runner/Runner.entitlements` push yetkisini taşır (`aps-environment`; App Store dışa aktarımında `production`); Universal Links `applinks:omvila.com.tr` ve test derlemeleri için `applinks:www.test.omvila.com.tr` (test sunucusu AASA'yı `APPLE_TEAM_ID` ile verir). `ios/Runner/GoogleService-Info.plist` depoya girmez (kasada); Runner hedefindeki "Firebase yapılandırması" derleme adımı dosya varsa paket kimliğini denetleyip pakete kopyalar, yoksa uygulama push'suz açılır. TestFlight'a yükleme CI'dan: Actions › `mobil-yayin-ios` › Run workflow (uygulama ve ortam seçilir; yapı numarası 100 + çalıştırma numarası; `ortam=test` varsayılan, `ortam=canli` uygulamayı `api.omvila.com.tr`, `omvila.com.tr` ve `salon.omvila.com.tr`'ye bağlar; `--dart-define` değerleri Android'le aynı betikten: `scripts/mobil-dart-define.sh <uygulama> <ortam>`, [magaza-yayini.md](../../docs/mimari/magaza-yayini.md) § 7). İş macOS çalıştırıcısında `flutter build ios --config-only` + `xcodebuild archive` ve `-exportArchive` (`destination=upload`) çalıştırır; imza otomatik, App Store Connect API anahtarıyla (Admin rolü; dağıtım sertifikası bulutta yönetilir). PR'da yalnız derlenip imzalanır. Gizli değerler: `APP_STORE_CONNECT_KEY_ID`, `APP_STORE_CONNECT_ISSUER_ID`, `APP_STORE_CONNECT_KEY_P8_B64`, `GOOGLE_SERVICE_INFO_PLIST_{MUSTERI,ISLETME}_B64`; önerilen `APPLE_DEVELOPMENT_CERT_P12_B64` + `APPLE_DEVELOPMENT_CERT_PASSWORD` (yoksa xcodebuild her çalıştırmada yeni Apple Development sertifikası oluşturur). Mac'ten elle yükleme yedek yoldur; yapı numarası son CI yapısından büyük verilir: `fvm flutter build ipa --release --build-number=<n> --export-options-plist=ios/ExportOptions.plist --dart-define=…` derleyip doğrudan yükler (Xcode'da oturum açık Apple hesabıyla). Yükleme yarıda kalırsa `xcodebuild -exportArchive -archivePath build/ios/archive/Runner.xcarchive -exportOptionsPlist ios/ExportOptions.plist -exportPath build/ios/upload -allowProvisioningUpdates` ile tekrarlanır. Yüklenen yapı TestFlight'tan kurulup açılışta API'ye bağlandığı denenir.
