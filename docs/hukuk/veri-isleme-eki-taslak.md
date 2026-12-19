# Veri işleme eki: taslak (inceleme için)

Durum: **ürün sahibi onayladı (2026-12-19)**, yayına hazırlanıyor (H-07, KARAR-GUNLUGU § WhatsApp hukuk kararları K1). Hukukçu incelemesinden geçmedi; mevzuat araştırmasıyla yazıldı. Hukuk görüşü değildir.

Bu ek, salonun OMVILA aboneliğinin (kullanım koşulları) parçasıdır. Salonun müşteri verisinde salon veri sorumlusu, OMVILA veri işleyendir (H-02; [kisisel-veri-envanteri.md](kisisel-veri-envanteri.md) § 2, § 4). Salon ayrıca imza atmaz: kullanım koşullarını kayıtta kabul etmesi (T-156, `identity.terms_acceptances`) bu eki de kapsar; ek, koşulların sürümüyle birlikte sürümlenir.

Hizmet sağlayıcının kimliği depoda yazılmaz: `{AD_SOYAD}`, `{ADRES}`, `{EPOSTA}` kullanım koşullarındaki gibi derlemede dolar. Dışa aktarma süresi metne gömülmez, `site.json` `cancelledArchiveDays`'ten gelir (`{ARSIV_GUNU}`). 48 saat, 15 gün, 5 iş günü, 30 gün, 90 gün ve 16 gün sözleşme taahhüdüdür, ayar değildir (kullanım koşullarındaki 30 ve 15 gün gibi).

## Dayanaklar

| Kaynak | Metne etkisi |
|---|---|
| 6698 sayılı KVKK md. 3/1-ğ, ı | Veri işleyen: veri sorumlusunun verdiği yetkiye dayanarak onun adına işleyen. Salon sorumlu, OMVILA işleyen. |
| KVKK md. 12/1–2 | Veri sorumlusu, verinin kendi adına başkasınca işlenmesi halinde gerekli tedbirlerin alınmasından veri işleyenle **birlikte** sorumludur. Bu ek o tedbirleri sözleşmeye bağlar. |
| KVKK md. 12/4 | Veri işleyen öğrendiği kişisel veriyi kanuna aykırı açıklayamaz, işleme amacı dışında kullanamaz; yükümlülük görevden ayrıldıktan sonra da sürer (gizlilik maddesi). |
| KVKK md. 12/5; Kurul'un 24.01.2019 tarihli 2019/10 sayılı kararı | İhlali veri sorumlusu en kısa sürede, en geç 72 saat içinde Kurul'a ve ilgili kişiye bildirir. Veri işleyen ihlali veri sorumlusuna gecikmeksizin bildirir. |
| KVKK md. 9 (7499 ile değişik); Yurt Dışına Aktarım Yönetmeliği (RG 10.07.2024); Kurul'un 04.06.2024 tarihli 2024/959 sayılı kararı (standart sözleşmeler) | Yurt dışı aktarım standart sözleşmeyle; imzadan sonra 5 iş günü içinde Kurum'a bildirim. Bildirmeme cezası veri işleyene de uygulanır (md. 18/1). |
| KVKK md. 7, 11, 13; Silme, Yok Etme veya Anonim Hale Getirme Yönetmeliği | İlgili kişi başvurularına destek; sözleşme bitince silme veya iade. |
| 6098 sayılı TBK | Ek, salonun kabul ettiği abonelik sözleşmesinin parçasıdır; ayrı imza gerekmez. |
| Burtinet ve sunucu.com.tr veri işleme sözleşmeleri ([canli-ortam.md](../mimari/canli-ortam.md) § 1) | Alt işleyenlere aynı yükümlülükler yansır (Burtinet ihlal bildirimi 48 saat, sözleşme sonunda 40 günde silme). |

## Metin

Yayındaki metin `web/tanitim/content/veri-isleme-eki.json`, sayfa `/yasal/veri-isleme-eki/` (tasarım `design/ekranlar/tanitim-sitesi/VeriIslemeEki*.png`). Sürümü kullanım koşullarıyla aynıdır (`scripts/check_legal_versions.py`). Bölümler: taraflar ve konu, süre, işlenen veriler ve ilgili kişiler (veri kategorisi tablosu), amaç ve talimat, gizlilik, güvenlik tedbirleri ([kisisel-veri-envanteri.md](kisisel-veri-envanteri.md) § 6), alt işleyenler (tablo; değişiklik 15 gün önceden bildirilir), yurt dışına aktarım, salonun yükümlülükleri (K3), başvurular, ihlal ve denetim, sözleşme sona erince, değişiklik ve iletişim.

Alt işleyenler: Burtinet (sunucu, İstanbul), sunucu.com.tr (dosya deposu ve şifreli yedek, İstanbul), Mutlucell (SMS, Türkiye), Verimor (WhatsApp aracısı ve yedek SMS, Türkiye), Meta Platforms / WhatsApp LLC (ABD ve diğer ülkeler), Google Firebase (push; iOS'ta APNs üzerinden, ABD), Google Takvim (ABD, yalnız personel bağlarsa), Zoho (e-posta, AB). Test sunucusu (Hostinger, Almanya) salon verisi tutmadığı için listede yok.

## Varsayımlar (ürün sahibi onayı 2026-12-19)

1. **Ayrı imza yok (onaylandı).** Ek kullanım koşullarının parçasıdır; kayıttaki koşul kabulü eki de kapsar (TBK; T-156). Salonla ayrı imzalı sözleşme yapılmaz (K1 "Salonlar ayrı sözleşme imzalamaz").
2. **Personel verisi bu eke girdi (onaylandı).** Envanter § 2 personel verisini "karma, karar gerekiyor" diye bırakmıştı. Çalışma saati, izin ve prim salonun işveren sıfatıyla tuttuğu veridir; bu ekte salon adına işlenen veri sayıldı. Personelin kendi giriş hesabı OMVILA'nın veri sorumluluğunda kalır (aydınlatma metni). Hukukçuya yine sorulur (envanter § 10 soru 2).
3. **İhlal bildirimi 48 saat (ürün sahibi kararı, 2026-12-19).** Kurul'a bildirim süresi 72 saat veri sorumlusu (salon) için işler; OMVILA'nın salona bildirimi en geç 48 saat, salona en az 24 saat kalır. Burtinet'in OMVILA'ya taahhüdü de 48 saattir; süre "öğrendiğimiz andan" işler. Önerilen 24 saat seçilmedi.
4. **Alt işleyen değişikliği 15 gün önceden bildirilir; itirazda iade yok (ürün sahibi kararı).** Salon itiraz edip anlaşamazsa aboneliğini iptal edebilir; iptal ödenmiş dönemin sonunda geçerli olur, kısmi iade yapılmaz (kullanım koşullarıyla aynı). Önerilen kalan günlerin iadesi seçilmedi.
5. **Sözleşme sonunda silme: arşivden sonra en geç 90 gün (onaylandı).** İş yazıldı (19.12.2026, `PurgeArchivedBrandData`; envanter E5): arşivden `ArchivedBrandDeletionDays` (90) gün sonra müşteri ve personel verisi anonimleşir (ürün sahibi onayı: anonimleştirme, personel dahil). İlk ücretli abonelik ancak deneme ve ödenmiş dönem bittikten sonra sona erebileceği için işin canlıya çıkıştan birkaç hafta sonra hazır olması yeter; ancak metin yayımlandığı gün taahhüt doğar.
6. **Başvuru iletimi 5 iş günü, belge 30 gün, yerinde denetim yılda bir (onaylandı).** Küçük işletmeler için uygulanabilir tutuldu; yerinde denetim yerine önce belge.
7. **Alt işleyen listesinde Verimor'un SMS yedeği.** Mutlucell asıl SMS sağlayıcısı; Verimor adaptörü yedek olarak ve WhatsApp aracısı olarak listede. Meta için tüzel kişi "Meta Platforms (WhatsApp LLC)" yazıldı; Meta'nın ekinde alıcı WhatsApp LLC'dir.
8. **SS-2 / SS-3.** Salon verisinde OMVILA veri işleyen olduğundan doğru standart sözleşme türü SS-3 olabilir; Meta'nın eki yalnız SS-2'yi kurar. Kabul edilen risk (KARAR-GUNLUGU § WhatsApp hukuk kararları, kabul edilen riskler 1); metin "standart sözleşme hükümleri" der, türü yazmaz, "Kurum'a bildirildi" demez (K1 (c)).
