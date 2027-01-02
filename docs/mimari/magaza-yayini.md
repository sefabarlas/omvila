# Mağaza yayını (D2): App Store ve Google Play

Yol haritası [D2](../urun/yol-haritasi.md) (T-134, K4). Bu belge iki uygulamanın mağazaya çıkışı için gereken her şeyi tek yerde toplar: kalan adımlar ve kimin yapacağı, mağaza metinleri, gizlilik formlarının cevapları, inceleme notları, ekran görüntüleri ve derleme. Hesap, imza ve Firebase geçmişi [acik-sorular.md](../acik-sorular.md) T-134'tedir; burada tekrarlanmaz.

| | Müşteri uygulaması | İşletme uygulaması |
|---|---|---|
| Klasör | `mobile/musteri` | `mobile/isletme` |
| Mağaza adı | OMVILA | OMVILA İşletme |
| Kimlik (iOS ve Android) | `com.omvila.app` | `com.omvila.isletme` |
| App Store Connect SKU | `omvila-musteri` | `omvila-isletme` |
| Cihaz | Yalnız iPhone (`TARGETED_DEVICE_FAMILY = 1`), Android telefon | Aynı |
| Fiyat | Ücretsiz, uygulama içi satın alma yok | Aynı |

Gizli değerler (anahtar, keystore, parola, .p8, hizmet hesabı JSON'u) ürün sahibinin şifreli kasasındadır; bu belgede yalnız adları geçer. Hesaplara giriş, mağazaya yükleme, inceleme gönderimi ve canlı sunucudaki değişiklik ürün sahibinin işidir.

## 1. Durum (19 Aralık 2026)

İşaretler: **(c)** bitti, **(a)** depoda yapılabilir, **(b)** ürün sahibi hesapta veya sunucuda yapar, **(k)** önce ürün kararı gerekir.

| Konu | Durum | Not |
|---|---|---|
| Apple bireysel hesap, App ID'ler, App Store Connect kayıtları | (c) | T-134 (5); şirket tescilini beklemez |
| APNs anahtarı, iOS Firebase, TestFlight'ta push | (c) | A6, 12 Aralık |
| iOS CI yüklemesi, ortam seçimi | (c) | `mobil-yayin-ios` (#529) |
| Android upload key'ler, `google-services.json`, FCM | (c) | T-134 (3), (6) |
| Android imzalı app bundle CI'da | (c) | `mobil-yayin`; ortam seçimi ve Play yüklemesi #535, § 7 |
| Mağaza metinleri | (c) | § 3; App Store Connect'e girmek (b): § 2.2 |
| App Store gizlilik etiketleri, Play Veri güvenliği | (c) | § 4; formu doldurmak (b) |
| İnceleme notları | (c) | § 5.2; müşteri uygulamasındaki hesap silme yolu 19 Aralık'ta düzeltildi |
| Ekran görüntüsü listesi ve üretimi | (c) | § 6; set 23 Aralık'ta müşteri 8, işletme 10 görsele çıkarıldı (§ 6.2); dosyalar depo dışında, ürün sahibine teslim edildi |
| Derleme ayarları (`--dart-define`) | (c) | § 7; canlı yapı 119 (18 Aralık) doğru adreslerle TestFlight'ta; incelemeye giden yapı iki uygulamada **127** (23 Aralık, `d8a5146b`) |
| App Store gönderimi | (b) | İki uygulama 1.0.0 (127) ile 23 Aralık 2026'da gönderildi, durum "İncelemeyi Bekliyor" (§ 2.2) |
| İnceleme ekibinin girişi (telefon + kod) | (c) | #543; canlıda açık (iki numara ve kod `production.env`'de, 17 Aralık) |
| Demo işletme (canlı) | (b) | § 5.1: "Kuaför Defne" kuruldu (durum `Active`, 19.12.2026): 18 hizmet, 7 personel, 6 uydurma müşteri, 21.12–2.1 arasında 10 onaylı randevu; randevu hatırlatmaları kapalı; müşteri inceleme numarası hiç girmedi |
| OMVILA İşletme'de hesap silme | (c) | § 8 R1: Apple 5.1.1(v); API, uygulama, platform paneli main'de (#568, #570, #571, #573, #576) |
| Canlıda platform panelinin "Kapatma talebi" sekmesi | (c) | 19 Aralık'ta `canli-dagitim` ile `53a4e14b` canlıda (önce test sunucusunda denendi); #572, #573, #576 dahil |
| Gönderilecek iOS yapısı | (b) | 19 Aralık: iki uygulama canlı ortamla yapı 122 (`53a4e14b`, R6 Info.plist dahil) TestFlight'a yüklendi. K3 birleşirse `mobil-yayin-ios` (ikisi, canli) yeniden çalıştırılır; gönderimde ortamı `canli` olan en son yapı seçilir (§ 7.3) |
| İşletme uygulamasında kontör ve abonelik satın alma | (c) | § 8 R2: karar 17 Aralık 2026; satın alma akışları uygulamadan kaldırıldı |
| Play hesap silme bağlantısı (web) | (a) | § 8 R3: `https://omvila.com.tr/yasal/hesap-silme/` (tanıtım sitesi; açılışa kadar test sunucusunda) |
| Play öne çıkan görsel (1024 × 500) | (c) | § 6; `design/ekranlar/bildirim-dagitim/PlayOneCikan*.png`, yükleme (b) |
| Play bireysel hesap, uygulama kayıtları, dahili test | (c) | § 2.1; hesap doğrulandı, iki uygulama 02.01.2027'de dahili testte (yapı 54) |
| Play kapalı test ve üretim | (b) | § 2.1 adım 9 ve 10; 12 kişi, 14 gün |
| Play App Signing parmak izinin sunucuya girilmesi | (c) | § 2.1 adım 6; test ve canlı, 02.01.2027 |
| Canlı ortamda push (FCM hizmet hesabı) | (b) | `deploy/production/env.example` `PUSH_FCM_*` |
| Hukuk metinleri H-01…H-05 | (b) | Taslaklar yayında; mağaza için gizlilik bağlantısı bugün de çalışır |

## 2. Ürün sahibinin adımları

### 2.1 Google Play (bireysel hesap)

1. **Şirket tescili ve vergi levhası.** ✅ Şahıs işletmesi, işe başlama 09.12.2026, ticaret unvanı **OMVILA** (T-134 (1)). Levhadaki unvan ve iş yeri adresi 19.12.2026'da teyit edildi; adres ve kimlik numaraları depoya yazılmaz, levha ürün sahibinde.
2. **Hesap türü: bireysel** (ürün sahibi kararı, 29.12.2026; T-134 (1)'deki kurumsal hesap kararının yerine). D-U-N-S gerekmez, CRIF'e başvurulmaz. Neden: Apple üzerinden yapılan D-U-N-S talebi (takip no 11417873) 29.12.2026'da "ad ticaret sicilinde kayıtlı değil" gerekçesiyle olumsuz sonuçlandı. Bilinen risk: Google, ticari faaliyet için kuruluş hesabını öneriyor; kuruluş hesabını yalnız finans, sağlık, VPN ve devlet uygulamalarında zorunlu tutuyor. İleride kuruluş hesabı açılırsa uygulamalar Play'in uygulama aktarımıyla taşınabilir; bireyselden kuruluşa aktarım için özel bir kural Google'ın sayfasında yazmıyor, o zaman teyit edilir.
3. **Play Console bireysel hesap.** ✅ 30.12.2026'da açıldı, kayıt ücreti ödendi. Kimlik (ikinci gönderimde), Android cihaz ve telefon doğrulandı ✅ (02.01.2027); "Uygulama oluştur" açık. Kimlikte adres belgesi, ödeme profilindeki ad ve adresle aynı olmalıdır. **Satıcı statüsü:** Google bütün hesaplardan ister. Kendi sayfasına göre AEA ve Birleşik Krallık'ta dağıtım yapmayan hesap "satıcı değil" beyan edebilir; "satıcı" beyan eden bireysel hesabın telefonu ve adresi Play'de herkese görünür. Ülke yalnız Türkiye kalmalıdır; AEA veya Birleşik Krallık eklenirse beyan önce güncellenir. Ürün sahibi 30.12.2026'da **"satıcı değil"** beyan etti ✅. Hesap türü "Kişisel", geliştirici adı **OMVILA** (yasal addan farklı olabilir), yasal ad ve adres kimlikteki gibi. Play'de yasal ad, ülke ve geliştirici e-postası görünür; açık adres uygulamadan gelir elde edilirse veya "satıcı" beyan edilirse gösterilir (uygulamalar ücretsiz, uygulama içi satın alma yok). Kayıt ücreti 25 ABD doları, ürün sahibinin kartıyla (ön ödemeli kart geçmez). Google kimlik belgesi isteyebilir; ayrıca Play Console mobil uygulamasıyla bir Android cihaz doğrulanır.
4. **İki uygulama kaydı.** ✅ 02.01.2027. Varsayılan dil Türkçe (tr-TR), uygulama, ücretsiz. Adlar "OMVILA" ve "OMVILA İşletme". Paket adları (`com.omvila.app`, `com.omvila.isletme`) kayıt formunda girildi.
5. **İlk iç test sürümü (elle).** ✅ 02.01.2027: iki uygulamada yapı 54 (1.0.0), ortam `canli`, `c9c5fadc`; test listesi "OMVILA ekip" (yalnız ürün sahibi). Google inceleyene kadar Play'de geçici ad görünür ("com.omvila.app (unreviewed)"). Play, yeni bir uygulamanın ilk app bundle'ını API'den kabul etmez.
   1. GitHub › Actions › `mobil-yayin` › Run workflow: uygulama `ikisi`, ortam `canli`, Play `yok`.
   2. İş bitince çalıştırmanın Artifacts bölümünden `musteri-aab` ve `isletme-aab`'yi indirin.
   3. Play Console › uygulama › Test › Dahili test › Yeni sürüm: Play App Signing'i kabul edin (Google'ın oluşturduğu anahtar), app bundle'ı yükleyin, sürüm notu § 3.3, test kullanıcısı listesine kendi Google hesabınızı ekleyin, sürümü yayınlayın.
6. **Play App Signing parmak izi.** ✅ 02.01.2027: test ve canlı sunucuda; `assetlinks.json` ikisinde 200. Google yeni uygulamaları kuantum uyumlu imzayla açıyor ve `com.omvila.app` için üç anahtar tutuyor; üçü de yazılır, konsoldaki hazır JSON yalnız birini gösterir. Play Console › `com.omvila.app` › Google Play ile korunanlar › Uygulama imzalama sayfasındaki SHA-256'lar (gizli değildir), upload key ile birlikte virgülle:
   - Android 16 ve öncesi ("Önceki uygulama imzalama anahtarları"): `F6:44:25:31:87:46:E2:42:B3:12:F6:D4:41:4D:70:C2:12:0F:F4:AA:7D:89:BA:03:10:0B:1E:D8:CB:CD:70:C1`
   - Android 17 ve sonrası, klasik: `21:CA:5B:AC:01:D5:13:B5:EB:53:E6:DA:A1:66:2E:66:81:D8:EA:A3:1E:FA:48:84:84:11:50:C1:9C:62:1C:33`
   - Android 17 ve sonrası, kuantum sonrası: `39:7A:E6:BB:CB:6A:5D:3A:49:9B:24:0E:53:66:D2:32:00:4A:54:27:AD:DC:55:1A:38:BB:D1:78:8C:42:F3:88`
   - Upload key: `2D:C4:D6:54:B7:33:8E:D9:A1:00:ED:20:BE:32:0A:24:23:B0:01:2F:AA:62:66:13:33:9F:1E:2E:A1:20:D5:AB`

   Değer ortam dosyasında `ANDROID_CERT_SHA256`'dadır ve yalnız `rezervasyon` servisi okur; değişince `up -d --no-deps rezervasyon` yeter, API yeniden başlatılmaz.
   Ardından `https://omvila.com.tr/.well-known/assetlinks.json` 200 dönmeli. Play Console › Derin bağlantılar sayfası `omvila.com.tr`'yi doğrulanmış göstermeli. İşletme uygulamasında derin bağlantı yoktur, bu adım yalnız müşteri uygulaması içindir.
7. **Dahili testte deneme.** Sürüyor: 02.01.2027'de iki uygulama Play'den kuruldu (Android 16, yapı 54; yayından sonraki ilk dakikalarda "Öğe bulunamadı" verdi, yaklaşık yarım saat içinde düzeldi) ve telefon `omvila.com.tr`'yi doğrulanmış sayıp bağlantıyı OMVILA'ya yönlendiriyor ✅; giriş ve push denenecek. Yüklemeden sonra Play'in otomatik testi uygulamaları gezer ve uydurma numarayla kod isteyebilir. Denenecekler: Play'den kurulan iki uygulamada: açılışta API'ye bağlanma, giriş kodu, push (müşteri iptali işletme uygulamasına gelir), müşteri uygulamasında `omvila.com.tr/{slug}` bağlantısının uygulamayı açması.
8. **Hizmet hesabı (CI'dan sonraki yüklemeler için).** Google Cloud'da (Play'e bağlı proje) `omvila-play-yayin` adlı hizmet hesabı ve JSON anahtarı oluşturun; Play Console › Kullanıcılar ve izinler › Yeni kullanıcı davet et: hizmet hesabının e-postası, iki uygulamaya "Sürümleri test kanallarına yayınla" izni (üretim izni gerekmez). JSON'u kasaya koyun ve GitHub › Settings › Secrets › Actions'a `PLAY_SERVICE_ACCOUNT_JSON` olarak ekleyin. Bundan sonra Play `internal` seçilerek `mobil-yayin` dahili test kanalına yükler (§ 7.2).
9. **Mağaza girişi ve uygulama içeriği.** § 3 metinleri, § 6 görselleri, § 4.2 Veri güvenliği, uygulama erişimi (§ 5), reklam yok, içerik derecelendirmesi (IARC anketi, § 3.4), hedef kitle 18 yaş ve üstü, haber uygulaması değil, devlet uygulaması değil, finansal özellik yok, sağlık özelliği yok, hesap silme bağlantısı (§ 8 R3).
10. **Kapalı test ve üretim.** Kasım 2023'ten sonra açılan bireysel hesaplarda üretimden önce kapalı test zorunludur: en az 12 kişi, aralıksız en az 14 gün testte kalır (dahili test sayılmaz). Varsayım: şart uygulama başınadır, aynı 12 kişi iki uygulamayı da deneyebilir. Google testçilerin uygulamayı gerçekten kullanıp kullanmadığını ve geri bildirimi sorar. Süre dolunca üretim erişimi istenir (yanıt genelde 7 gün içinde), sonra sürüm Üretim kanalına yükseltilir, ülke Türkiye, incelemeye gönderilir. Tahmin: Ocak 2027 sonu.

### 2.2 App Store (şirket tescilini beklemez): gönderim listesi

Hedef: iki uygulama en geç **23 Aralık 2026**'de incelemede (canlıya çıkış 26 Aralık; inceleme birkaç gün sürebilir). Her madde iki uygulama için yapılır; "OMVILA" müşteri, "OMVILA İşletme" işletme uygulamasıdır. Değerler bu belgededir, gizli değerler kasadadır.

**Durum (23 Aralık 2026):** iki uygulama 1.0.0 (127) ile gönderildi, App Store Connect'te "İncelemeyi Bekliyor". Yayın elle yapılacak.

**20 Aralık (Pazar): canlı ortam**

- [x] GitHub › Actions › `canli-dagitim` › Run workflow: güncel `main`; Environment onayını verin (19 Aralık, `53a4e14b`). Platform panelinde Onaylar › "Kapatma talebi" sekmesi görünmeli (incelemeci sahibin "Hesabı sil" akışını denerse talep buraya düşer).
- [x] Demo işletmeyi tamamlayın (§ 5.1): işletme inceleme numarasıyla OMVILA İşletme'ye girin, Bugün'deki kurulum adımlarını bitirin (rezervasyon bağlantısını paylaşma adımı dahil; işletme `Onboarding`'den `Active`'e geçer). Uydurma adlarla 5–6 müşteri ve önümüzdeki iki haftaya dağılmış 8–10 randevu ekleyin; en az biri "Onay bekliyor" olsun. Gerçek kişi adı ve telefonu kullanmayın. **Yapıldı (19.12.2026):** işletme `Active`; müşteriler `0528 000 01 0x` bloğunda (tahsis edilmemiş), randevular panelden "Müşteriye mesaj gönder" kapalı girildi, bu işletmede hatırlatmalar kapatıldı (Ayarlar › Bildirimler ve SMS), gönderilen mesaj yok. "Onay bekliyor" randevu yok: yalnız rezervasyon sayfasındaki talepten doğar, gerçek bir telefona kod ister. Tarihi geçen randevular "Gelmedi"ye döner; inceleme Ocak'a uzarsa gönderimden önce ileri tarihli randevu eklenir.
- [x] Müşteri inceleme numarasını **kullanmayın**: incelemeci boş ekrandaki "Bağlantıyı yapıştır" ile başlar (§ 5.2 notu); bu düğme yalnız salonu olmayan müşteride görünür. Müşteri akışını kendi numaranızla deneyin: `https://omvila.com.tr/kuafor-defne` bağlantısını yapıştırın, bir randevu talebi gönderin, işletme uygulamasında talebin geldiğini görün, sonra talebi iptal edin. **Yapıldı:** akış ürün sahibinin kendi numarasıyla denendi.

**21 Aralık (Pazartesi): yapı**

- [x] Kanal tercihi (K3) PR'ı o gün birleşecekse bekleyin; birleşmeyecekse beklemeyin, ilk sürüm onsuz gider. **Birleşti (#588, #599); yapı 127 içeriyor.**
- [x] GitHub › Actions › `mobil-yayin-ios` › Run workflow: uygulama `ikisi`, ortam `canli`. İş bitince yapı numarası 100 + çalıştırma numarasıdır (iş günlüğünde "Yapı numarası: …, ortam: canli"). **23 Aralık:** çalıştırma 27, yapı **127**, ortam `canli`, `d8a5146b`; zorunlu güncelleme (T-183) içindedir. Müşteri işi GitHub'da macOS makinesi bulunamadığı için altı kez iptal oldu, yedinci denemede geçti; numara yeniden denemede değişmez.
- [x] Yapı TestFlight'ta "Hazır" olunca iPhone'a kurun: açılışta API'ye bağlanma, iki inceleme numarasıyla giriş, işletmede Menü › Hesap › Hesabı sil ekranının açılması (göndermeden geri dönün), müşteri iptalinin işletmeye push olarak gelmesi. **23 Aralık:** ürün sahibi 127'yi iki uygulamada telefonda denedi, sorun yok; müşteri inceleme numarası bilerek kullanılmadı.

**21–22 Aralık: App Store Connect** (her uygulama için)

- [x] Uygulama Bilgileri: alt başlık (§ 3.1 / § 3.2), birincil ve ikincil kategori (§ 3.4), içerik hakları "üçüncü taraf içerik yok", yaş derecelendirmesi anketi (§ 3.4 cevapları), gizlilik politikası URL'si `https://omvila.com.tr/yasal/kvkk/`. **Sonuç:** 4+. Apple anketindeki kullanıcı içeriği sorusuna iki uygulamada "Hayır" dendi; IARC cevabı § 3.4'teki gibi kalır.
- [x] Fiyat ve Bulunabilirlik: Ücretsiz; ülkeler yalnız Türkiye. Apple Silicon Mac ve Apple Vision Pro'da sunum iki uygulamada kapatıldı (ürün sahibi, 23 Aralık): oralarda denenmedi, varsayılan açıktır.
- [x] Uygulama Gizliliği: § 4.1 tablosu (izleme yok, her tür "kullanıcıya bağlı", amaç "Uygulama İşlevselliği"); Yayınla. **Yayınlandı (23 Aralık):** OMVILA 8, OMVILA İşletme 11 tür.
- [x] Sürüm 1.0.0 sayfası: tanıtım metni, açıklama, anahtar kelimeler (§ 3), destek URL'si `https://omvila.com.tr/yasal/iletisim/`, pazarlama URL'si `https://omvila.com.tr`, telif hakkı satırı "2026 " + satıcı adı, 6,9 inç ekran görüntüleri (§ 6.2'deki PNG'ler, sırayla: müşteri 8, işletme 10). **Yüklenen (23 Aralık):** müşteri 8, işletme 10 görsel. App Store Connect'in zorunlu alanı artık 6,1/6,3 inç (1179 × 2556); 1290 × 2796 dosyalar bu boyuta küçültülerek yüklendi, öbür boyutlar bundan ölçeklenir.
- [x] Yapı: 21 Aralık'ta `canli` ortamıyla yüklenen yapıyı seçin; numarasını iş günlüğündeki "Yapı numarası: …, ortam: canli" satırıyla karşılaştırın (§ 7.3). Şifreleme sorusu çıkmaz (`ITSAppUsesNonExemptEncryption = false`). **Seçilen:** 127.
- [x] Uygulama İncelemesi Bilgileri: "Oturum açma gerekli" işaretli; kullanıcı adı alanına uygulamanın inceleme numarası (müşteride müşteri, işletmede sahip numarası; `0` ile değil `5…` diye 10 hane), parola alanına inceleme kodu; Notlar'a § 5.2'deki İngilizce metin (`< >` değerleri doldurulmuş); iletişim bilgisi sizin ad, telefon ve e-postanız.
- [x] Sürüm yayını: "Bu sürümü elle yayınla".

**22 Aralık (en geç 23 Aralık): gönderim**

- [x] Her iki uygulamada "İncelemeye Ekle" › "İncelemeye Gönder". Durum "İncelemeyi Bekliyor" olmalı. **23 Aralık:** ikisi de "İncelemeyi Bekliyor".
- [ ] İnceleme sürerken `AUTH_OTP_REVIEW_*` değerlerine ve demo işletmeye dokunmayın; Apple'ın mesajlarını App Store Connect › Uygulama İncelemesi'nden izleyin. Ret gelirse metni olduğu gibi depoya (bu belgenin § 8'ine) taşıyın.

**Onaydan sonra**

- [ ] "Bu sürümü yayınla" (26 Aralık açılışıyla birlikte veya önce).
- [ ] İnceleme girişini kapatın: `production.env`'de `AUTH_OTP_REVIEW_PHONES` ve `AUTH_OTP_REVIEW_CODE` boşaltılır, API yeniden başlatılır (§ 5.1). Sonraki sürüm gönderiminde yeniden açılır.

## 3. Mağaza metinleri

Ses tonu [urun-kurallari.md](../urun/urun-kurallari.md) § Ses ve ton: "siz", ünlem, emoji, "lütfen", "kolayca", "sadece", "başarıyla" yok. Canlıda çalışmayan kanal vaat edilmez: WhatsApp (T-177) açılana kadar metinlerde geçmez, hatırlatma kanalı "bildirim veya mesaj" diye yazılır. Fiyat, deneme süresi ve kontör adedi yazılmaz (S-14 ve plan kararları değişebilir). Sınırlar: App Store ad ve alt başlık 30, tanıtım metni 170, anahtar kelimeler 100, açıklama 4000; Play ad 30, kısa açıklama 80, tam açıklama 4000 karakter.

Bağlantılar (iki uygulama, iki mağaza):

| Alan | Değer |
|---|---|
| Gizlilik politikası | `https://omvila.com.tr/yasal/kvkk/` |
| Destek URL'si | `https://omvila.com.tr/yasal/iletisim/` |
| Pazarlama URL'si (App Store, isteğe bağlı) | `https://omvila.com.tr` |
| Destek e-postası (Play zorunlu) | `info@omvila.com.tr`; uygulamanın Yardım sayfasındaki adresle aynı (`OMVILA_SUPPORT_EMAIL`, § 7.1) |

### 3.1 OMVILA (müşteri)

**Ad:** OMVILA
**Alt başlık (App Store):** Salon randevularınız bir arada
**Kısa açıklama (Play):** Kuaför, berber ve güzellik salonu randevularınızı tek yerde görün ve yönetin.
**Tanıtım metni (App Store):** Gittiğiniz salonları bir kez ekleyin; randevu alın, saatini değiştirin, bekleme listesine katılın ve hatırlatmaları telefonunuzda alın.
**Anahtar kelimeler (App Store):** `randevu,kuaför,berber,güzellik,salon,spa,diyetisyen,manikür,rezervasyon,hatırlatma`

**Açıklama:**

> Kuaförünüzün, berberinizin, güzellik salonunuzun randevuları tek uygulamada.
>
> OMVILA, randevuyla çalışan salonların müşterileri içindir. Salonunuz OMVILA kullanıyorsa paylaştığı bağlantıyı açın veya QR kodunu okutun; salon uygulamanıza eklenir.
>
> Randevu alın
> Hizmeti, personeli ve boş saati seçin, randevu talebinizi gönderin; salon onaylayınca haber veririz. Kapora isteyen salonlarda havale bilgileri ve açıklama kodu ekranda görünür; havaleyi yaptığınızda salona tek dokunuşla bildirirsiniz. Ödeme salonla aranızdadır; OMVILA ödeme almaz.
>
> Randevularınızı yönetin
> Farklı salonlardaki yaklaşan ve geçmiş randevularınız tek listede. Salonun izin verdiği süre içinde saati değiştirin veya iptal edin, randevuyu takviminize ekleyin, salonun yerini haritada açın.
>
> Boşalan saati kaçırmayın
> İstediğiniz gün doluysa bekleme listesine katılın. Saat boşalınca haber veririz; teklif süresi içinde saati alabilirsiniz.
>
> Paketleriniz ve ödemeleriniz
> Aldığınız paketlerde kalan seansları, salonda yaptığınız ödemeleri ve sadakat kartı ilerlemenizi görün.
>
> Hatırlatmalar
> Randevunuz yaklaşınca bildirim gelir. Bildirimlere izin vermezseniz hatırlatmalar mesajla gelir.
>
> Değerlendirin
> Tamamlanan randevunuzu puanlayın, isterseniz yorum yazın.
>
> Verileriniz
> Randevu bilgileriniz randevu aldığınız salona aittir; bir salon başka salondaki randevularınızı görmez. Kampanya mesajlarını salon bazında açıp kapatabilir, hesabınızı uygulamadan silebilirsiniz.
>
> OMVILA müşteriler için ücretsizdir.

### 3.2 OMVILA İşletme

**Ad:** OMVILA İşletme
**Alt başlık (App Store):** Randevu ve salon yönetimi
**Kısa açıklama (Play):** Takvim, onay bekleyen talepler, kapıda sıra ve kasa; salonunuzun günü cebinizde.
**Tanıtım metni (App Store):** Sıradaki müşteri, onay bekleyen talepler, kapora ve kapıdaki sıra tek ekranda. Gün içinde ayaktayken salonunuzu telefonunuzdan yönetin.
**Anahtar kelimeler (App Store):** `salon,kuaför,berber,randevu,takvim,ajanda,güzellik,spa,personel,kasa,stok,prim`

**Açıklama:**

> Salonunuzun günü telefonunuzda.
>
> OMVILA İşletme, kuaför, berber, güzellik salonu, spa ve diyetisyenler için randevu ve salon yönetimi uygulamasıdır. Salon panelindeki hesabınızla girersiniz; yeni işletmeyi uygulamadan kaydedip kuruluma başlayabilirsiniz.
>
> Bugün
> Sıradaki müşteri, onay bekleyen talepler ve kapıdaki sıra tek ekranda. Geleni "Geldi" ile işaretleyin, müşteriyi bir dokunuşla arayın.
>
> Takvim
> Gün ve personel bazında randevular. Yeni randevu ekleyin, saatini değiştirin, iptal edin.
>
> Onay ve kapora
> Online gelen talepleri onaylayın. Kapora isteyen randevularda havale gelince "Kapora geldi" ile işaretleyin, gelmediyse müşteriye hatırlatın.
>
> Kapıda sıra
> Randevusuz gelenleri sıraya alın; sırası yaklaşınca müşteriye mesaj gider.
>
> Müşteriler
> Müşteri kartında geçmiş randevular, paketler, ödemeler, değerlendirmeler ve sadakat kartı. Tekrar zamanı gelen müşterileri görün.
>
> Kasa
> Randevuyu tamamlayıp ödemeyi kaydedin: nakit, salonun POS'uyla kart, havale veya paketten. Paket, hediye çeki ve ürün satışı, stok, gün kapatma. Uygulama ödeme almaz; ödemenin kaydını tutar.
>
> Ekip ve kurulum
> Hizmetler, personel, çalışma saatleri, izinler, prim ve roller. Personel yalnız kendi randevularını ve primini görür; müşteri telefonu personelde gizlenir.
>
> Bildirimler
> Yeni talep, iptal ve kapora bildirimi telefonunuza gelir.
>
> Müşteri verisi işletmenize aittir. Bir işletme başka işletmenin verisini görmez.

### 3.3 Sürüm notu (ilk sürüm, iki uygulama)

> OMVILA'nın ilk sürümü.

Sonraki sürümlerde not, kullanıcıya görünen değişikliği bir iki cümleyle söyler ("Bekleme listesi teklifleri artık bildirimle gelir."); teknik ayrıntı yazılmaz.

### 3.4 Kategori ve derecelendirme

| | OMVILA | OMVILA İşletme |
|---|---|---|
| App Store birincil / ikincil kategori | Yaşam Tarzı / — | İş / Verimlilik |
| Play kategori | Güzellik | İş |
| Yaş derecelendirmesi (cevaplar) | Şiddet, cinsellik, kumar, uyuşturucu yok; sınırsız web erişimi yok; kullanıcıların birbiriyle mesajlaşması yok. Değerlendirme yorumu salonun rezervasyon sayfasında görünebildiği için IARC'de "kullanıcı içerik paylaşabilir" evet | Aynı; işletmenin yorum yanıtı da paylaşılan içeriktir |
| Play hedef kitle | 18 yaş ve üstü | 18 yaş ve üstü |

## 4. Gizlilik formları

Kaynak: [kisisel-veri-envanteri.md](../hukuk/kisisel-veri-envanteri.md) (O4, O8, O12, S1–S9, § 5). Ortak gerçekler: reklam yok, izleme (tracking) yok, analitik yok (Firebase Analytics kapalı), istemci hata bildirimi yok ([ADR-0012](adr/0012-izleme-ve-hata-takibi.md) madde 7), konum toplanmaz (salon adresi cihaz konumu değildir), sağlık verisi yok, kart bilgisi yok. Bütün trafik HTTPS. Push jetonu Firebase'e (Google, ABD) gider; Firebase burada hizmet sağlayıcıdır, veri "paylaşılmış" sayılmaz.

### 4.1 App Store: Uygulama Gizliliği

"Bu uygulamadan veri topluyor musunuz?" → Evet. Her türde: **kullanıcıya bağlı: evet, izleme: hayır, amaç: Uygulama İşlevselliği** (İşletme uygulamasında IBAN'da ayrıca bkz. not).

| Veri türü | OMVILA | OMVILA İşletme | Not |
|---|---|---|---|
| İletişim › Ad | ✓ | ✓ | Profil adı; işletmede müşteri adları da girilir |
| İletişim › E-posta adresi | ✓ | ✓ | Müşteride isteğe bağlı |
| İletişim › Telefon numarası | ✓ | ✓ | Giriş |
| İletişim › Fiziksel adres | — | ✓ | İşletme adresi |
| Finansal › Ödeme bilgileri (Payment Info) | — | ✓ | Kapora IBAN'ı (şifreli saklanır); Apple banka hesap numarasını bu türde sayar, formda "Diğer finansal bilgiler" değil bu seçildi |
| Satın almalar › Satın alma geçmişi | ✓ | ✓ | Salonda kaydedilen ödemeler, paketler; işletmede kontör ve abonelik faturası |
| Kullanıcı içeriği › Fotoğraflar | — | ✓ | Profil fotoğrafı, logo, galeri |
| Kullanıcı içeriği › Diğer | ✓ | ✓ | Randevu notu, değerlendirme yorumu, işletmenin yanıtı ve notları |
| Tanımlayıcılar › Kullanıcı kimliği | ✓ | ✓ | Hesap kimliği |
| Tanımlayıcılar › Cihaz kimliği | ✓ | ✓ | Push jetonu (FCM) |
| Diğer veri | ✓ | ✓ | Doğum yılı (isteğe bağlı; tam doğum tarihi tutulmaz) |
| Konum, sağlık, hassas bilgi, kişiler, tarama/arama geçmişi, tanılama, kullanım verisi | — | — | |

Kamera (QR okuma), takvim (takvime ekle) ve kişiler (takvime ekle ekranında konum önerisi) izinleri veri toplamaz; görüntü, takvim ve kişi içeriği sunucuya gitmez.

### 4.2 Google Play: Veri güvenliği

| Soru | Cevap |
|---|---|
| Uygulama gerekli kullanıcı veri türlerinden herhangi birini topluyor veya paylaşıyor mu? | Evet |
| Toplanan tüm veriler aktarım sırasında şifreleniyor mu? | Evet |
| Kullanıcıların verilerinin silinmesini isteyebileceği bir yol sağlıyor musunuz? | Evet. Müşteri: uygulamada Profil › İzinlerim (KVKK) › Hesabımı ve verilerimi sil. İşletme: Menü › Hesap › Hesabı sil (§ 8 R1) |
| Hesap silme URL'si | `https://omvila.com.tr/yasal/hesap-silme/` (iki uygulama için aynı; uygulamadaki adımlar, `info@omvila.com.tr` ile başvuru, silinen ve saklanan veriler, § 8 R3) |
| Paylaşılan veri | Yok (FCM, SMS ve e-posta sağlayıcıları hizmet sağlayıcıdır) |

Toplanan türler (hepsi "toplanıyor", "isteğe bağlı değil" yalnız telefon ve kimlik; amaç "Uygulama işlevselliği" ve "Hesap yönetimi"; geçici işleme değil):

| Play veri türü | OMVILA | OMVILA İşletme |
|---|---|---|
| Kişisel bilgiler › Ad | ✓ | ✓ |
| Kişisel bilgiler › E-posta adresi | ✓ (isteğe bağlı) | ✓ |
| Kişisel bilgiler › Telefon numarası | ✓ | ✓ |
| Kişisel bilgiler › Adres | — | ✓ |
| Kişisel bilgiler › Kullanıcı kimlikleri | ✓ | ✓ |
| Kişisel bilgiler › Diğer bilgiler | ✓ (doğum yılı, isteğe bağlı) | ✓ |
| Finansal bilgiler › Satın alma geçmişi | ✓ | ✓ |
| Finansal bilgiler › Diğer finansal bilgiler | — | ✓ (IBAN) |
| Fotoğraflar ve videolar › Fotoğraflar | — | ✓ (isteğe bağlı) |
| Uygulama etkinliği › Diğer kullanıcı tarafından oluşturulan içerik | ✓ | ✓ |
| Cihaz veya diğer kimlikler | ✓ (push jetonu) | ✓ |
| Konum, sağlık, mesajlar, kişiler, takvim, uygulama bilgisi ve performansı, web tarama | — | — |

## 5. İnceleme notları

### 5.1 Giriş yöntemi: inceleme girişi (#543)

İki uygulamada giriş yalnız telefon ve doğrulama koduyla (ürün kuralı 7); şifreli demo hesap yoktur. Apple ve Google incelemecileri Türkiye'deki bir numaraya gelen kodu alamaz. Bu yüzden inceleme girişi var (ürün sahibi onayı 16 Aralık 2026):

- Canlı ortam dosyasında yalnız inceleme için ayrılmış iki telefon `AUTH_OTP_REVIEW_PHONES` (virgülle; biri işletme sahibi, biri müşteri) ve sabit kod `AUTH_OTP_REVIEW_CODE` (6 hane, kasada) yazılır.
- Bu numaralara kod istenince mesaj gitmez, doğrulama sabit kodla yapılır.
- Kod sınırlar için gönderilmiş sayılır: bekleme, saatte 5 kod, 5 yanlış denemede telefon kilidi ve platform OTP bütçesi diğer numaralardaki gibi işler. Bu yüzden sabit kod tahminle bulunamaz.
- Platform girişinde (admin) inceleme kodu geçmez.
- Değişkenler boşken mekanizma kapalıdır. Yarım ayar veya zayıf kod (`111111`, `123456`) açılışı durdurur.
- Numaralar gerçek bir kişiye ait olmamalıdır (ör. hiç tahsis edilmemiş bir blok).
- İnceleme numarası canlıda ayrı bir demo işletmeye ("Kuaför Defne", sahibi uydurma "Defne Kaya") bağlıdır; ürün sahibi işletme numarasıyla OMVILA İşletme'den kaydolup işletmeyi kurar. İçinde uydurma müşteriler, hizmetler ve randevular vardır, gerçek kişi yoktur. Müşteri incelemecisi bu işletmenin `omvila.com.tr/{slug}` bağlantısıyla salonu ekler ve randevu alır.
- Canlıdaki durum (19 Aralık 2026): değişkenler dolu (17 Aralık'tan beri). İşletme numarası "Kuaför Defne"nin (`kuafor-defne`) sahibi; işletme `Active`, aboneliği deneme sürümünde; 18 hizmet, 6 uydurma müşteri, 21.12–2.1 arasında 10 randevu, hatırlatmalar kapalı. Müşteri numarasıyla henüz giriş yapılmadı.
- Kod sızarsa erişilen tek veri bu demo işletmedir; değişkenler boşaltılıp API yeniden başlatılınca kapanır. İnceleme bitince kapatılır, her sürüm gönderiminde yeniden açılır.

### 5.2 Notlar (App Store "Notlar", Play "Uygulama erişimi" talimatı)

İncelemeciler için İngilizce; `< >` içindeki değerler inceleme girişi açılınca (§ 5.1) doldurulur ve depoya yazılmaz.

**OMVILA (müşteri):**

```text
OMVILA lets customers of appointment-based salons (hairdressers, barbers, beauty salons) book and manage
their appointments. There is no salon discovery by design: a salon is added from the link or QR code the
salon shares.

Sign-in: phone number + one-time code (no passwords).
  Phone: <review customer phone>   Code: <review code>
After signing in, tap "Bağlantıyı yapıştır" and paste: https://omvila.com.tr/<demo salon slug>
You can then book an appointment, reschedule or cancel it, and join a waitlist. All data in the demo salon
is fictitious.

Payments: the app does not take any payment. Some salons ask for a deposit, which the customer pays by
bank transfer directly to the salon (a real-world service, guideline 3.1.3(e)); the app only shows the
salon's bank details and lets the customer tell the salon the transfer was made.

Account deletion: Profil > İzinlerim (KVKK) > "Hesabımı ve verilerimi sil" (confirmed with a one-time code;
the review code works here too).
Camera is used only to scan the salon's QR code. Calendar access is used only to add an appointment to the
user's calendar.
Contacts: the app does not read contacts. "Add to calendar" opens Apple's standard event editor
(EKEventEditViewController), whose location field can suggest addresses from contacts; the usage
description is there for that system screen. No contact data is sent to OMVILA.
```

**OMVILA İşletme:**

```text
OMVILA İşletme is the staff app for appointment-based salons: daily agenda, calendar, approving online
booking requests, marking bank-transfer deposits as received, walk-in queue, customers, and recording
payments taken at the salon.

Sign-in: phone number + one-time code (no passwords).
  Phone: <review owner phone>   Code: <review code>
This signs in as the owner of a demo salon with fictitious customers and appointments.

Payments: the app does not process any payment. "Tamamla ve ödeme al" only records a payment the salon
took in person (cash, the salon's own card terminal, bank transfer).
In-app purchases: none. The app sells nothing: SMS credits and the OMVILA subscription are managed only in
the salon's web panel. The app shows the credit balance, plan, subscription status and invoices as
information only, and has no button or link that leads to an external payment method.
Account deletion: Menü > Hesap > Hesabı sil (confirmed with a one-time code). For staff accounts the account is
deleted at once: access to the salon ends, sign-in data is erased and all sessions close. The demo account
is a business owner: for owners the same screen sends a request to close the business, which our team
processes, because the subscription and the salon's customer and transaction records are involved.
Photo library access is used only to pick a profile photo, the business logo and gallery photos.
```

Play "Uygulama erişimi": "Tüm işlevler veya bazı işlevler kısıtlı" → talimat adı "İnceleme girişi", kullanıcı adı alanına telefon, şifre alanına kod, diğer bilgiler alanına yukarıdaki metnin giriş paragrafı.

## 6. Ekran görüntüleri

Tasarım: [MagazaMusteri](../../design/ekranlar/bildirim-dagitim/MagazaMusteri.png) ve [MagazaIsletme](../../design/ekranlar/bildirim-dagitim/MagazaIsletme.png) (müşteri 8, işletme 10 çerçeve; 1290 × 2796 dışa aktarılır, başlık iki satırı geçmez, sahte rakam ve yorum yok). Çerçevelerin içindeki telefon ekranı gerçek uygulama ekranıdır.

| Mağaza | Boyut | Adet | Not |
|---|---|---|---|
| App Store, iPhone 6,9 inç | 1290 × 2796 (dikey) | 3–10 | Üretim boyutu; App Store Connect'in zorunlu alanı 23 Aralık 2026'da 6,1/6,3 inçti (1179 × 2556), dosyalar ona küçültülür (§ 2.2). iPad yok (yalnız iPhone) |
| Play, telefon | 1080 × 1920 veya 1290 × 2796 (9:16 ile 9:19,5 arası) | 2–8 | Aynı görseller; işletmede ilk sekizi (9 ve 10 yalnız App Store) |
| Play, öne çıkan görsel | 1024 × 500, PNG, alfa yok | 1 | Tuvalde `PlayOneCikanMusteri` ve `PlayOneCikanIsletme`; dosyalar depoda, olduğu gibi yüklenir (aşağıda) |
| Play, uygulama ikonu | 512 × 512 PNG | 1 | `pnpm --filter @omvila/design-tokens app-icons` çıktısından |

| Uygulama | Çerçeve | Başlık | İçteki ekran (tasarım adı) |
|---|---|---|---|
| OMVILA | 1 | Randevularınız bir arada | `Main` (iki salondan yaklaşan randevular) |
| OMVILA | 2 | Saniyeler içinde randevu | `YRSaat` (boş saatler) |
| OMVILA | 3 | Boşalan saati kaçırmayın | `BeklemeTeklif` |
| OMVILA | 4 | Planınız değişirse saati değiştirin | `RandevuErtele` |
| OMVILA | 5 | Paket ve sadakat kartınız | `Paketler` |
| OMVILA | 6 | Kapora bilgisi elinizin altında | `YRHavale` |
| OMVILA | 7 | Her gelişmeden haberiniz olsun | `Bildirimler` |
| OMVILA | 8 | Deneyiminizi paylaşın | `Degerlendir` |
| OMVILA İşletme | 1 | Gününüz tek ekranda | `Main` (Bugün; sahip özeti olmadan) |
| OMVILA İşletme | 2 | Takvim cebinizde | `Takvim` |
| OMVILA İşletme | 3 | Kapıdaki sıra düzenli | `Sira` |
| OMVILA İşletme | 4 | Online talepler elinizin altında | `Bildirimler` |
| OMVILA İşletme | 5 | Kaporayı takip edin | `KaporaOnay` (müşteri "Havaleyi yaptım" demiş) |
| OMVILA İşletme | 6 | Müşterinizi tanıyın | `MusteriKarti` |
| OMVILA İşletme | 7 | Günün kasası ortada | `Kasa` |
| OMVILA İşletme | 8 | Haftanız rakamlarla | `Raporlar` |
| OMVILA İşletme | 9 | Ürün satışı ve stok (yalnız App Store) | `Urunler` |
| OMVILA İşletme | 10 | Boşalan saati doldurun (yalnız App Store) | `Bekleme` |

İşletme çerçeve 2'nin alt metni "Personelin gününü görün, boş saate randevu ekleyin." (17 Aralık 2026, R7). Eski metin "Randevuyu sürükleyin, boşluğu doldurun." uygulamada karşılıksızdı: OMVILA İşletme takviminde sürükle-bırak yok; personel sütunları, gün şeridi ve boş saatten seçilen "Yeni randevu" var.

**Play öne çıkan görsel** (feature graphic, 1024 × 500, PNG, alfa kanalı yok):

| Uygulama | Dosya | Başlık | Alt metin |
|---|---|---|---|
| OMVILA | [`PlayOneCikanMusteri.png`](../../design/ekranlar/bildirim-dagitim/PlayOneCikanMusteri.png) | Randevularınız bir arada | Salonunuzun bağlantısıyla randevu alın, boşalan saati kaçırmayın. |
| OMVILA İşletme | [`PlayOneCikanIsletme.png`](../../design/ekranlar/bildirim-dagitim/PlayOneCikanIsletme.png) | Salonunuzun günü cebinizde | Takvim, onay bekleyen talepler ve kapıdaki sıra tek uygulamada. |

Mağaza çerçeveleriyle aynı dil: petrol (müşteri) ve mercan (İşletme) zemin, köşelerde kum ve mercan/petrol yuvarlak bloklar, ortada uygulama ikonu, uygulama adı, başlık ve alt metin. Play kuralları: yazı ve ikon ortadaki 640 px'lik sütunda, kenarlara dayanan metin yok; cihaz çerçevesi, ödül, fiyat, "en iyi" iddiası, çağrı ("indirin") yok. Salon keşfi, ödeme veya WhatsApp vaadi yok.

**Tuvalden PNG:** Çerçeveler tuvalin `project/*.dc.html` dosyalarıdır. Dosyalar (ve mağaza çerçevelerindeki ekran görüntüleri, `/_blob/<id>`) Artifact aracıyla indirilir, `<x-dc>`/`<helmet>` sarmalı ve `support.js` çıkarılır, blob adresleri yerel dosyaya çevrilir, `ds/omvilamobil/fonts/` altına `packages/design-tokens/fonts/` konur ve Chrome başsız çalıştırılır: `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" --headless=new --hide-scrollbars --force-device-scale-factor=1 --window-size=1024,500 --screenshot=PlayOneCikanMusteri.png file://…/PlayOneCikanMusteri.html` (mağaza çerçevelerinde 1490,1120). Çıktıda alfa olmadığını `sips -g hasAlpha` ile doğrulayın.

**Üretim yolu:**

1. Test sunucusunda demo verisi (`--role=seed`, Kuaför Defne) güncel olsun; ekranlardaki bütün adlar uydurma olmalı (yasaklı ad listesi: `scripts/check_forbidden_names.py`).
2. iOS Simülatör'de iPhone 17 Pro Max (6,9 inç, 1320 × 2868) açılır; uygulama test ortamıyla çalıştırılır: `fvm flutter run --release --dart-define=API_URL=https://api.test.omvila.com.tr --dart-define=BOOKING_URL=https://www.test.omvila.com.tr` (müşteri) veya `--dart-define=API_URL=https://api.test.omvila.com.tr --dart-define=PANEL_URL=https://salon.test.omvila.com.tr` (işletme).
3. Saat çubuğu sabitlenir: `xcrun simctl status_bar booted override --time 09:41 --batteryState charged --batteryLevel 100 --cellularBars 4`.
4. Açık temada ilgili ekran açılır, `xcrun simctl io booted screenshot <ad>.png` ile alınır.
5. Görüntü tasarım tuvalindeki çerçeveye (MagazaMusteri / MagazaIsletme) yerleştirilir ve 1290 × 2796 dışa aktarılır. Dışa aktarılan ekran görüntüleri depoya girmez (mağaza varlığı); tuvalde kalır. Play öne çıkan görselleri istisnadır: gerçek ekran içermez, depodaki dosya olduğu gibi yüklenir.

### 6.1 Üretilen görseller (19 Aralık 2026)

Altı görsel test sunucusunda (demo verisi 19 Aralık'ta `--reset` ile yenilendi) iPhone 18 Pro Max simülatöründe (1320 × 2868, saat 09:41) açık temada alındı ve 1290 × 2796, alfasız PNG olarak çerçevelendi. Çerçeve tuval yerine aynı ölçülerle yerel bir HTML sayfasında (`mobil.css` tokenları, Plus Jakarta Sans, başsız Chrome) kuruldu; başlık ve alt metinler § 6 tablosu ve MagazaMusteri/MagazaIsletme ile birebir. Dosyalar depoya girmez; ürün sahibine teslim edildi (`musteri-1..3.png`, `isletme-1..3.png`, ham ekranlar `ham/`).

| Dosya | İçteki ekran | Not |
|---|---|---|
| `musteri-1.png` | Randevularım: Kuaför Defne ve Nar Güzellik'ten yaklaşan randevular (Buse Kaya) | Nar Güzellik randevusu rezervasyon sayfasından aynı demo numarasıyla alındı |
| `musteri-2.png` | Ne zaman? (Kuaför Defne, Defne Kaya, Per 24, 15:30 seçili) | |
| `musteri-3.png` | Bekleme teklifi ("Buse, beklediğiniz saat boşaldı", 14:38 kala) | Teklif, Sal 22'deki demo randevusu iptal edilip sıradaki iki demo teklifi reddedilerek üretildi |
| `isletme-1.png` | Bugün (sahip, Kadıköy) | Sapma: § 6 "sahip özeti olmadan" diyor; sahip ve şube yöneticisinde özet her zaman görünür, sahip görünümü alındı (rakamlar demo verisinin gerçek hesabı) |
| `isletme-2.png` | Takvim (Sal 22 Aralık, Kadıköy; Can, Defne, Mert sütunları) | |
| `isletme-3.png` | Sıra (2 bekleyen, ~35 dk) | Alt metin "sırası gelince SMS gitsin": `walkin.almost_turn` yalnız SMS'tir; canlıda SMS kapatılırsa metin değişmeli |

### 6.2 Genişletilen set (23 Aralık 2026)

Üçer görsel uygulamanın özelliklerini anlatmaya yetmediği için set müşteride 8'e, işletmede 10'a çıkarıldı; § 6.1'deki altı görselin yerine geçer. Dosyalar `musteri-01..08.png` ve `isletme-01..10.png` (1290 × 2796, alfasız), depoya girmez, ürün sahibine teslim edildi.

- **Ekranların kaynağı:** simülatör ve test sunucusu yerine uygulamanın gerçek ekran kodu, golden testlerinin uydurma verisiyle (Kuaför Defne) açık temada 390 × 845 pt, 3× çizildi. Depodaki testler değişmedi; çekim geçici bir kopyada yapıldı.
- **Çekim için kopyada değişen örnek veri:** takvime yedi randevu, bekleme listesine iki kişi, raporlara tam hafta eklendi; kasa toplamları listedeki altı ödemeye eşitlendi; rezervasyon adresi `omvila.com.tr` yapıldı.
- **Farklar:** telefonun saat ve pil çubuğu yoktur (tuvaldeki gibi boş bırakıldı); bazı alt ekranlarda geri oku görünmez, çünkü ekran tek başına açıldı.
- **Metin koşulu:** işletme 3'ün alt metni SMS vaat eder; canlıda SMS kapatılırsa değişmelidir (§ 6.1).

Önizleme videosu (App Store, isteğe bağlı) ilk sürümde yok.

## 7. Derleme ve yükleme

### 7.1 `--dart-define` değerleri

Değerler iki iş akışında tek betikten gelir (#535): [`scripts/mobil-dart-define.sh`](../../scripts/mobil-dart-define.sh) `<uygulama> <ortam>`. Betik yalnız uygulamanın okuduğu değerleri verir.

| Anahtar | Okuyan | test | canli |
|---|---|---|---|
| `API_URL` | ikisi | `https://api.test.omvila.com.tr` | `https://api.omvila.com.tr` |
| `BOOKING_URL` | müşteri | `https://www.test.omvila.com.tr` | `https://omvila.com.tr` |
| `PANEL_URL` | işletme | `https://salon.test.omvila.com.tr` | `https://salon.omvila.com.tr` |
| `PRIVACY_NOTICE_URL` | ikisi (müşteri Giriş ve Profil, işletme Ayarlar › Yasal; R4) | `https://omvila.com.tr/yasal/kvkk/` | aynı |
| `TERMS_OF_USE_URL` | işletme (Kayıt: kullanım koşulları) | `https://omvila.com.tr/yasal/kullanim-kosullari/` | aynı |
| `SUPPORT_EMAIL` | müşteri (Yardım ve iletişim) | depo değişkeni `OMVILA_SUPPORT_EMAIL`; boşsa uyarı | aynı; boşsa derleme durur |
| `APP_VERSION` | ikisi (cihaz kaydı) | `pubspec.yaml` sürümü | aynı |

Bulgular (#535 ile düzeltildi): `SUPPORT_EMAIL` hiçbir derlemede verilmiyordu, bu yüzden TestFlight'taki müşteri uygulamasının Yardım sayfasında "E-posta gönder" yoktu. `APP_VERSION` verilmiyordu, cihaz kaydına her zaman `0.1.0` gidiyordu. Android derlemesi yalnız test ortamına bağlanabiliyordu. İşletme uygulaması `BOOKING_URL` okumaz; verilmesi zararsızdı, artık verilmez. `PRIVACY_NOTICE_URL` R4 ile işletme uygulamasına da verilir. İşletme uygulamasının Kayıt ekranındaki iki adres önceden kodda sabitti; artık `TERMS_OF_USE_URL` ve `PRIVACY_NOTICE_URL`'den gelir (yoksa metin bağlantısız).

Sürüm: iki uygulama `1.0.0` (mağazaya ilk gönderim; yapı numarasını CI verir). Sonraki sürümlerde küçük düzeltme yaması, yeni özellik ara sürümü artırır.

Depo değişkeni `OMVILA_SUPPORT_EMAIL` = `info@omvila.com.tr` (GitHub › Settings › Secrets and variables › Actions › **Variables**; 17 Aralık 2026'da eklendi). Gizli değer değildir, uygulamada görünür; adres mağazadaki destek e-postasıyla aynıdır.

### 7.2 İş akışları

| | iOS: `mobil-yayin-ios` | Android: `mobil-yayin` |
|---|---|---|
| Elle başlatma | Uygulama (`ikisi`/`musteri`/`isletme`), ortam (`test`/`canli`) | Aynı + Play (`yok`/`internal`) ve Play durumu (`completed`/`draft`) |
| Yapı numarası | 100 + çalıştırma numarası | Çalıştırma numarası |
| Çıktı | TestFlight | İmzalı app bundle (Artifacts, 7 gün); Play `internal` seçilirse dahili test kanalı |
| PR'da | Derlenir ve imzalanır, yüklenmez, test ortamı | Aynı |
| Gizli değerler | `APP_STORE_CONNECT_*`, `GOOGLE_SERVICE_INFO_PLIST_*`, `APPLE_DEVELOPMENT_CERT_*` | `ANDROID_UPLOAD_KEYSTORE_*`, `GOOGLE_SERVICES_JSON_*`, `PLAY_SERVICE_ACCOUNT_JSON` (Play yüklemesi için; § 2.1 adım 8) |

Play yüklemesi `r0adkll/upload-google-play` eylemiyle yapılır. Üretim kanalına CI'dan yükleme yoktur; üretime Play Console'da dahili test sürümü yükseltilerek geçilir. Uygulama henüz hiç yayınlanmamışken (taslak uygulama) Play yalnız `draft` sürüm kabul eder; bu durumda Play durumu `draft` seçilir ve sürüm Console'dan yayınlanır.

### 7.3 Mağazadan sonra test ortamını denemek

Mağazadaki yapı yalnız canlıya bağlanır; ortam derlemede seçilir, uygulamada ortam değiştirici yoktur (ürün sahibi kararı, 20 Aralık 2026). Test ortamı ayrı bir yapıyla denenir. Bu yapı mağaza uygulamasıyla aynı kimliği taşır, telefonda onun yerine geçer; ikisi yan yana kurulamaz.

| | iOS | Android |
|---|---|---|
| Yapı | `mobil-yayin-ios`, ortam `test` | `mobil-yayin`, ortam `test`, Play `internal` |
| Kim kurar | App Store Connect kullanıcıları (dahili test), TestFlight'tan | Dahili test listesindeki Google hesapları, Play'den |
| Canlıya dönüş | Uygulamayı App Store'dan yeniden kurmak | Hesabı dahili test listesinden çıkarıp Play'den yeniden kurmak |

Kurallar:

1. **Test yapısı incelemeye gönderilmez, üretime yükseltilmez.** iOS'ta gönderim sayfasında yalnız ortamı `canli` olan yapı seçilir. Yapının ortamı TestFlight'ta görünmez; iş günlüğündeki "Yapı numarası: …, ortam: …" satırına bakılır. Test yapısı canlıdan sonra yüklendiyse "en son yapı" odur.
2. **Android'de üretime geçmeden önce dahili kanala canlı yapı yüklenir.** Üretime dahili test sürümü yükseltilerek çıkılır (§ 7.2). Dahili kanalda test yapısı varken yükseltme yapılırsa mağazaya test sunucusuna bağlı uygulama çıkar. Sıra: `mobil-yayin` ortam `canli`, Play `internal` → dahili testte kurup canlıya bağlandığını deneyin → yükseltin.
3. **İş akışlarında ortamın varsayılanı `test`'tir.** Canlı yapı için ortam her seferinde elle `canli` seçilir.
4. **Dahili test listesi canlıda kalacak telefonları içermez.** Android'de listedeki hesaplar sürüm kodu yüksek olan test yapısını otomatik güncellemeyle alır; iOS'ta TestFlight'tan kurmayan telefon etkilenmez.

Canlı ve test uygulamasını aynı telefonda yan yana tutmak gerekirse ayrı kimlikli bir test uygulaması (Flutter flavor, `com.omvila.app.test` gibi; yeni App ID, Firebase uygulaması ve Play kaydı) kurulur; bugün gerekmiyor.

## 8. Riskler ve karar bekleyenler

| # | Konu | Neden önemli | Öneri |
|---|---|---|---|
| R1 | ~~OMVILA İşletme'de hesap silme~~ **Kapandı (19 Aralık 2026)** | Apple 5.1.1(v): hesap açılabilen uygulama, hesabı uygulamadan silme yolu sunmalı. Play de ister | Yön ürün sahibince onaylandı (17 Aralık 2026): Menü › Hesap › "Hesabı sil", doğrulama koduyla; personelde silme, sahipte işletmeyi kapatma talebi. Uygulanıyor (T-179): personel `manageDeleteAccount`; sahip `manageRequestBrandClosure`. Sahip talebinin platform tarafı (onay kuyruğunda "Kapatma talebi", onaylanınca abonelik iptali) de ürün sahibince onaylandı (17 Aralık 2026). Tasarım `design/ekranlar/isletme-uygulamasi/HesapSil*`, `IsletmeKapat*`. Platform panelinde onay kuyruğunun "Kapatma talebi" sekmesi yapıldı (18 Aralık 2026; `design/ekranlar/platform-paneli/POnayKapatma*`): yalnız Yönetici rolü görür, "Kapatmayı onayla" onay penceresiyle, "Reddet" zorunlu nedenle. Uçtan uca doğrulama (19 Aralık): API `ManageAccountDeletionTests`, `BrandClosureTests`; uygulama `account_deletion_test.dart` (personel silme, hatalı kod, sahip talebi, bekleyen talep, süre okunamazsa) ve beş ekranın golden'ı geçiyor; tasarım karşılaştırması [dilim-10-tasarim-karsilastirma.md](../dilimler/dilim-10-tasarim-karsilastirma.md) § D2. Canlıda platform sekmesi için dağıtım gerekir (§ 1) |
| R2 | **İşletme uygulamasında kontör alma ve abonelik havalesi** (Kontör al, Havale bildir). **Karar verildi (17 Aralık 2026), uygulandı** | Apple 3.1.1: uygulamada kullanılan dijital hizmetin satın alınması uygulama içi satın almayla olmalı; dışarıdaki ödeme yoluna yönlendiren buton reddedilebilir. Play ödeme politikası benzer | Ürün sahibi öneriyi onayladı ([KARAR-GUNLUGU](../urun/KARAR-GUNLUGU.md)). İşletme'de "Kontör al", "Havaleyi bildir", OMVILA havale bilgisi ve ödemeye çağıran metin kaldırıldı; kontör bakiyesi, plan, abonelik durumu ve faturalar yalnız bilgi olarak kalır, yerine bağlantısız "Kontör ve abonelik salon panelinden yönetilir." yazar. Mağaza ve APK derlemesi ayrı değil, davranış her derlemede aynı. İşletme'ye de giden `owner.payment_notice_not_found` push metni "Ayrıntı e-postanızda." olarak nötrleştirildi; işletme push'larında ödeme çağrısı olmadığını `PushTemplatesTests` denetler. Menü › Salon paneli alt sayfası (Paneli aç) ödeme için değil, webde kalan işler (S-31) içindir |
| R3 | **Play hesap silme web bağlantısı** | Play, hesap açılabilen uygulamalar için uygulama dışından da erişilebilen bir silme sayfası ister | Yapıldı (17 Aralık 2026): tanıtım sitesinde `omvila.com.tr/yasal/hesap-silme/` (HesapSilme.png): iki uygulamada silme adımları, `info@omvila.com.tr` ile başvuru (telefon numarasıyla doğrulama), silinen ve saklanan veriler. Sayfa robots.txt'de kapalı ama erişilebilir. Açılış `omvila.com.tr`'yi Yakında'dan siteye çevirmeden Play formuna girilmez; hukuk teyidi H-08. İşletme akışı R1'le değişirse metin de değişir |
| R4 | **İşletme uygulamasında gizlilik politikası bağlantısı yok** | Apple 5.1.1(i): gizlilik politikası uygulama içinden de erişilebilir olmalı | Çözüldü: Menü › Ayarlar › Yasal'da "Aydınlatma metni" satırı `PRIVACY_NOTICE_URL` adresini dış tarayıcıda açar (değer yoksa gizli); betik işletme derlemelerine de verir. Tasarım: Ayarlar, AyarlarKoyu |
| R5 | **İnceleme girişi** | § 5.1 | #543 (onaylandı, 16 Aralık 2026) |
| R6 | Müşteri uygulamasının `Info.plist`'inde `NSContactsUsageDescription` | Uygulama kişileri okumuyor; incelemeci izin metnini sorgulayabilir | Çözüldü (18 Aralık 2026): anahtar `add_2_calendar`'ın açtığı Apple etkinlik ekranının (`EKEventEditViewController`) konum önerileri için gerekli; eklenti belgesine göre yoksa uygulama o ekranda çökebilir, kaldırılmadı. Metin "Randevuyu takviminize eklerken açılan ekranda konum önerileri için kullanılır. Kişileriniz OMVILA'ya gönderilmez." oldu; § 5.2 notuna açıklama eklendi |
| R7 | ~~İşletme mağaza görseli 2'nin alt metni~~ | § 6 | Kapandı (17 Aralık 2026): "Personelin gününü görün, boş saate randevu ekleyin."; tuval ve `MagazaIsletme.png` güncellendi |
| R8 | Android 13 tek renkli tema ikonu yok | İnceleme engeli değil | Sonraki sürüm |
