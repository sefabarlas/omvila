# Sözlük: ekran adı ↔ kod adı

Kod tanımlayıcıları (sınıf, tablo, alan, API) **İngilizce**dir. Arayüz metni **Türkçe**dir. Bu tablo ikisini eşler. Yeni bir kavram çıkarsa önce buraya satır eklenir. Aynı kavram için ikinci bir kod adı uydurulmaz.

## Temel kavramlar

| Ekranda (TR) | Kodda (EN) | Not |
|---|---|---|
| İşletme / Marka | `Brand` | Salon tarafında "İşletme", platform panelinde "Marka" |
| Şube | `Branch` | |
| Galeri (salonun fotoğrafları) / galeri fotoğrafı | `Brand.Gallery` / `GalleryPhoto` | Rezervasyon sayfasında salon kartında şerit (T-165) |
| Personel | `Staff` | Uygulamaya giren kullanıcı `User`, ayrı kavram |
| Kullanıcı | `User` | |
| İşletme sahibi / Şube yöneticisi / Personel (rol) | `Owner` / `BranchManager` / `Staff` | |
| Müşteri (salonun) | `BrandCustomer` | Panel ve işletme uygulamasında |
| Müşteri (kişi, uygulama kullanıcısı) | `Customer` | Global |
| Hizmet | `Service` | |
| Kategori | `ServiceCategory` | |
| Aşama / Bekleme dilimi | `ServiceStage` (`StaffBusy = false`) | "Bekleme · müsait" şeridi |
| Tampon süre | `BufferBefore/AfterMinutes` | |
| Oda / cihaz | `Resource`, `ResourceType` | |
| Paket (tanım) | `Package` | |
| Müşteri paketi | `CustomerPackage` | "Fön paketi · 2/5 seans kaldı" |
| Seans | `PackageSessionUsage` | |
| Sadakat kartı (kural) | `LoyaltyProgram` | "Her 10 tamamlanan randevuda Fön hediye" (C6, [dilim-08](../dilimler/dilim-08-sadakat-karti.md)) |
| Damga | `LoyaltyStampEntry` | Tamamlanan randevu başına en çok bir; "7/10 damga" |
| Hediye hakkı | `LoyaltyReward` | "1 hediye hakkı · Fön"; kasada kalem 0 ₺ "Hediye" |
| Hediye çeki | `GiftVoucher` | Salonda satılan, kodlu, tutarlı ve son kullanma günlü ön ödeme; "7K4M-Q2PX · kalan 460 ₺" (C4, [dilim-09](../dilimler/dilim-09-hediye-ceki.md)). "Hediye hakkı" (sadakat) ile karıştırılmaz |
| Çek kullanımı | `GiftVoucherRedemption` | Tamamlamada çekten düşülen tutar; kasada "Hediye çeki" yöntemi |
| Ürün | `Product` | Salonun sattığı raf ürünü; "Onarıcı şampuan 250 ml · 420 ₺" (C3, [dilim-11](../dilimler/dilim-11-urun-satisi-stok.md)). Hizmet (`Service`) ile karıştırılmaz |
| Ürün markası | `Product.Manufacturer` | Üretici adı; kiracı markası (`Brand`) değildir |
| Stok | `ProductStockMovement` (Σ) | Şube başına adet; "Kadıköy · 4 adet · Azaldı" |
| Stok hareketi | `ProductStockMovement` | Giriş, Satış, İade, Salonda kullanıldı, Fire, Sayım düzeltmesi |
| Stok sayımı | `StockCount` | Rafta sayılan adetle sistemdekinin eşitlenmesi |
| Azaldı / Tükendi | türetilmiş | Stok ≤ azalma eşiği / stok ≤ 0 |
| Ürün satışı | `ProductSale` | Kasaya ürün kalemi; randevuyla veya randevusuz |
| Ürün iadesi | `ProductReturn` | Satılan ürünün geri alınması; stoka geri ekleme isteğe bağlı |
| Randevu | `Appointment` | |
| Randevu kalemi (hizmet satırı) | `AppointmentItem` | |
| Talep (onay bekleyen online randevu) | `Appointment` + `Status = PendingApproval` | "Talebiniz alındı" |
| Tekrarlayan randevu | `AppointmentSeries` | |
| Bekleme listesi | `WaitlistEntry` | |
| Bekleme teklifi / "Beklediğiniz saat boşaldı" | `WaitlistOffer` | |
| Kapıda sıra | `WalkInTicket` | |
| Kapora | `Deposit` (randevu alanları) | |
| Havale / EFT | `Transfer` (`PaymentMethod.Transfer`) | |
| Açıklama kodu (OMV-…) | `DepositTransferCode` | |
| Kapora hesabı (alıcı, banka, IBAN) | `BrandBankAccount` (API: `BankAccount`) | Ayarlar → Kapora ve IBAN |
| Kapora durumu | `DepositStatus`: `Awaiting`, `CustomerReported`, `Received`, `Refunded`, `Waived` | Kapora bekleniyor, Havale bildirildi, Alındı, Salon iade etti, Kaporasız onaylandı |
| Abonelik kodu (ABN-…) | `Subscription.TransferCode` | |
| Havale bildirimi | `PaymentNotice` | Platform onay kuyruğu |
| Kontör kodu (KNT-…) | `Subscription.CreditTransferCode` | Kontör havalesinin sabit açıklama kodu |
| Fatura (abonelik) | `SubscriptionInvoice` | `OMV-2026-000184`; bilgi amaçlı, e-Arşiv değil |
| Banka hareketi (OMVILA hesabı) | `PlatformBankTransaction` (API: `BankTransaction`) | "OMVILA hesabına gelen havaleler" |
| Kod tutuyor / Kontrol edin | `MatchVerdict.CodeMatches` / `CheckRequired` | Eşleşme adayı işareti |
| Hak edilen gelir | `earnedRevenue` | Tamamlanan randevular + kullanılan paket seansları |
| Tahsilat (rapor) | `collections` | Paket satışları ve kaporalar dahil |
| Doluluk | `weeklyOccupancy` | Dolu dakika / çalışma dakikası |
| Rol izinleri (matris) | `RoleMatrix` | Salt okunur |
| Tüm verileri dışa aktar | `BrandDataExport` | E-postayla CSV |
| Tahsilat / Ödeme (salonun kaydı) | `Payment` | |
| Kasa | `Payment` listesi + `CashDayClose` | |
| Günü kapat | `CashDayClose` | |
| Prim | `CommissionEntry` | |
| Değerlendirme | `Review` | |
| Kontör | `CreditTransaction` (bakiye) | 1 kontör = 1 SMS (≤155 karakter) |
| Gönderen adı (SMS başlığı) | `BrandSmsSender` | |
| Aydınlatma metni okundu | `ConsentType.PrivacyNoticeAcknowledged` | |
| Kampanya izni | `ConsentType.Marketing*` | |
| KVKK silme talebi | `DataDeletionRequest` | |
| Rezervasyon sayfası | `BookingPage` (web/rezervasyon) | `omvila.com.tr/{brandSlug}` |
| SMS bağlantısı (omvila.com.tr/r/…) | `AppointmentAccessCode` | |
| Plan | `Plan` | Tekil = `solo`, Salon = `salon`, Salon Plus = `salon_plus` |
| Deneme | `SubscriptionStatus.Trialing` | |
| Ödeme gecikti | `SubscriptionStatus.PastDue` | |
| Salt okunur | `SubscriptionStatus.ReadOnly` | |
| Askıya alma / Askıda | `BrandStatus.Suspended` (API: `suspension`) | Platformun markayı durdurması; salon tarafında "Hesabınız askıda". Salt okunur (`ReadOnly`) ödeme gecikmesidir, ayrı kavramdır (T-189) |
| Salona yazılan not / "OMVILA'nın notu" | `MessageToBrand` | Askıda sahibe görünür; iç neden (`reason`) yalnız platformda |
| Önceden bildirildi / Acil durum | `noticeGiven` (`true` / `false`) | Askıya alma penceresindeki "Bildirim" seçimi |
| Denetim kaydı | `AuditLog` | |
| Dikkat işareti (Markalar "Dikkat") | `AdminBrandAttention` | Platform panelinde türetilir, saklanmaz; nedenler `AdminBrandAttentionReason` (Dilim 12, T-185) |
| Onay kuyrukları | `PaymentNotice` + `BrandSmsSender` (Pending) | |
| Özel gün / Kapalı gün | `WorkingHoursOverride` | |
| İzin / tatil (personel) | `TimeOff` | |
| Uygulama sürüm kuralı (en düşük / önerilen sürüm) | `AppVersionPolicy` | Uygulama (`MobileApp`: `Customer` = OMVILA, `Business` = OMVILA İşletme) ve platform başına; en düşüğün altı "Güncelleme gerekli", önerilenin altı "Yeni sürüm hazır" (Platform, T-183) |
| Deneme kampanyası ("Kampanya") | `TrialCampaign` | Tarih aralığında kaydolan markaya standart denemenin yerine uygulanan süre ve hediye SMS; durumu `TrialCampaignStatus` türetilir: Planlandı `Planned`, Sürüyor `Active`, Bitti `Ended` (Platform, T-188). Müşteriye giden kampanya mesajıyla ilgisi yoktur |
| Açılış duyurusu kaydı ("Haber al") | `LaunchNotification` | Yakında yayında sayfasında bırakılan e-posta; markaya ait değil (Platform, T-153) |

## Randevu durumları

| Ekranda | `Status` / `displayStatus` | Token öneki |
|---|---|---|
| Onay bekliyor | `PendingApproval` | `durum-onay` |
| Kapora bekleniyor | `DepositPending` (yalnız displayStatus) | `durum-kapora` |
| Onaylandı | `Confirmed` | `durum-onaylandi` |
| Geldi | `CheckedIn` | `durum-geldi` |
| Tamamlandı | `Completed` | `durum-tamamlandi` |
| Gelmedi | `NoShow` | `durum-gelmedi` |
| İptal | `Cancelled` | `durum-iptal` |

## Eylemler (buton ↔ uç nokta)

| Buton | API |
|---|---|
| Randevu ekle / Randevu oluştur | `POST /manage/appointments` |
| Randevuyu oluştur (müşteri) | `POST /public/branches/{branchId}/appointments` |
| Onayla | `POST /manage/appointments/{id}/approve` |
| Reddet | `POST /manage/appointments/{id}/decline` |
| Kapora geldi | `POST /manage/appointments/{id}/deposit/mark-received` |
| Havaleyi yaptım, salona bildir | `POST /public/appointments/{code}/deposit/report` |
| Kaporasız onayla | `POST /manage/appointments/{id}/approve` (`waiveDeposit = true`) |
| Henüz gelmedi, hatırlat | `POST /manage/appointments/{id}/deposit/remind` |
| Salon iade etti | `POST /manage/appointments/{id}/deposit/refund` |
| Geldi | `POST /manage/appointments/{id}/check-in` |
| Geldiyse geri al | `POST /manage/appointments/{id}/undo-no-show` |
| Tamamla ve ödeme al | `POST /manage/appointments/{id}/complete` |
| Saati değiştir | `POST …/appointments/{id}/reschedule` |
| Randevuyu iptal et | `POST …/appointments/{id}/cancel` |
| Sıraya ekle / Randevuya çevir / Sıradan çıkar | `POST /manage/walk-in-tickets`, `POST …/{id}/start`, `POST …/{id}/leave` |
| Saat öner / Teklifi geri al (bekleme listesi) | `POST /manage/waitlist/{id}/offer` / `POST …/{id}/offer/withdraw` |
| Listeye ekle (panel) | `POST /manage/waitlist` |
| Listeden çık | `POST /public/waitlist/{code}/leave` |
| Günü kapat | `POST /manage/cash/close` |
| Hediye çeki sat / Çeki iptal et | `POST /manage/gift-vouchers` / `POST /manage/gift-vouchers/{id}/cancel` |
| Ürün ekle / Arşivle | `POST /manage/products` / `PATCH /manage/products/{id}` (`isActive: false`) |
| Stok girişi / Stoktan düş | `POST /manage/products/{id}/stock-movements` |
| Sayımı kaydet | `POST /manage/stock-counts` |
| Ürün sat / Ürün iadesi | `POST /manage/product-sales` / `POST /manage/product-sales/{id}/returns` |
| Damgayı düzelt (sadakat) | `POST /manage/customers/{id}/loyalty-card/adjustments` |
| Paket oluştur / Müşteriye paket sat | `POST /manage/packages` / `POST /manage/customers/{id}/packages` |
| Yanıtla (değerlendirme) | `POST /manage/reviews/{id}/reply` |
| Kayıtları birleştir | `POST /manage/customers/{id}/merge` |
| İçe aktar / Dışa aktar | `POST /manage/customers/imports` + `…/imports/{id}/commit` / `GET /manage/customers/export` |
| Kalıcı olarak anonimleştir (KVKK silme talebi) | `POST /manage/customers/{id}/deletion` |
| Listeye katıl | `POST /public/branches/{branchId}/waitlist` |
| Randevuyu al / Bu saat olmaz (teklif) | `POST /public/waitlist-offers/{code}/accept` / `decline` |
| Kod gönder / Giriş (müşteri uygulaması) | `POST /me/auth/otp/request` / `…/otp/verify` |
| Çıkış yap (müşteri uygulaması) | `POST /me/auth/logout` |
| Kaydet (Profil bilgilerim) | `PATCH /me/profile` |
| QR kodu okut / Bağlantıyı yapıştır | `POST /me/brands` |
| Randevuyu iptal et / Saati değiştir (müşteri uygulaması) | `POST /me/appointments/{id}/cancel` / `…/{id}/reschedule` |
| Havaleyi yaptım, salona bildir (müşteri uygulaması) | `POST /me/appointments/{id}/deposit/report` |
| Aynısını tekrar al | `GET /me/appointments?scope=Past&limit=1` → rezervasyon akışı (`publicSearchDays`, `publicCreateAppointment`, `meBearer`) |
| Değerlendir / Gönder (müşteri uygulaması) | `POST /me/reviews` |
| Kampanya izni anahtarı (İzinlerim) | `PUT /me/consents` |
| SMS koduyla onayla ve sil | `POST /me/account/deletion/otp` → `POST /me/account/deletion` |
| Ara / SMS (maskeli numara, işletme uygulaması) | `POST /manage/customers/{id}/reveal-phone` |
| Havaleyi bildir (abonelik, kontör) | `POST /manage/subscription/payment-notices` |
| Kontör satın al (paket seç) | `POST /manage/credits/purchase` |
| PDF (fatura) | `GET /manage/subscription/invoices/{id}/pdf` |
| Düzenle (Roller ve yetkiler) / Kullanıcı ekle | `PATCH /manage/users/{userId}` / `POST /manage/staff` (davet) |
| Dışa aktarma iste (KVKK ve veri) | `POST /manage/brand/data-exports` |
| Seçili hareketle eşleştir / Eşleştir (platform) | `POST /admin/payment-notices/{id}/match` |
| Bulunamadı, markaya yaz (platform) | `POST /admin/payment-notices/{id}/not-found` |
| Onayla / Reddet (SMS başlığı, platform) | `POST /admin/sms-senders/{id}/approve` / `reject` |
| Kontör ekle / Planı değiştir (platform) | `POST /admin/brands/{id}/credits` / `…/{id}/plan` |

## Müşteri listesi filtreleri (tanımlar)

| Filtre | Kural |
|---|---|
| Düzenli | Son 180 günde ≥ 3 tamamlanan randevu |
| Yeni | İlk ziyaret son 30 günde **veya** hiç tamamlanan randevusu yok |
| Paketi olan | En az bir `Active` ve kalan seansı olan paket ("Paketli" etiketiyle aynı, T-137) |
| Gelmeme riski | `NoShowCount >= RiskyCustomerNoShowThreshold` |
| Tekrar zamanı | Olağan aralık (son 5 ziyaret aralığının ortancası, en az 3 ziyaret) × 1,5 geçti, yaklaşan randevu yok, son 14 günde "Arandı" yok (C1, [dilim-07](../dilimler/dilim-07-tekrar-randevu.md)) |
| 60+ gündür gelmeyen | `LastVisitOn < bugün − 60` ve yaklaşan randevu yok |
| "Ortalama aralık 34 gün" | Son 10 tamamlanan ziyaret arasındaki gün farklarının ortalaması |

## Biçimler (arayüz)
Tarih "Salı, 25 Kasım"; dar alanda "25 Kas Sal"; sayısal `25.11.2026`. Saat `14:30` (24 saat). Süre `45 dk`, `1 sa 30 dk`. Tutar `1.250 ₺`, `85,50 ₺`. Telefon `0532 123 45 67`. Ayrıntı: `docs/urun/urun-kurallari.md`.
