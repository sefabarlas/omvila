# Kişisel veri işleme envanteri ve VERBİS hazırlığı (A4)

Durum: **taslak, hukukçu incelemesine hazırlık.** Bu belge hukuki danışmanlık değildir; koddan ve depodaki belgelerden çıkarılmış bir envanterdir. Hukuki sebep, saklama süresi ve rol önerileri hukukçu onayına kadar varsayımdır (H-02, H-03). Yol haritası A4 ([yol-haritasi.md](../urun/yol-haritasi.md)).

Kaynak: `api/src` EF model anlık görüntüleri (8 Aralık 2026, `main` 06e80ba6), [guvenlik-kvkk.md](../standartlar/guvenlik-kvkk.md), [sureler-ve-ayarlar.md](../alan/sureler-ve-ayarlar.md) § KVKK, [aydinlatma-taslak.md](aydinlatma-taslak.md), [kullanim-kosullari-taslak.md](kullanim-kosullari-taslak.md). Tablo veya alan eklenince bu belge de güncellenir.

Tablolar VERBİS'in istediği başlıklara göre düzenlendi: işleme amacı, veri kategorisi, ilgili kişi grubu, alıcı grubu, yurt dışına aktarım, azami saklama süresi, teknik ve idari tedbirler. Kategori ve grup adları VERBİS'teki hazır listelerden seçilecek adlara yakın tutuldu (öneri; VERBİS ekranındaki adla son kez eşlenmeli).

## 1. Hukuk metinleri (H-01…H-05) ve durum

| Kod | Konu | Depodaki durum |
|---|---|---|
| H-01 | Randevu hatırlatması ve salonun şablon SMS'leri işlem mesajı mı (İYS dışı) | Varsayım: evet (T-140). Hukukçu görüşü yok |
| H-02 | Veri sorumlusu / veri işleyen ayrımı | Varsayım: salon müşteri verisinde salon sorumlu, OMVILA işleyen. Aydınlatma metinleri bu varsayımla yazıldı (T-154). Hukukçu görüşü yok |
| H-03 | Saklama süreleri | `TransactionRetentionYears` 3/5/10 (varsayılan 3), `AuditLogRetentionYears` 2, `OutboxRetentionDays` 180, fatura 5 yıl (VUK). `sureler-ve-ayarlar.md`'de "✔ hukuk" işareti var ama hukukçu incelemesi yapılmadı |
| H-04 | SSS, hesap silme ve kapora/iade metinleri | Uygulamada metinler var; hukukçu incelemesi yok |
| H-05 | Tanıtım sitesi yasal sayfaları | Aydınlatma (T-154), kullanım koşulları ve iletişim (T-155) taslak olarak yayında; hukukçu incelemesi bekleniyor |

Bu envanter H-02 ve H-03'ün hukukçuya götürülecek girdisidir.

## 2. Roller

| Veri | Veri sorumlusu | OMVILA'nın rolü | Not |
|---|---|---|---|
| İşletme hesabı: salon sahibi, yönetici, personel kullanıcıları; marka, şube, abonelik, fatura | OMVILA | Veri sorumlusu | Sözleşme (kullanım koşulları) OMVILA ile salon arasında |
| Personel kaydı (`tenancy.staff`: ad, fotoğraf, çalışma saati, izin, prim oranı) | Salon (Brand); personelin giriş hesabı OMVILA | Salonun iş ilişkisi verisi için veri işleyen; personelin kendi hesabı için veri sorumlusu | Prim, izin, çalışma saati salonun işveren sıfatıyla tuttuğu veridir. Ürün sahibi kararı (19.12.2026): veri işleme ekinde salon adına işlenen veri sayılır; hukukçuya yine sorulur (§ 10 soru 2) |
| Salon müşterisi: kart, randevu, ödeme, paket, not, değerlendirme, bekleme, kapıda sıra, rıza | Salon (Brand) | Veri işleyen (H-02) | Salon başına ayrı RLS; OMVILA bu veriyi kendi amacıyla kullanmaz |
| Müşteri uygulaması hesabı (`customers.customers` küresel kimlik, cihaz, kayıtlı salonlar, uygulama içi bildirim) | OMVILA | Veri sorumlusu | Kimlik birden çok salonda ortak; aydınlatma taslağı bunu OMVILA'ya bağlıyor (T-154) |
| Platform ekibi (`identity.users.platform_role`, denetim kaydı) | OMVILA | Veri sorumlusu | |
| Tanıtım sitesi: açılış duyurusu kaydı, iletişim e-postası | OMVILA | Veri sorumlusu | Site çerez ve ölçüm kullanmıyor |
| Güvenlik kayıtları (OTP, oturum, denetim kaydında IP ve istemci) | OMVILA | Veri sorumlusu | Salon verisine ilişkin denetim satırları için de OMVILA kendi güvenliği amacıyla tutar |

Sonuç: OMVILA hem veri sorumlusu (kendi kullanıcıları, platform, tanıtım) hem veri işleyendir (salon müşterileri). VERBİS kaydı yalnız veri sorumlusu sıfatıyla yapılır; envanterin § 3'ü OMVILA'nın kaydına girer, § 4 salonların kendi envanterine girdi olarak verilir ve veri işleme ekinin (aydinlatma-taslak.md "Metin dışı yükümlülükler" 4) dayanağıdır.

## 3. OMVILA'nın veri sorumlusu olduğu işlemeler

| # | Süreç / amaç | Veri kategorisi | Veriler (tablo.alan) | İlgili kişi grubu | Hukuki sebep önerisi (KVKK md. 5) | Azami saklama | Alıcı grubu |
|---|---|---|---|---|---|---|---|
| O1 | İşletme hesabı açma, telefonla giriş | Kimlik, İletişim | `identity.users` (full_name, phone_e164, language_code, last_login_utc), `identity.user_memberships` (rol, şube) | Ürün veya hizmet alan kişi (salon sahibi, yönetici, personel) | Sözleşmenin kurulması ve ifası (5/2-c) | Hesap açık olduğu sürece; marka arşivlendikten 90 gün sonra platform rolü olmayan kullanıcının hesabı anonimleşir (ad ve telefon; E5, ürün sahibi kararı 19.12.2026) | WhatsApp (Verimor, Meta ABD) ve SMS sağlayıcısı (OTP), barındırma |
| O2 | Kullanım koşulları kabulünün ispatı | Hukuki işlem, İşlem güvenliği | `identity.terms_acceptances` (user_id, document_version, accepted_utc, ip_address) | Aynı | Hakkın tesisi, kullanılması, korunması (5/2-e) | Sözleşme sona erdikten sonra zamanaşımı (öneri: 10 yıl, TBK md. 146; hukukçu) | Barındırma |
| O3 | Kimlik doğrulama ve oturum güvenliği | İşlem güvenliği | `identity.otp_challenges` (phone_e164, code_hash, IP sayımı), `identity.refresh_tokens` (token_hash), `identity.trusted_devices` (phone_e164, token_hash) | Tüm kullanıcılar | Meşru menfaat (5/2-f). İşletme kullanıcılarının son 30 günlük oturumu (ad, rol, web/uygulama, giriş, son etkinlik, kapanış) destek amacıyla platform panelinde yetkili ekibe gösterilir; IP ve telefon gösterilmez, her açılış denetime yazılır (Dilim 12, T-185; hukukçu incelemesine eklendi) | Süre dolumundan 30 gün sonra silinir (`PurgeExpiredRecords`, `ExpiredCredentialRetentionDays`; T-169) | Barındırma |
| O4 | İşletme bilgileri ve rezervasyon sayfası | Kimlik, İletişim, Lokasyon (işletme), Görsel kayıt | `tenancy.brands` (legal_name, tax_number, tax_office, phone, email, instagram, website, logo), `tenancy.branches` (adres, enlem/boylam, telefon, e-posta), personel ve galeri fotoğrafları (dosya deposu) | Ürün veya hizmet alan kişi (şahıs işletmesi sahibi) | Sözleşmenin ifası (5/2-c); fotoğraflar salonun yüklemesiyle | Marka arşivlendikten 90 gün sonra iletişim bilgileri, şube adresi, logo, galeri ve personel fotoğrafları, rezervasyon sayfası metinleri ve kapora hesabı silinir; fatura alanları (unvan, vergi dairesi, vergi numarası) VUK süresince kalır (E5, ürün sahibi kararı 19.12.2026) | Rezervasyon sayfası ziyaretçileri (herkese açık alanlar), barındırma |
| O5 | Kapora IBAN'ının gösterimi | Finans | `tenancy.brand_bank_accounts` (iban_encrypted, iban_last4, account_holder_name, bank_name) | Ürün veya hizmet alan kişi | Sözleşmenin ifası (5/2-c) | Hesap açık olduğu sürece; değişince eski değer tutulmaz | Kapora ödeyecek müşteri (yalnız ilgili randevuda) |
| O6 | Abonelik, havale eşleştirme, fatura | Finans, Müşteri işlem, Hukuki işlem | `platform.subscriptions`, `platform.subscription_invoices`, `platform.payment_notices` (sender_name, dekont dosyası, notified_by_user_id), `platform.bank_transactions` (sender_name, description, bank_reference), `notifications.credit_transactions` | Ürün veya hizmet alan kişi | Sözleşmenin ifası (5/2-c); hukuki yükümlülük (5/2-ç; VUK md. 253: 5 yıl, TTK md. 82: 10 yıl) | Fatura ve defter kaydı: hesap yılının sonundan itibaren 5 yıl (VUK), ticari defter belgeleri 10 yıl (TTK); **silme işi yok** | Muhasebe, banka, yetkili kamu kurumları, e-posta sağlayıcısı (fatura e-postası) |
| O7 | SMS başlığı onayı | Kimlik | `notifications.brand_sms_senders` (name, approved_name) | Ürün veya hizmet alan kişi | Sözleşmenin ifası | Hesap süresi | SMS sağlayıcısı (başlık tescili, T-03) |
| O8 | Bildirimler (panel içi, push, e-posta) | İletişim, İşlem güvenliği | `notifications.in_app_notifications` (title, body: müşteri adı içerebilir), `notifications.devices` (push_token, platform, app_version), `notifications.notification_preferences`, `notifications.owner_email_sends` | Tüm kullanıcılar | Sözleşmenin ifası | **Silme işi yok** (E1) | FCM (Google, ABD), e-posta sağlayıcısı |
| O9 | Google Takvim bağlantısı | İletişim, İşlem güvenliği | `integrations.calendar_links` (account_email, access/refresh_token_encrypted) | Personel | Açık rıza / sözleşmenin ifası (kullanıcının kendi bağlantısı) | Bağlantı kesilince jetonlar silinir ve Google'da iptal edilir (`CalendarConnections.DisconnectAsync`) | Google (ABD) |
| O10 | Denetim kaydı | İşlem güvenliği | `platform.audit_logs` (actor_id, ip_address, user_agent, changes) | Tüm kullanıcılar, platform ekibi | Meşru menfaat (5/2-f); hukuki yükümlülük (5651 değil; KVKK md. 12 tedbiri) | Satır silinmez; IP ve istemci 2 yıl sonra boşaltılır (`ApplyRetention`) | Barındırma |
| O11 | Platform ekibi erişimi | Kimlik, İletişim, İşlem güvenliği | `identity.users` (platform_role), denetim kaydı | Çalışan / platform ekibi | Sözleşmenin ifası; meşru menfaat | Görev süresi + 2 yıl (öneri) | Barındırma |
| O12 | Müşteri uygulaması hesabı | Kimlik, İletişim, Müşteri işlem | `customers.customers` (full_name, phone_e164, email, birth_year, has_app_account), `customers.customer_saved_brands`, `notifications.customer_notifications` (title, body), `notifications.devices` | Ürün veya hizmet alan kişi (son kullanıcı) | Sözleşmenin kurulması ve ifası (5/2-c) | Hesap silinene kadar; silmede anonimleştirme (`CustomerAccountEraser`) | FCM (Google, ABD), WhatsApp (Verimor, Meta ABD) ve SMS sağlayıcısı (OTP) |
| O13 | Açılış duyurusu | İletişim, Pazarlama, İşlem güvenliği | `platform.launch_notifications` (email, consent_version, consent_ip, consented_utc) | Potansiyel ürün veya hizmet alıcısı | Açık rıza (5/1) + 6563 ticari ileti onayı | Duyuru gönderilince veya geri alınınca kullanılmaz; ispat için onaydan 3 yıl sonra silinir (`LaunchNotificationRetentionYears`, T-154 (3), T-169) | Barındırma (açılışa kadar Almanya), e-posta sağlayıcısı |
| O14 | İletişim e-postası ve KVKK başvuruları | Kimlik, İletişim, Talep/şikâyet | E-posta kutusu (uygulama dışında) | Potansiyel ürün veya hizmet alıcısı, herkes | Meşru menfaat; başvurularda hukuki yükümlülük (KVKK md. 13) | Öneri: 2 yıl | E-posta sağlayıcısı |
| O15 | Uygulama günlükleri | İşlem güvenliği | Serilog günlükleri (ad, telefon, IBAN, not yazılmaz kuralı; IP ve kimlikler olabilir) | Tüm kullanıcılar | Meşru menfaat | **Süre tanımlı değil** (E6) | Barındırma |

## 4. Salon adına işlenen müşteri verisi (OMVILA veri işleyen)

Salon bu verinin veri sorumlusudur; kendi VERBİS kaydına ve envanterine bunları kendisi yazar. OMVILA'nın görevi talimatla işlemek, güvenliği sağlamak, alt işleyenleri bildirmek ve süresi dolanı silmektir.

| # | Süreç / amaç | Veri kategorisi | Veriler (tablo.alan) | Hukuki sebep önerisi (salonun) | Saklama (koddaki) | Alt işleyen / alıcı |
|---|---|---|---|---|---|---|
| S1 | Müşteri kartı | Kimlik, İletişim, Müşteri işlem | `customers.brand_customers` (display_name, birth_year, notes, preferred_staff, sayaçlar, is_blocked, block_reason), `customers.customers` (ad, telefon, e-posta) | Sözleşmenin ifası (5/2-c); not ve engel için meşru menfaat | Son ziyaretten `TransactionRetentionYears` (3/5/10) sonra anonimleşir (`ApplyRetention`) | Barındırma |
| S2 | Randevu | Müşteri işlem | `scheduling.appointments` (customer_note, staff_note, cancellation_note, kanal, durumlar, kapora alanları), `appointment_items`, `appointment_series`, `appointment_access_codes` | Sözleşmenin ifası | Satır kalır, müşteri bağı anonim karta geçer; müşteri, personel, iptal ve kapora iadesi notu boşalır (T-169) | SMS sağlayıcısı, FCM, Google Takvim (personel bağladıysa: hizmet adı ve kısaltılmış müşteri adı, ABD) |
| S3 | Kapora, tahsilat, paket, prim | Finans, Müşteri işlem | `sales.payments` (amount, method, reference), `sales.customer_packages` (refund_note), `sales.package_session_usages`, `sales.commission_entries`, `sales.cash_day_closes` | Sözleşmenin ifası; hukuki yükümlülük (VUK) | Satır kalır, bağ anonim; `reference` ve `refund_note` boşalır, tutarlar kalır (T-169) | Barındırma |
| S4 | Bekleme listesi ve teklif | Müşteri işlem | `scheduling.waitlist_entries` (note, tercih), `scheduling.waitlist_offers` | Sözleşmenin ifası | Satır kalır; `note` boşalır (T-169) | SMS, FCM |
| S5 | Kapıda sıra | Kimlik, İletişim | `scheduling.walk_in_tickets` (customer_name, phone_e164) | Sözleşmenin ifası | Karta bağlı bilet kartla anonimleşir (KVKK silmesi, `ApplyRetention`); karta bağlı olmayan bilet sıra gününden 30 gün sonra silinir (`WalkInTicketRetentionDays`; T-169) | SMS |
| S6 | Değerlendirme | Müşteri işlem | `reviews.reviews` (rating, comment, reply_text, replied_by_name) | Meşru menfaat; yayın için açık rıza önerilir | Bağ anonim karta geçer; yorum ve salonun yanıtı boşalır, puan kalır (ürün sahibi kararı 2026-12-08, T-169) | Rezervasyon sayfası ziyaretçileri (yayımlanırsa, ad kısaltılmış) |
| S7 | Rıza ve aydınlatma kaydı | Pazarlama, Hukuki işlem, İşlem güvenliği | `customers.consent_records` (consent_type, channel, document_version, ip_address, is_granted) | Hakkın tesisi (ispat) | Silinmez; süre hukukçu görüşüne bağlı (H-03) | İYS (kampanya açılınca, T-09) |
| S8 | Randevu bildirimleri (SMS, push, WhatsApp, e-posta) | İletişim, Müşteri işlem | `notifications.notification_outbox` (recipient_phone, payload, rendered_body), `notifications.customer_notifications` | Sözleşmenin ifası; H-01 | Alıcı telefonu, değerler ve metin 180 gün sonra boşalır, satır ve sayaçlar kalır (`OutboxRetentionDays`); uygulama bildirimleri 180 gün sonra silinir (`NotificationInboxRetentionDays`); OTP kodu gönderimden sonra silinir (T-169) | SMS sağlayıcısı (Verimor, T-03), WhatsApp (Verimor/Connexease → Meta, ABD; T-176), FCM (ABD), e-posta sağlayıcısı |
| S9 | İçe ve dışa aktarma | Kimlik, İletişim, Müşteri işlem | `customers.customer_imports` (rows: CSV satırları, file_name), `customers.data_exports` (content, email) | Salonun talimatı | Dışa aktarma içeriği 7 günde silinir; içe aktarma satırları "Kaydet"te veya önizleme süresi dolunca silinir (T-169) | E-posta sağlayıcısı (indirme bağlantısı) |
| S10 | KVKK silme talebi | Kimlik, Hukuki işlem | `customers.data_deletion_requests` (customer_name_masked, due_on) | Hukuki yükümlülük (KVKK md. 7, 13) | Süre tanımlı değil | Barındırma |
| S11 | Günlük özet ve prim raporları | Müşteri işlem | `scheduling.branch_daily_summaries` (toplamlar, kişi verisi yok) | — | — | E-posta sağlayıcısı |

**Tutulmayan veri:** sağlık verisi, tam doğum tarihi, cinsiyet, kart bilgisi, kimlik numarası, müşteri fotoğrafı (C8 ve S-28 açık). Özel nitelikli kişisel veri bilinçli olarak işlenmez; serbest metin alanlarına (not, yorum) yazılma riski panel uyarısıyla azaltılır.

## 5. Alıcılar ve aktarımlar

| Alıcı | Hizmet | Konum | Hangi veri | Durum | Yurt dışı aktarım aracı (KVKK md. 9) |
|---|---|---|---|---|---|
| Barındırma | Sunucu ve veritabanı (Burtinet VPS, İstanbul; veri işleme sözleşmesi `burtinet.com/sozlesmeler/dpa`, DDoS anında trafik Voxility/StormWall'da temizlenir, veri taşınmaz); dosyalar ve şifreli yedek (sunucu.com.tr Nesne Depolama, İstanbul; PITR 14 gün) | Canlı: Türkiye (T-07, [ADR-0011](../mimari/adr/0011-barindirma.md)). Test: Hostinger, Almanya | Tümü | T-07 seçildi (2026-12-08) | Canlıda yok. Test sunucusundaki tek açılış duyurusu kaydı (ürün sahibinin kendisi) 23.12.2026'da silindi |
| SMS sağlayıcısı (Mutlucell; Verimor SMS adaptörü yedek) | OTP, randevu SMS'i | Türkiye | Telefon, mesaj metni (ad, salon, saat) | T-03: Mutlucell (2026-12-15; 10 Aralık'taki Verimor kararının yerine) | Gerekmez |
| WhatsApp: Verimor (Connexease iş ortağı) ve Meta (WhatsApp Business Platform) | Randevu ve kapora bildirimleri, giriş doğrulama kodu (onaylı şablonlar; T-177) | Verimor Türkiye; mesaj Meta altyapısından geçer (ABD ve diğer ülkeler) | Müşteri ve salon kullanıcısı telefonu, doğrulama kodu, şablon değişkenleri (ad, salon, hizmet, saat, kapora tutarı), teslim durumu | T-176, T-177 (giriş kodu da WhatsApp'tan, ulaşmazsa SMS); canlıda deneme listesiyle 2026-12-17'den beri açık | **Karar (17.12.2026, KARAR-GUNLUGU § WhatsApp hukuk kararları K1):** Meta'nın WhatsApp Business veri aktarım ekindeki Türkiye standart sözleşmesi (SS-2, Kurul kararı 2024/959); aktaran OMVILA. WhatsApp LLC imzası yok (Kurum 05.02.2025 ölçütüyle geçersiz sayılabilir); ürün sahibi riski üstlendi, imzalı metin istenir, OMVILA iyi niyet bildirimi yapar. Verimor yurt içinde: veri işleme sözleşmesi yeter. Salon adına standart aydınlatma metnine ve veri işleme ekine yazılır |
| Google Firebase (FCM, APNs FCM üzerinden) | Push | ABD | Push jetonu, bildirim başlığı ve metni | T-04 seçildi | Standart sözleşme + 5 iş günü içinde Kurul'a bildirim |
| Zoho Mail SMTP | E-posta | AB (hesap zoho.eu veri merkezinde; ürün sahibi teyidi 8 Aralık 2026) | Alıcı e-postası, e-posta içeriği (fatura, dışa aktarma bağlantısı, özet) | T-05 seçildi | Standart sözleşme + bildirim |
| Google Takvim | Personelin takvimine tek yönlü aktarım | ABD | Randevu saati, hizmet adı, **kısaltılmış müşteri adı** ("Ayşe Y.", `SyncCalendarEvents.Title`) | Sahte sağlayıcı; gerçek OAuth K7'yi bekliyor | Salonun aktarımı: salon adına OMVILA'nın alt işleyeni Google. **Ürün sahibi kararı (8 Aralık 2026):** kısaltılmış ad kalır; salon adına standart aydınlatma metnine ve veri işleme ekine Google alt işleyen olarak yazılır, standart sözleşme gerekir |
| Apple / Google mağazaları | Uygulama dağıtımı | ABD | Uygulama mağazası verisi (OMVILA'ya gelmez) | — | — |
| Muhasebe hizmeti | Fatura, defter | Türkiye | Fatura bilgisi | Seçilmedi | — |
| Yetkili kamu kurumları | Kanuni talep | Türkiye | Gerektiği kadar | — | — |
| İYS | Ticari ileti onayı | Türkiye | Telefon/e-posta, onay | Kampanya yok (T-09); açılış duyurusu için kayıt gerekebilir | — |

## 6. Teknik ve idari tedbirler

VERBİS'te işaretlenecek tedbirler (kodda ve belgelerde karşılığı olanlar):

**Teknik:** kiracı izolasyonu (PostgreSQL RLS + uygulama süzgeci, ADR-0006); rol ve izin denetimi, kapsam dışı 404; IBAN ve OAuth jetonlarının uygulama düzeyinde şifrelenmesi; OTP HMAC özeti, yenileme jetonu SHA-256 özeti; telefonun Personel rolünde maskelenmesi; günlüklerde ad, telefon, IBAN, not yazılmaması; denetim kaydı (her platform görüntülemesi dahil; uygulama rolü satır silemez); hız sınırları, OTP bütçesi; HTTPS, HSTS, CSP; yüklenen resimlerin yeniden kodlanması ve EXIF/konum silinmesi; dışa aktarma bağlantısının imzalı, kısa ömürlü ve `no-store` olması; anonimleştirme ve saklama işi (`ApplyRetention`); günlük tam yedek + PITR; bağımlılık taraması (Dependabot), gizli değer taraması (gitleaks); güvenlik gözden geçirmesi ve yük testi ([a3-guvenlik-ve-yuk.md](../mimari/a3-guvenlik-ve-yuk.md)).

**İdari (yapılacak):** kişisel veri işleme envanteri (bu belge); saklama ve imha politikası (§ 8); veri ihlali müdahale planı (72 saat); platform ekibi ve alt işleyenlerle gizlilik taahhüdü ve sözleşme; salonlarla veri işleme eki; yetki matrisi ([roller-yetkiler.md](../alan/roller-yetkiler.md)); periyodik iç denetim ve erişim gözden geçirmesi; KVKK başvuru süreci (30 gün).

## 7. Koddaki eksik tedbirler

Ürün sahibi kararı (8 Aralık 2026): E1–E4 ve E8 için metin değişikliği ayrı bir kod işinde yapılır (T-169). **Durum:** E1–E4 ve E8 uygulandı (`PurgeExpiredRecords`, katılımcılarda serbest metin temizliği, standart metin 2026-12-08); `consent_records` hukukçu görüşüne kadar silinmez. E5 müşteri ve personel verisi için uygulandı (19.12.2026, `PurgeArchivedBrandData`); E6 canlıya çıkış hazırlığında (A1) ve hukukçu görüşüyle ele alınır.

| # | Eksik | Etki | Öneri |
|---|---|---|---|
| E1 | Süresi dolan kayıtları silen iş yok: `notification_outbox` (`OutboxRetentionDays` 180 belgede var, uygulayan iş yok; recipient_phone, payload, rendered_body kalıyor), `otp_challenges`, süresi geçmiş `refresh_tokens` ve `trusted_devices`, `in_app_notifications`, `customer_notifications`, pasif `devices`, `consent_records`, `launch_notifications` (3 yıl, T-154 (3)), `infra.outbox_events` (işlenmiş olay yükleri), `infra.dev_sms_log` (yalnız test) | Saklama süresi taahhüdü (aydınlatma metni) ile kod uyuşmuyor | Tek `PurgeExpiredRecords` günlük işi; süreler `sureler-ve-ayarlar.md`'ye **Uygulandı (T-169):** `PurgeExpiredRecords`, her modül kendi tablosunu `IExpiredRecordPurger` ile siler; `consent_records` hukukçuya kadar silinmez (H-03). |
| E2 | `walk_in_tickets.customer_name` ve `phone_e164` hiç silinmiyor, KVKK silmesi ve `ApplyRetention` bu tabloya dokunmuyor (Scheduling katılımcısı yalnız yaklaşan randevuları iptal ediyor) | Silme talebi yerine getirilmiş sayılır ama ad ve telefon kalır | Erasure katılımcısında karta bağlı biletleri anonimleştirmek; karta bağlı olmayanları sıra gününden N gün sonra silmek **Uygulandı (T-169):** karta bağlı biletin anonimleşmesi koddaydı (#104) ve artık testle doğrulanıyor; karta bağlı olmayan bilet sıra gününden 30 gün sonra silinir. |
| E3 | Anonimleştirmede serbest metinler kalıyor: `appointments.customer_note`, `staff_note`, `cancellation_note`, `waitlist_entries.note`, `sales.payments.reference`, `customer_packages.refund_note`, `reviews.comment` | Notta ad, telefon veya sağlık bilgisi yazılmışsa anonim kayıt kişiyi belirlenebilir kılar | Erasure ve retention'da müşteriye ait serbest metinleri boşaltmak (işlem tutarları kalır) **Uygulandı (T-169):** notlar, ödeme açıklaması, paket iade notu; ürün sahibi kararıyla (8 Aralık 2026) `reviews.comment` ve salonun yanıtı (`reply_text`, yanıt zamanı ve yanıtlayan) da boşalır, puan kalır. |
| E4 | Yarım kalan `customer_imports.rows` (tüm CSV satırları) `expires_utc` sonrası silinmiyor | Salonun yüklediği müşteri listesi süresiz kalır | E1 işine eklemek **Uygulandı (T-169).** |
| E5 | Arşivlenen markanın (abonelik bitti, `brand_archived_utc`) verisi için silme süresi ve işi yok; işletme kullanıcısı hesabını silme yolu yok | Veri sorumlusu olarak OMVILA'nın saklama süresi tanımsız; veri işleyen olarak sözleşme bitince salonun verisini iade/silme yükümlülüğü | **Süre kararlaştı (ürün sahibi, 19.12.2026; veri işleme eki):** arşivden sonra en geç 90 gün içinde salonun müşteri verisi silinir veya anonimleşir, yedekte en çok 16 gün daha kalır; fatura kayıtları VUK süresince. **Uygulandı (19.12.2026):** `PurgeArchivedBrandData` günlük işi arşivden `ArchivedBrandDeletionDays` (90) gün sonra müşteri ve personel verisini anonimleştirir (ürün sahibi onayı: KVKK silmesiyle aynı yol, personel dahil; ayrıntı [guvenlik-kvkk.md § Saklama](../standartlar/guvenlik-kvkk.md)). İkinci karar (19.12.2026): aynı iş işletme bilgilerini (O4; fatura alanları VUK süresince kalır) ve platform rolü olmayan işletme kullanıcılarının giriş hesaplarını (O1, "Hesabı sil" yolu) de temizler. Açık kalan: fatura alanlarının VUK süresi sonunda silinmesi (fatura kesilmeye başlayınca, S-14) |
| E6 | Uygulama günlüklerinin (Serilog) saklama süresi ve konumu tanımlı değil | IP ve kimlik içeren günlükler süresiz kalabilir | Canlı ortamda (A1) günlük döndürme ve azami süre (öneri 6 ay–1 yıl) |
| E7 | `guvenlik-kvkk.md` envanterinde "cinsiyet" alanı geçiyor; kodda böyle bir alan yok | Belge hatası | Bu PR'da belgeden çıkarıldı |
| E8 | Google Takvim etkinlik başlığında kısaltılmış müşteri adı (ad + soyadın baş harfi) ABD'ye gidiyor | Yurt dışı aktarım; salonun aydınlatmasında yazmıyor | Karar (8 Aralık 2026): ad kalır; salon adına standart aydınlatma metnine (`StandardPrivacyNotice`, yeni sürüm) ve veri işleme ekine yazılır **Uygulandı (T-169):** standart metin sürümü `Legal:StandardPrivacyNoticeVersion` 2026-12-08. |

## 8. Saklama ve imha politikası için girdiler

| Kayıt | Süre (öneri) | Olay | Yöntem | Kodda |
|---|---|---|---|---|
| Müşteri kartı ve bağı | Son ziyaretten 3/5/10 yıl (salon seçer) | Son ziyaret | Anonimleştirme | ✅ `ApplyRetention` |
| Randevu, ödeme, prim satırları | Süresiz (anonim) | — | Anonim kayıtta kalır; müşteriye ait serbest metinler boşalır | ✅ katılımcılar (T-169) |
| Denetim kaydı IP ve istemci | 2 yıl | Kayıt anı | Alanların boşaltılması | ✅ |
| Bildirim gövdesi ve alıcı telefonu | 180 gün | Gönderim | Silme, sayaçlar kalır | ✅ `PurgeExpiredRecords` |
| Panel ve uygulama bildirimleri | 180 gün | Oluşturma | Silme | ✅ `PurgeExpiredRecords` |
| Pasif push cihazı | 30 gün | Son görülme | Silme | ✅ `PurgeExpiredRecords` |
| İşlenmiş entegrasyon olayı, sahte SMS günlüğü | 30 gün | İşlenme / gönderim | Silme | ✅ `PurgeExpiredRecords` |
| Yarım kalan içe aktarma satırları | Önizleme süresi | Süre dolumu | Silme | ✅ `PurgeExpiredRecords` |
| OTP, oturum jetonu, güvenilen cihaz | Süre dolumundan 30 gün sonra | Süre dolumu | Silme | ✅ `PurgeExpiredRecords` |
| Rıza ve aydınlatma kaydı | Rıza geri alındıktan veya ilişki bittikten sonra zamanaşımı süresince (hukukçu) | — | Silme | ❌ hukukçu (H-03); süre belirlenene kadar silinmez |
| Açılış duyurusu kaydı | 3 yıl | Onay | Silme | ✅ `PurgeExpiredRecords` |
| Fatura ve muhasebe kaydı | 5 yıl (VUK), ticari defter belgesi 10 yıl (TTK) | Hesap yılı sonu | Silme | ❌ (henüz fatura kesilmiyor, S-14) |
| Kapıda sıra bileti | 30 gün (karta bağlı değilse); karta bağlıysa kartla | Sıra günü | Silme / anonimleştirme | ✅ `PurgeExpiredRecords`, katılımcı |
| Dışa aktarma dosyası | 7 gün | Hazırlanma | Silme | ✅ |
| Arşivlenmiş marka verisi (salonun müşteri ve personel verisi, işletme bilgileri, işletme kullanıcı hesapları) | 90 gün (veri işleme eki; `ArchivedBrandDeletionDays`) | Arşiv | Anonimleştirme ve silme; tutarlar anonim kalır, fatura alanları VUK süresince | ✅ `PurgeArchivedBrandData` |
| Uygulama günlükleri | Öneri 6 ay | Kayıt | Döndürme | ❌ E6 |
| Veritabanı yedeği | 14 gün (WAL-G; nesne kilidi ve temizlik nedeniyle en çok yaklaşık 16 gün), yerel `pg_dump` 7 gün ([canli-ortam.md](../mimari/canli-ortam.md)) | Yedek anı | Süresi dolan yedek silinir; anonimleştirilen veri yedekte en fazla bu süre kalır. Silinen dosyanın eski sürümü dosya deposunda 7 gün kalır | ✅ plan (A1) |

Periyodik imha: imha yönetmeliğine göre en fazla 6 ayda bir; OMVILA'da işler günlük çalışır.

## 9. VERBİS değerlendirmesi

Kaynaklar 8 Aralık 2026'da okundu. **[R]** resmî kaynaktan doğrudan okundu, **[İ]** ikincil kaynaklarla teyit edildi (resmî metin açılamadı), **[?]** doğrulanamadı.

### 9.1 Kimler kaydolur
- Kişisel veri işleyen gerçek ve tüzel kişiler veri işlemeye başlamadan önce VERBİS'e kaydolur; Kurul objektif ölçütlerle istisna getirebilir (KVKK md. 16/2). [R] [mevzuat.gov.tr, 6698](https://www.mevzuat.gov.tr/mevzuatmetin/1.5.6698.pdf)
- Kayıt yükümlülüğü yalnız **veri sorumlusunundur**; veri işleyen sıfatıyla kayıt yoktur, kayıt cezası (md. 18/1-ç) da veri sorumlusuna uygulanır. [R] KVKK md. 16, 18
- Gerçek kişi de veri sorumlusu olabilir (md. 3/1-ı). [R] Tüzel kişiliği olmayan şahıs işletmesinde veri sorumlusu işletme sahibidir (çıkarım; aynı ifadeli Kurum metni bulunamadı). [?]

### 9.2 İstisna eşikleri (bugün geçerli)
Kurul'un 19.07.2018 tarihli ve 2018/87 sayılı kararı, 2023/1154 (bilanço eşiği 25 → 100 milyon TL) ve 04.09.2025 tarihli 2025/1572 sayılı kararlarla değişik hâliyle kayıttan istisna olanlar:
- yıllık çalışan sayısı **50'den az** ve yıllık mali bilanço toplamı **100 milyon TL'den az** olup **ana faaliyeti özel nitelikli kişisel veri işleme olmayan** gerçek veya tüzel kişiler;
- ana faaliyeti özel nitelikli veri işleme olup çalışan sayısı 10'dan, bilanço toplamı 10 milyon TL'den az olanlar. [R] [Kurum duyurusu, 12.01.2026](https://www.kvkk.gov.tr/Icerik/8577/kisisel-verileri-koruma-kurulunun-04-09-2025-tarihli-ve-2025-1572-sayili-kararinin-uygulama-esaslarina-iliskin-kamuoyu-duyurusu)

25.12.2025 tarihli ve 2025/2393 sayılı karar (aynı duyuru) [R]:
- **bilanço esasına göre defter tutanlarda** çalışan sayısı ve bilanço toplamı birlikte aranır;
- **bilanço esasına göre defter tutmayanlarda** (ör. işletme hesabı esası) yalnız çalışan sayısına bakılır.

Bilanço toplamı beyanname ekindeki bilançonun aktif veya pasif toplamıdır, ciro değildir ("Sorularla VERBİS Rehberi", aynı duyuruda anılıyor). [R] Eşik yeniden değerlemeyle kendiliğinden artmaz, yalnız Kurul kararıyla değişir. [İ]

Diğer istisnalar (OMVILA'ya uygulanmaz): noterler, avukatlar, mali müşavirler, dernek/vakıf/sendikalar, siyasi partiler (2018/32), gümrük müşavirleri (2018/68), arabulucular (2018/75), yalnız otomatik olmayan yolla işleyenler. [İ] Yurt dışında yerleşik veri sorumluları istisna değildir; Türkiye'de temsilciyle kaydolur. [İ]

### 9.3 OMVILA için sonuç
- OMVILA'nın ana faaliyeti özel nitelikli veri işleme değildir (sağlık verisi tutulmaz, ürün kuralı 4; müşteri fotoğrafı yok, S-28 açık). Çalışan sayısı 50'nin çok altında; şahıs işletmesi bilanço esasına geçse bile 100 milyon TL bilanço toplamı uzak.
- **Değerlendirme: bugün VERBİS'e kayıt zorunlu değil.** Salonların müşteri verisinde OMVILA veri işleyendir; bu kısım zaten kayda konu değildir.
- **Ürün sahibi kararı (8 Aralık 2026):** kaydolunmaz; envanter, saklama-imha politikası ve ihlal planı yine hazırlanır. Kayıt tetikleyicileri: çalışan sayısı 50'ye yaklaşırsa, bilanço esasında bilanço toplamı 100 milyon TL'ye yaklaşırsa, ana faaliyet özel nitelikli veriye kayarsa (ör. önce/sonra fotoğrafı, S-28). Sonradan yükümlü olan 30 gün içinde kaydolur (Sicil Yönetmeliği md. 8/2). [İ] Çalışan sayısı Muhtasar ve Prim Hizmet Beyannamesine göre, 12 ayın en az 7'sinde aşılmayla ölçülür (2025/2393 uygulaması). [İ]
- İstisna yalnız kaydı kaldırır; aydınlatma (md. 10), veri güvenliği ve ihlal bildirimi (md. 12), başvuru yanıtlama (md. 13) ve yurt dışı aktarım (md. 9) yükümlülükleri sürer. [R]
- Saklama ve imha politikası yönetmelik gereği yalnız sicile kayıt yükümlüsüne zorunludur (Silme, Yok Etme veya Anonim Hale Getirme Yönetmeliği md. 5); yükümlü olmayan, imha yükümlülüğü doğunca 3 ay içinde imha eder (md. 11/3); periyodik imha aralığı 6 ayı geçmez (md. 11/2). [R] [RG 28.10.2017, 30224](https://www.resmigazete.gov.tr/eskiler/2017/10/20171028-10.htm) Karar gereği politika yine yazılır (§ 8 girdi).

### 9.4 Kayıt gerekirse
- Başvuru e-Devlet'te "Yurtiçinde Yerleşik Gerçek ve Tüzel Kişilerin VERBİS'e Başvuru İşlemleri" ile; gerçek kişi kendini irtibat kişisi atayabilir (Türkiye'de yerleşik T.C. vatandaşı); KEP zorunlu değil, varsa bildirilir. [İ] Bugün fiziki form gerekip gerekmediği [?].
- Girilecek alanlar (md. 16/3): kimlik ve adres, işleme amaçları, kişi grupları ve veri kategorileri, alıcı grupları, yurt dışına aktarılacak veriler, md. 12 tedbirleri, azami saklama süresi. [R] Bu belgenin § 3, § 5, § 6 ve § 8'i bu alanlara karşılık gelir. Değişiklik 7 gün içinde bildirilir (Sicil Yönetmeliği md. 13/1). [İ]
- Yaptırım (md. 18/1-ç): kanunda 20.000–1.000.000 TL; 2026 için yeniden değerlemeyle 341.809–17.092.242 TL, 2027 için (%27,83) 436.934–21.849.012 TL. [İ] Resmî tablo: [Kurum duyurusu, 31.12.2025](https://www.kvkk.gov.tr/Icerik/8145/6698-sayili-kisisel-verilerin-korunmasi-kanunu-kapsaminda-idari-para-cezasi-tutarlari) (tutarlar ekteki tablodan ayrıca okunmadı).

### 9.5 VERBİS'ten bağımsız, açılıştan önce yapılacaklar
1. **Yurt dışı aktarım** (md. 9, 7499 ile değişik; Yurt Dışına Aktarım Yönetmeliği, RG 10.07.2024): Firebase (ABD), WhatsApp/Meta (ABD ve diğer ülkeler; H-07 K1: Meta'nın veri aktarım ekindeki SS-2, OMVILA bildirir), Zoho Mail (AB), Google Takvim (ABD) ve açılışa kadar Hostinger (Almanya) için Kurul'un standart sözleşmesi; imzadan sonra **5 iş günü** içinde Kurum'a bildirim (Standart Sözleşme Bildirim Modülü). Bildirmeme cezası veri işleyene de uygulanır (md. 18/1-d). [R]
2. **Veri işleme eki** (salon aboneliği): yazıldı ve yayına hazır (19.12.2026, [veri-isleme-eki-taslak.md](veri-isleme-eki-taslak.md), `/yasal/veri-isleme-eki/`): OMVILA veri işleyen, talimatla işleme, alt işleyen listesi ve ülkeleri (§ 5), ihlalde salona 48 saat, arşivden sonra 90 gün içinde silme. Silmeyi yapan iş yazıldı (`PurgeArchivedBrandData`, E5).
3. **Saklama ve imha politikası** (§ 8) ve **veri ihlali müdahale planı** (72 saat).
4. **İYS:** açılış duyurusu ticari iletidir ([aydinlatma-taslak.md](aydinlatma-taslak.md) "Metin dışı yükümlülükler" 2).
5. Bu envanteri hukukçuya götürmek (§ 10).

## 10. Hukukçuya götürülecek sorular

1. H-02: salon müşteri verisinde OMVILA'nın veri işleyen sıfatı ve müşteri uygulamasının küresel kimliğinde veri sorumlusu sıfatı birlikte kurulabilir mi?
2. Personel verisi (çalışma saati, izin, prim): salon sorumlu, OMVILA işleyen mi?
3. Veri işleme eki: alt işleyen listesi (barındırma, SMS, WhatsApp/Meta, FCM, e-posta, Google Takvim) ve yurt dışı aktarımda standart sözleşmeyi kim imzalar (OMVILA kendi alt işleyenleriyle mi, salon adına mı)?
4. H-03: rıza kayıtları, kullanım koşulları kabulü ve fatura kayıtları için azami saklama süreleri.
5. H-01 ve H-07 ürün sahibince hukukçusuz karara bağlandı (17.12.2026, KARAR-GUNLUGU § WhatsApp hukuk kararları). Doğrulanması gereken kabul edilen riskler: (a) salon müşteri verisinde OMVILA veri işleyenken Meta'nın ekindeki SS-2 yeterli mi, SS-3 mü gerekir? (b) WhatsApp LLC imzası olmadan, şartlara ekli standart sözleşme ve OMVILA'nın tek taraflı iyi niyet bildirimi md. 9 ve md. 18 riskini ne kadar azaltır; Meta imza vermezse başka bir güvence yolu var mı? (c) Telefon alanının yanındaki bilgi ve formu göndermek Meta'nın alıcı onayı politikasına yeter mi? (d) Elle eklenen müşteride bilgilendirmenin salona bırakılması yeterli mi? (e) Randevu, kapora ve doğrulama mesajlarının İYS dışı sayılması.
6. Değerlendirmelerin yayımı için ayrı açık rıza gerekir mi?
7. VERBİS: § 9'daki değerlendirme (kayıt zorunlu değil) ve kayıt tetikleyicileri.
8. İşletme kullanıcılarının (personel dahil) son 30 günlük oturum kaydının destek amacıyla platform panelinde gösterilmesi (O3; Dilim 12, T-185) meşru menfaate dayanabilir mi, aydınlatma metnine ek gerekir mi?
