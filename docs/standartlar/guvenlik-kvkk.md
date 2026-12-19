# Güvenlik ve KVKK

## Kişisel veri envanteri

Aşağıdaki tablo koruma özetidir. Tablo ve alan düzeyinde tam envanter (amaç, hukuki sebep, ilgili kişi grubu, alıcılar, saklama, VERBİS değerlendirmesi): [hukuk/kisisel-veri-envanteri.md](../hukuk/kisisel-veri-envanteri.md) (A4).


| Veri | Nerede | Sınıf | Koruma |
|---|---|---|---|
| Telefon (müşteri, kullanıcı) | `customers.customers`, `identity.users` | Kişisel | Maskeli gösterim (Personel), günlükte yok |
| Ad soyad | aynı (işletme sahibinde kayıt ekranındaki "Adınız soyadınız", T-130; ayrıca `tenancy.staff`) | Kişisel | Günlükte ve hata izinde yok; doğrulama hatası yalnız kod döner (değer dönmez); işletme kullanıcıları aydınlatma metninin kapsamında |
| E-posta | aynı | Kişisel | Günlükte yok |
| Doğum yılı | `customers.customers`, `brand_customers` | Kişisel | İsteğe bağlı |
| Salon notları | `brand_customers.notes` | Kişisel (serbest metin) | Sağlık verisi yazılmaz uyarısı; yalnız marka görür; günlükte yok |
| IBAN (salon) | `tenancy.brand_bank_accounts` | Finansal | Uygulama düzeyinde şifreli, listelerde son 4 hane |
| OAuth jetonları (Google) | `integrations.calendar_links` | Gizli | Şifreli |
| OTP kodu | `identity.otp_challenges` | Gizli | HMAC hash, düz metin yok |
| OTP kodu (gönderim kuyruğu) | `notifications.notification_outbox` | Gizli | Gönderim sonuçlanınca (gönderildi, atlandı, başarısız) değerdeki kod silinir, metinde maskelenir |
| Yenileme jetonu | `identity.refresh_tokens` | Gizli | SHA-256 hash |
| IP adresi | `consent_records`, `audit_log` | Kişisel | Saklama süresi |
| Dekont dosyası | dosya deposu | Finansal | Özel bucket, imzalı kısa ömürlü URL |

**Tutulmayan veri:** sağlık verisi (alerji, hassasiyet, rahatsızlık), tam doğum tarihi, cinsiyet, kart bilgisi, kimlik numarası, müşteri fotoğrafı.

## Roller (KVKK)
- Salon (Brand): müşteri verisinin **veri sorumlusu**. OMVILA: **veri işleyen** (varsayım H-02, hukuk onayı bekliyor).
- Aydınlatma metni: varsayılan OMVILA standart metni salon adına gösterilir, salon kendi metnini yükleyebilir. Okundu bilgisi `ConsentRecord(PrivacyNoticeAcknowledged, DocumentVersion)` olarak tutulur.

## Haklar ve işleyiş
| Hak | Nasıl |
|---|---|
| Bilgi alma / erişim | Müşteri uygulaması "İzinlerim"; salon panelinden CSV dışa aktarma |
| Düzeltme | Müşteri profilini düzenler; salon kendi `DisplayName`'ini düzenler |
| Silme (müşteri) | Uygulamada "Hesabımı ve verilerimi sil" (doğrulama koduyla). Tüm markalarda anonimleştirme, yaklaşan randevular iptal |
| Silme (salon kullanıcısı) | OMVILA İşletme Menü › Hesap › "Hesabı sil" (doğrulama koduyla; R1). Personel ve şube yöneticisi: üyelik kapanır, oturumlar ve cihazlar silinir, giriş kaydı (ad, telefon) anonimleşir; personel kaydı ve iş kayıtları salonda kalır (müşteri ve işlem verisi salona aittir). İşletme sahibi: anında silme yok, işletmeyi kapatma talebi platform ekibine düşer; onaylanınca abonelik iptal olur, veriler `CancelledArchiveDays` gün dışa aktarılabilir, sonra arşiv. İşlem kayıtları saklama süresince kalır (`TransactionRetentionYears`) |
| Silme (salona talep) | Panelde "KVKK silme talebi" (yalnız o marka). Ad yazılarak onaylanır; geri alınamaz |
| İtiraz (kampanya) | Salon bazında kampanya izni kapatılır; İYS'ye iletilir |

**Anonimleştirme:** `FullName` → "Silinmiş müşteri", telefon → `+000…{id hash}` (benzersizlik korunur), e-posta ve notlar `null`, `AnonymizedUtc` dolar. Randevu, ödeme ve prim satırları kalır (işlem kaydı yasal yükümlülüğü), müşteri bağı anonim kayıttır. Müşteriye ait serbest metinler boşalır: randevunun müşteri, personel, iptal ve kapora iadesi notu, bekleme notu, ödeme açıklaması, paket iade notu, değerlendirme yorumu ve salonun yanıtı (puan kalır; ürün sahibi kararı 2026-12-08); karta bağlı kapıda sıra biletinde ad "Silinmiş müşteri", telefon boş (T-169). Tutarlar, yöntemler ve durumlar kalır. İşlem `AuditLog(Anonymize)` olarak yazılır.

**Saklama:** `docs/alan/sureler-ve-ayarlar.md` § KVKK. Üç günlük iş:
- `ApplyRetention` (Customers): işlem kaydı süresi dolan kartı yukarıdaki anonimleştirme yolundan anonimleştirir; denetim kaydının IP ve istemci bilgisini boşaltır.
- `PurgeExpiredRecords` (Infrastructure; her modül kendi tablosunu `IExpiredRecordPurger` ile siler, T-169): sonuçlanmış bildirimin alıcı telefonu, değerleri ve metni (`OutboxRetentionDays`, satır ve sayaçlar kalır), panel ve uygulama bildirimleri (`NotificationInboxRetentionDays`), süresi dolan OTP, yenileme jetonu ve güvenilen cihaz (`ExpiredCredentialRetentionDays`), pasif push cihazı (`InactiveDeviceRetentionDays`), açılış duyurusu onay kaydı (`LaunchNotificationRetentionYears`), işlenmiş entegrasyon olayları (`ProcessedEventRetentionDays`), sahte SMS günlüğü (`DevSmsLogRetentionDays`), karta bağlı olmayan kapıda sıra bileti (`WalkInTicketRetentionDays`), süresi dolan içe aktarma önizlemesinin satırları.
- `PurgeArchivedBrandData` (Platform; her modül kendi tablosunu `IArchivedBrandPurger` ile, markanın bağlamında; kisisel-veri-envanteri.md § 7 E5): marka arşivlendikten `ArchivedBrandDeletionDays` (90) gün sonra, marka başına bir kez (`subscriptions.brand_data_erased_utc`, `AuditLog(Anonymize, Brand)`): bütün müşteri kartları (birleştirmede arşivlenen kaynak kartlar dahil) yukarıdaki anonimleştirme yolundan anonimleşir; karta bağlı olmayan kapıda sıra biletleri, içe ve dışa aktarma kayıtları, "Salonlarım" bağları, panel ve uygulama bildirimleri, markanın işletme cihazları ve Google Takvim bağlantıları silinir; bekleyen bildirim iptal olur, bildirimlerin alıcı telefonu, değerleri ve metni silinir; personel "Silinmiş personel" olur (görünen ad, unvan, tanıtım ve fotoğraf silinir), izin ve özel gün notları ile Sales serbest metinleri (gün kapatma açıklaması, stok ve sayım notu, damga düzeltme nedeni, hediye çeki iptal nedeni) boşalır; markadaki üyelikler devre dışı kalır ve platform rolü olmayan kullanıcıların giriş hesabı "Hesabı sil" yolundan anonimleşir (`User.Anonymize`, salon oturumları kapanır); işletme bilgileri silinir: marka telefonu, e-postası, Instagram, web sitesi, kısa tanıtımı, logo ve galeri (dosyalarıyla), şube adresi, konumu ve iletişimi, rezervasyon sayfası notu, salonun kendi aydınlatma metni (standart metne döner) ve kapora hesabı (ürün sahibi kararı 2026-12-19). Tutarlar ve işlem satırları anonim kalır. OMVILA'nın kendi abonelik, fatura ve denetim kayıtları, fatura alanları (unvan, vergi dairesi, vergi numarası; VUK), rıza kayıtları (H-03) ve KVKK silme talepleri (maskeli ad) dokunulmaz.

Rıza kayıtlarının (`consent_records`) silme süresi hukukçu görüşüne bağlıdır (H-03); kayıt silinmez.

## Uygulama güvenliği
- **Kimlik:** ADR-0007. OTP hız sınırları, deneme kilidi, jeton döndürme.
- **OTP:** telefon başına saatlik sınıra yalnız SMS'i giden kodlar sayılır; SMS'siz kod (platform girişinde platform kullanıcısı olmayan numara) yalnız amaç başına beklemeye tabidir, böylece başkası kurbanın numarasını sessizce kilitleyemez. Yanıtlar bilinen ve bilinmeyen numara için aynıdır. Deneme kilidi telefon başınadır: kilit süresince o telefonun hiçbir kodu doğrulanmaz ve yeni kod verilmez. SMS'i gitmeyen kodun kilidi telefonu kilitlemez, yalnız o kodu ve aynı amacı (platform girişi) etkiler. Kod kuyruktan gönderildikten sonra düz metin tutulmaz (sahte sağlayıcının geliştirme günlüğü `infra.dev_sms_log` hariç; yalnız Development/Testing/Staging). **İnceleme girişi** (D2, [magaza-yayini.md](../mimari/magaza-yayini.md) § 5.1): `Auth__Otp__ReviewPhones` ve `Auth__Otp__ReviewCode` verilirse bu numaralarda kod sabittir ve mesaj gitmez; kod sınırlar için gönderilmiş sayılır (bekleme, saatlik sınır, telefon kilidi ve bütçe aynen işler), platform girişi kapsam dışıdır. Numaralar yalnız demo işletmeye bağlı, gerçek kişiye ait olmayan numaralardır; kod kasada, açılışta biçimi denetlenir (tek rakam tekrarı ve ardışık dizi reddedilir). Günlüğe telefon yazılmaz, yalnız amaç. İnceleme bitince değişkenler boşaltılır.
- **Hız sınırı:** IP başına sınırlarda IPv6 adresi /64 önekiyle, IPv4 (ve IPv4'e eşlenmiş IPv6) tam adresle sayılır (`ClientIpPartition`).
- **Yetki:** her uç nokta izin işaretli (mimari test); kiracı izolasyonu çift katman (ADR-0006); kapsam dışı → 404.
- **Girdi:** tüm girdiler sözleşme şemasıyla ve FluentValidation ile doğrulanır. Serbest metinler uzunluk sınırlı. HTML kabul edilmez, çıktıda kaçırılır.
- **SQL:** yalnız EF veya parametreli SQL.
- **Salon galerisi (T-165):** fotoğraflarda kişi yüzü olabilir; yüklemek salonun sorumluluğundadır (veri sorumlusu salon, H-02). Panel "Kişilerin yüzü görünen fotoğraflar için onaylarını alın." der; OMVILA onay kaydı tutmaz. Galeri sağlık verisi için değildir (ürün kuralı 4). Fotoğraflar yeniden kodlanır, meta veri (EXIF, konum) atılır; adres tahmin edilemez ve yalnız salonun kendi bağlantısında gösterilir (keşif yok, ürün kuralı 2).
- **Dosya yükleme:** logo, personel fotoğrafı, galeri fotoğrafı ve dekont. MIME ve boyut kontrolü (logo ≤ 2 MB, dekont ≤ 5 MB, PDF/JPG/PNG; istek gövdesi form okunmadan dosya sınırı + 64 KB ile kesilir, aşan istek 400 `too_large`), yeniden kodlama (resim; JPEG ölçekli çözülür, çözülen piksel alanı ve aynı anda çözme sayısı sınırlı: sureler-ve-ayarlar.md `ImageMax*`), ayrı alan adından sunum.
- **CORS:** yüzey bazında izinli kökenler (`panel.`, `admin.`, rezervasyon alanı). Joker yok.
- **Başlıklar:** HSTS, `Content-Security-Policy` (web uygulamaları), `X-Content-Type-Options`, `Referrer-Policy: strict-origin-when-cross-origin`.
- **Erişim kodları:** 8–10 karakter kriptografik rastgele base62. Deneme hız sınırı IP başına; geçersiz kodlar 404.
- **Webhook'lar:** SMS teslim raporları imza veya IP listesiyle doğrulanır.
- **Gizli değerler:** depoda yok (gitleaks CI). Yapılandırma ortam değişkeni / kasa. Geliştirme için `.env.example`.
- **Bağımlılıklar:** Dependabot/Renovate; yüksek ve kritik açık birleştirmeyi durdurur.
- **Platform erişimi:** her görüntüleme denetime yazılır; platform kullanıcıları marka verisini değiştiremez; telefon maskeli. İstisna: yeni kayıt, salt okunur, iptal ve kurulumda takılanlar e-postaları sahibin adını ve telefonunu yalnız OMVILA ekip adresine (`Platform:OpsAlertEmail`) yazar, ekip salonu arar (ürün sahibi kararı 2026-12-19, T-180); günlüğe yazılmaz.

## İYS (İleti Yönetim Sistemi)
- Kampanya (ticari elektronik ileti) göndermeden önce alıcının İYS'de onaylı olması gerekir. v1'de kampanya gönderimi yok. Rıza toplanır ve `ConsentRecord`'a yazılır; İYS'ye iletim SMS sağlayıcısı seçilince eklenir (T-09).
- Randevu bildirimleri işlem mesajı varsayımıyla İYS dışındadır (H-01).

## Barındırma
- Veri Türkiye'de: canlı sunucu ve nesne deposu yurt içi veri merkezlerinde (T-07, [ADR-0011](../mimari/adr/0011-barindirma.md)). İzleme ve hata kayıtları da kendi sunucumuzda; yurt dışına aktarım yalnız aydınlatmada sayılan sağlayıcılarla (Firebase, e-posta) olur.
- Yedekleme: günlük tam + PITR (en az 7 gün; canlıda 14 gün), şifreli, sunucu sağlayıcısından farklı bir firmada; geri yükleme ayda bir denenir ([canli-ortam.md](../mimari/canli-ortam.md) § 5).
