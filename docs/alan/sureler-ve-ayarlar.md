# Süreler, ayarlar ve varsayılanlar

Bu belge, sistemi yöneten her sayının tek kaynağıdır. Kodda süre veya eşik sabit yazılmaz (`magic number` yasak). Değer ya bu tablodaki bir ayardan okunur ya da `PlatformDefaults` sınıfındaki adlandırılmış sabitten. O sabit de bu tabloya atıf yapar.

**Kapsam** sütunu değerin nerede durduğunu söyler. Daha dar kapsam geniş olanı ezer: `Service` > `Branch` > `Brand` > `Platform`.

"Onay" sütununda ✔ olan değerler ürün sahibinin onayını bekliyor (teslim notları "Yer tutucular ve açık kalanlar"). Varsayılan olarak kullanılır, değişirse yalnız bu tablo ve seed verisi değişir.

## Randevu kuralları ("Ayarlar → Randevu kuralları")

| Anahtar | Varsayılan | İzinli değerler | Kapsam | Ekran / not | Onay |
|---|---|---|---|---|---|
| `RequiresApproval` | `false` | bool | Brand, Service | "Randevular onayıma kesinleşsin". Hizmette `null` = marka ayarı | |
| `ApprovalTimeoutMinutes` | 120 | 30, 60, 120, 240 | Brand | "Yanıt süresi: 2 saat (önerilen)". Dolarsa otomatik iptal | |
| `AllowStaffSelection` | `true` | bool | Brand | "Müşteri personel seçebilsin" | |
| `AllowAnyStaffOption` | `true` | bool | Brand | "'Fark etmez' seçeneği" | |
| `CancellationCutoffHours` | 24 | 0–168 | Brand | "Ücretsiz iptal süresi". Müşteri bu süreden az kala iptal edemez | ✔ |
| `RescheduleCutoffHours` | 12 | 0–168 | Brand | "Erteleme süresi" | ✔ |
| `NoShowAfterMinutes` | 15 | 5–120 | Brand | "'Gelmedi' sayılma süresi" | |
| `MinNoticeMinutes` | 120 | 0–10080 | Brand, Service | "En az ön bildirim: 2 saat" | |
| `MaxAdvanceDays` | 60 | 1–365 | Brand, Service | "En ileri tarih: 60 gün" | |
| `SlotIntervalMinutes` | 15 | 5, 10, 15, 30, 60 (T-135) | Brand, Branch | "Randevu saat aralığı" | |
| `DefaultBranchTransferMinutes` | 30 | 0–240 | Brand (çift bazında `BranchTransferTime`) | "Şubeler arası geçiş süresi" | |
| `CheckInEarliestMinutes` | 60 | sabit | Platform | "Geldi" butonu en erken başlangıçtan 60 dk önce | |
| `UndoNoShowWindow` | aynı yerel gün | sabit | Platform | "Geldiyse geri al" | |
| `RecurringHorizonMonths` | 3 | sabit | Platform | Tekrarlayan randevuda somut üretilen ufuk | |
| `OvernightLatestEnd` | 06:00 | sabit | Platform | Gece yarısını aşan çalışma aralığının ertesi gün en geç bitişi (18:00–02:00 geçerli, 22:00–07:00 değil); `WeeklyHours.latestNextDayEnd` ile istemcilere gider (T-163) | |

## Kapora ("Ayarlar → Kapora ve IBAN")

| Anahtar | Varsayılan | İzinli değerler | Kapsam | Ekran / not | Onay |
|---|---|---|---|---|---|
| `DepositPolicy` | `RiskyCustomersOnly` | `None`, `RiskyCustomersOnly`, `Always` | Brand | "Kapora istenecek durumlar: Yalnızca riskli müşterilerde" | |
| `RiskyCustomerNoShowThreshold` | 2 | 1–10 | Brand | "Riskli müşteri tanımı: 2 kez gelmeyen" | |
| `TransferWindowMinutes` | 120 | 60, 120, 240 | Brand (`BrandBankAccount`) | "Havale süresi". Dolarsa otomatik iptal | ✔ |
| `TransferCodePrefix` | `OMV` | 2–5 büyük harf | Brand | "Açıklama kodu öneki" | |
| `Service.DepositMode` | `Inherit` | `Inherit`, `Always`, `Never` | Service | Hizmet ekle: "Kapora: Her zaman iste" | |
| `Service.DepositAmountMinor` / `DepositPercent` | — | XOR | Service | "Kapora türü: Tutar / Yüzde" | |

**Bir kalem için kapora çözümü:**

```
eğer aktif BrandBankAccount yok          → kapora yok
eğer randevu kanalı Online değil         → kapora yok (panelde salon "Kapora iste" demedikçe; aşağıda)
mode = Service.DepositMode
eğer mode == Never                       → kapora yok
eğer mode == Always                      → hizmetin tutarı/yüzdesi
eğer mode == Inherit:
    Brand.DepositPolicy == None          → kapora yok
    Brand.DepositPolicy == Always        → hizmetin tutarı/yüzdesi (tanımlı değilse kapora yok)
    Brand.DepositPolicy == RiskyCustomersOnly
        ve BrandCustomer.NoShowCount >= RiskyCustomerNoShowThreshold
                                         → hizmetin tutarı/yüzdesi (tanımlı değilse kapora yok)
paketten düşülen kalem                   → kapora yok
```

**Panelde "Kapora iste" (B4, `acik-sorular.md` T-161):** tutar salonun girdiğidir. Girilmezse kalem başına hizmetin tanımlı tutarı veya yüzdesi alınır (aktif hesap yoksa veya hizmet `Never` ise yok); marka politikası ve riskli müşteri kuralı aranmaz. Toplam 0 ise salon tutar girmelidir; tutar randevu toplamını aşamaz.

Yüzde kapora kuruşa yukarı yuvarlanmaz, **liraya** yuvarlanır (en yakın tam lira, `MidpointRounding.AwayFromZero`). Havale tutarı kuruşlu olmasın diye. Randevu kaporası kalem kaporalarının toplamıdır.

## Paketler ("Paketler")

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `Package.ValidityDays` | — | Package | "Geçerlilik": son kullanım günü = satış günü + gün (şubenin yerel takvimi); bu gün dahil kullanılır | |
| `PackageExpiringSoonDays` | 30 | Platform | "Süresi yaklaşan": 30 gün içinde biten Active paketler | |
| `PackageLowSessionThreshold` | 2 | Platform | Müşteri uygulaması Paketlerim "Az kaldı": kalan seans bu sayıyı geçmiyorsa (veya son kullanım `PackageExpiringSoonDays` içindeyse) (T-101) | |
| `ExpireCustomerPackages` | günlük | Platform | Son kullanım günü yerel takvimde geçen Active paket Expired olur (iş saatlik turda çalışır, idempotent; T-95) | |

## Tekrar randevu ("Müşteriler › Tekrar zamanı", C1)

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `RebookMinVisits` | 3 | Platform | Olağan aralık en az bu kadar tamamlanan ziyareti olan müşteride hesaplanır | |
| `RebookIntervalSampleSize` | 5 | Platform | Olağan aralık = son bu kadar ziyaret arasındaki gün farklarının ortancası (yukarı yuvarlanır) | |
| `RebookOverdueFactor` | 1,5 | Platform | Son ziyaretten geçen gün olağan aralığın bu katını aşınca ve yaklaşan randevu yoksa müşteri listeye girer | |
| `RebookCalledSnoozeDays` | 14 | Platform | "Arandı" işaretli müşteri bu kadar gün listede görünmez | |

## Sadakat kartı ("Ayarlar → Sadakat kartı", C6)

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `LoyaltyProgram.IsEnabled` | kapalı | Brand | Kapalıyken damga düşmez, hediye önerilmez, gösterim yok; damga ve haklar korunur | |
| `LoyaltyProgram.StampTarget` | 10 | Brand | Hedef: kaç tamamlanan randevuda bir hediye hakkı | |
| `LoyaltyProgram.RewardServiceId` | — | Brand | Hediye hizmet; hak doğduğu andaki hizmete bağlıdır | |
| `LoyaltyProgram.EligibleScope` | `AllServices` | Brand | `SelectedServices` ise randevuda hediye dışı seçili hizmetlerden biri olmalı | |
| `LoyaltyProgram.RewardValidityDays` | — (süresiz) | Brand | 90, 180 veya 365; son kullanma = doğduğu gün + gün (markanın saat dilimi) | |
| `LoyaltyStampTargetMin` / `Max` | 2 / 50 | Platform | Hedefin kabul edilen aralığı | |
| `ExpireLoyaltyRewards` | günlük | Platform | Son kullanma günü geçen `Available` hak `Expired` olur (idempotent) | |

## Hediye çeki ("Hediye çekleri", C4)

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `GiftVoucherMinAmountMinor` / `MaxAmountMinor` | 50 ₺ / 50.000 ₺ | Platform | Satış tutarının aralığı; tam lira | |
| `GiftVoucherValidityOptionsDays` | 180, 365, 730 | Platform | Satışta seçilen geçerlilik; son gün = satış günü + gün (satış şubesinin saat dilimi). Hukuk teyidi H-06 | |
| `GiftVoucherDefaultValidityDays` | 365 | Platform | Satış penceresinde önce seçili olan | |
| `GiftVoucherExpiringSoonDays` | 30 | Platform | "Süresi yaklaşan" bloğu | |
| `MaxGiftVoucherRedemptions` | 2 | Platform | Bir randevuda kullanılabilecek en çok çek | |
| `ExpireGiftVouchers` | günlük | Platform | Son günü geçen `Active` çek `Expired` olur (idempotent) | |

## Ürün satışı ve stok ("Kasa › Ürünler", C3)

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `Product.LowStockThreshold` | `ProductDefaultLowStockThreshold` | Ürün | Stok bu adede inince "Azaldı" | |
| `ProductDefaultLowStockThreshold` | 3 | Platform | "Ürün ekle" penceresinde önerilen eşik | |
| `ProductMaxLineQuantity` | 99 | Platform | Bir satış satırında en çok adet | |
| `ProductMaxMovementQuantity` | 9.999 | Platform | Bir stok girişinde veya çıkışında en çok adet | |

## Bekleme listesi ve kapıda sıra

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `WaitlistOfferHoldMinutes` | 15 | Platform | Boşalan saat 15 dk tutulur | |
| `WaitlistMorningEndHour` | 12 | Platform | "Sabah" 12:00'den önce başlayan saat (şube yerel) | T-90 |
| `WaitlistAfternoonEndHour` | 17 | Platform | "Öğleden sonra" 12:00–17:00, "Akşam" 17:00 ve sonrası | T-90 |
| `WalkInAverageServiceMinutes` | hizmet süresinden | — | "Tahmini bekleme ~35 dk" = öndekilerin kalan süreleri / müsait personel | |

## Bildirim ve iletişim ("Ayarlar → Bildirimler ve SMS")

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `ReminderOffsetsMinutes` | `[1440, 120]` | Brand | "Randevu hatırlatma zamanları: 1 gün önce, 2 saat önce" | ✔ |
| `ReviewInviteEnabled` | `true` | Brand | "Değerlendirme daveti" | |
| `WeeklySummaryEmailEnabled` | `true` | Brand | "Haftalık özet e-postası": her pazartesi geçen haftanın özeti işletme e-postasına (owner.weekly_summary). İşletme kapatabilir (ürün sahibi kararı 2026-12-01); diğer işletme e-postaları kapatılamaz (T-145) | |
| `CustomerWhatsAppEnabled` | `true` | Brand | "Müşteri mesajlarını WhatsApp ile gönder" (H-07 K3 ek, ürün sahibi kararı 2026-12-19). Kapalıyken markanın müşteri mesajları ve rezervasyon doğrulama kodu WhatsApp denenmeden SMS ile gider; yalnız SMS açıkken kapatılabilir (API `whatsAppEnabled`) | |
| `ReviewInviteDelayMinutes` | 120 | Platform | Randevu tamamlandıktan 2 saat sonra | ✔ |
| `QuietHoursLocal` | 22:00–08:00 | Platform (işletme kullanıcısı kendi tercihini değiştirebilir) | İşletme push'ları sessiz saatte gönderilmez. Müşteri hatırlatması sessiz saate denk gelirse 08:00'e kaydırılır. Doğrulama kodu ve kapora mesajı kaydırılmaz | ✔ |
| `DailySummaryLocalTime` | 20:00 | Platform | İşletme uygulaması "Gün sonu özeti · Her akşam 20:00" (şube yerel); kullanıcı yalnız açıp kapatır (varsayılan kapalı, NotificationPreference; T-105) | |
| `WeeklySummaryLocalTime` | Pazartesi 09:00 | Platform | owner.weekly_summary e-postası markanın saat diliminde pazartesi 09:00–10:00 arasında kuyruğa girer (`QueueWeeklySummaries`, `Notifications:QueueWeeklySummariesIntervalMinutes` 60); o saatte iş çalışmazsa o hafta atlanır (T-146) | |
| `UnansweredRequestDigestLocalTime` | 09:00 | Platform | owner.unanswered_requests e-postası markanın saat diliminde her gün 09:00–10:00 arasında dünün onay süresi dolan taleplerini listeler (`SendUnansweredRequestDigests`, `Scheduling:SendUnansweredRequestDigestsIntervalMinutes` 60); o saatte iş çalışmazsa o gün atlanır (T-147) | |
| `LowCreditThreshold` | 200 | Platform | "Bakiye 200'ün altına düşünce" bildirimi | |
| `SmsUsageWindowDays` | 30 | Platform | "Bu tempoyla ~18 gün yeter": son 30 günün net kontör tüketimi (düşüm − iade) ortalamasıyla; tüketim yoksa tahmin yok (T-71) | |
| `SmsMaxCharsSingleCredit` | 150 | Platform | Türkçe karakterle 1 kontör sınırı: tek mesaj 155 birim, sağlayıcının her mesaja eklediği BTK "Bxxx" kodu için 5 birim ayrılır (ürün sahibi kararı 8.12.2026, T-03). Kodda `GsmLength.SingleSmsLimit`. Şablon testleri bunu doğrular | |
| `PushTitleMaxChars` / `PushBodyMaxChars` | 40 / 90 | Platform | | |
| `NotificationMaxAttempts` | 5 | Platform | Üstel geri çekilme: 30 sn, 2 dk, 10 dk, 30 dk, 2 sa | |
| `WhatsAppStatusWindowHours` | 24 | Platform | WhatsApp mesajının teslim durumu gönderimden sonra bu süre boyunca sorgulanır (`PollWhatsAppDeliveries`, `Notifications:WhatsAppStatusIntervalSeconds` 20); süre dolunca durum bilinmiyor kalır (T-176) | |
| `OtpSmsAfterUndeliveredWhatsAppHours` | 24 | Platform | Doğrulama kodu WhatsApp'tan teslim edilemezse (`failed`) kişinin bu süre içinde istediği sonraki kod, SMS açıkken WhatsApp denenmeden SMS'ten gider; süre geçince yeniden WhatsApp denenir (`DispatchNotifications`; T-176 (10), T-177) | |
| `WhatsApp:Providers:verimor:MaxRequestsPerMinute` | 55 | Platform (appsettings, ortamdan değişir) | Verimor WhatsApp API'sine dakikada en çok istek; gönderim ve teslim sorgusu ortak (Verimor sınırı IP başına 60). Sınıra takılan mesaj SMS'e düşmez, deneme sayılmadan 1 dakika sonra yeniden denenir; doğrulama kodu SMS açıksa SMS'ten gider (`WhatsAppRequestBudget`, `DispatchNotifications`; T-177) | |
| `SmsStatusWindowHours` | 48 | Platform | Teslim raporunu sorguyla veren SMS sağlayıcısında (Mutlucell) teslim durumu gönderimden sonra bu süre boyunca sorgulanır (`PollSmsDeliveries`, `Notifications:SmsStatusIntervalSeconds` 900: Mutlucell en fazla 15 dakikada bir sorgu ister); Mutlucell kapalı telefonu 24 saat dener; süre dolunca durum bilinmiyor kalır (T-03) | |
| `DefaultSmsSender` | `OMVILA` | Platform | Salona özel ad onaylanana kadar | |

## Kimlik ve güvenlik

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `OtpLength` | 6 | Platform | "6 haneli kod" | |
| `OtpTtlSeconds` | 180 | Platform | | |
| `OtpResendCooldownSeconds` | 60 | Platform | "Kod gelmedi mi? 0:42 sonra tekrar gönderebilirsiniz" | |
| `OtpMaxAttempts` | 5 | Platform | Beşinci yanlışta kod geçersiz | |
| `OtpLockoutMinutes` | 5 | Platform | "5 dakika sonra yeni kod isteyebilirsiniz"; kilit telefon başına (o telefonun hiçbir kodu doğrulanmaz); SMS'i gitmeyen kodun kilidi yalnız aynı amaca | |
| `OtpMaxPerPhonePerHour` | 5 | Platform | Hız sınırı; yalnız SMS'i giden kodlar sayılır (amaçtan bağımsız). Ayrıca IP başına sınır (IPv6 /64 önekiyle) | |
| `OtpGlobalMaxPerHour` | 300 | Platform | Platform genelinde son 60 dakikada SMS'i giden en fazla kod (OMVILA'nın ödediği OTP SMS bütçesi; `Auth:Otp:GlobalMaxPerHour`). Dolunca yeni kod isteği telefon sınırıyla aynı 429 `rate_limited` + `retryAfterSeconds` alır; SMS'i gitmeyen kod sayılmaz ama o da aynı yanıtı alır. Ürün sahibi kararı 2026-12-07 (T-167) | ✔ |
| `OtpGlobalMaxPerDay` | 3000 | Platform | Aynı bütçe, son 24 saat (`Auth:Otp:GlobalMaxPerDay`; saatlikten küçük olamaz). T-167 | ✔ |
| `OtpGlobalAlertPercent` | 50 | Platform | Saatlik veya günlük bütçenin bu yüzdesine ulaşınca ve bütçe dolunca alarm: Critical günlük ve `OpsAlertEmail`'e e-posta; pencere ve düzey başına pencere süresinde bir kez (`Auth:Otp:GlobalAlertPercent`, 1–99). T-167 | ✔ |
| `AccessTokenLifetimeMinutes` | 15 | Platform | Tüm audience'lar | |
| `RefreshTokenLifetimeDays` | 30 (hatırla) / 1 (hatırlama) | Platform | Panel "Bu bilgisayarda 30 gün hatırla". Mobil uygulamalar her zaman 30 gün, kullanıldıkça uzar | |
| `PublicBookingTokenMinutes` | 30 | Platform | Rezervasyon sayfasında OTP sonrası jeton | |
| `TrustedDeviceDays` | 30 | Platform | Aynı tarayıcıdan tekrar randevuda kod sorulmaz | |
| `ImageMaxSourcePixels` | 25.000.000 | Platform | Yüklenen resmin (logo, personel ve galeri fotoğrafı) başlıktaki piksel alanı en fazla; aşan resim çözülmez, 400 `invalid_format` (`ImageProcessing:MaxSourcePixels`) | |
| `ImageMaxDecodedPixels` | 8.000.000 | Platform | Bellekte çözülen bitmap en fazla (≈32 MB). JPEG 1/8 adımlarla ölçekli çözülür (uzun kenar hedefin altına inmez); PNG ölçeklenmez, aşarsa 400 `too_large` (`ImageProcessing:MaxDecodedPixels`; A3 bulgu 17) | |
| `ImageMaxConcurrentDecodes` | 2 | Platform | API sürecinde aynı anda çözülen resim en fazla; fazlası sırada bekler (`ImageProcessing:MaxConcurrentDecodes`) | |
| `LaunchNotificationMaxPerIpPerHour` | 10 | Platform | Yakında yayında formu ("Haber al"), IP başına hız sınırı (T-153) | |
| `PublicMaxPerIpPerMinute` | 600 | Platform | Public yüzeyin (rezervasyon sayfası, müşteri bağlantıları, görseller) bütün uçlarına IP başına dakikalık genel sınır (`RateLimit:PublicMaxPerIpPerMinute`; IPv6 /64). Mobil operatörlerin ortak IP'si yüzünden cömert; aşımda 429 `rate_limited` + `Retry-After`. Kapsayıcı ağı (`RateLimit:ExemptNetworks`) sınıra girmez: rezervasyon sayfasının sunucu tarafı salon kartını oradan okur. A3 bulgu 14 | |
| `PublicAvailabilityMaxPerIpPerMinute` | 120 | Platform | Müsaitlik uçlarına (gün şeridi, saat ızgarası) IP başına dakikalık ek sınır (`RateLimit:PublicAvailabilityMaxPerIpPerMinute`); hesap pahalı olduğundan genelden dar. A3 bulgu 14 | |
| `AccessCodeValidityAfterEndDays` | 7 | Platform | SMS bağlantısı randevu bitişinden 7 gün sonra geçersiz | |
| `MaskCustomerPhoneFromStaff` | `true` | Brand | "Telefon numarasını personelden gizle". Personel arama/SMS butonuyla yine ulaşır | |
| `StaffCanCancelOwnAppointments` | `false` | Brand | Ayarlar → Roller "Personel kendi randevusunu iptal edebilir": yalnız kendi kalemi olan Onaylandı randevu (roller-yetkiler.md K*; T-162) | |
| `StaffCanMarkDeposit` | `false` | Brand | Ayarlar → Roller "Personel kapora işaretleyebilir": kendi randevusunda "Kapora geldi" ve "Hatırlat"; iade ve kaporasız onay yöneticide (T-162) | |

## KVKK ve saklama ("Ayarlar → KVKK ve veri")

| Anahtar | Varsayılan | Kapsam | Not | Onay |
|---|---|---|---|---|
| `TransactionRetentionYears` | 3 | Brand (izinli: 3, 5, 10) | "İşlem kayıtlarını saklama süresi". Süre dolunca müşteri bağı anonimleşir | ✔ hukuk |
| `DeletionRequestDueDays` | 30 | Platform | Silme talepleri 30 gün içinde tamamlanır | ✔ hukuk |
| `AuditLogRetentionYears` | 2 | Platform | "Kayıtlar 2 yıl saklanır" | ✔ hukuk |
| `OutboxRetentionDays` | 180 | Platform | Sonuçlanmış bildirimin alıcı telefonu, değerleri ve metni oluşturulmadan 180 gün sonra silinir; satır, durum ve kontör sayacı kalır (`PurgeExpiredRecords`, T-169) | ✔ hukuk |
| `NotificationInboxRetentionDays` | 180 | Platform | Panel bildirimleri (`in_app_notifications`) ve müşteri uygulaması bildirimleri (`customer_notifications`) silinir (T-169) | |
| `ExpiredCredentialRetentionDays` | 30 | Platform | OTP kodu, yenileme jetonu ve güvenilen cihaz süresi dolduktan 30 gün sonra silinir (T-169) | |
| `InactiveDeviceRetentionDays` | 30 | Platform | Pasifleşen push cihazı son görülmeden 30 gün sonra silinir (T-169) | |
| `LaunchNotificationRetentionYears` | 3 | Platform | Açılış duyurusu onay kaydı (adres, zaman, sürüm, IP) onaydan 3 yıl sonra silinir (T-154 (3), T-169) | ✔ aydınlatma metni |
| `ProcessedEventRetentionDays` | 30 | Platform | İşlenmiş entegrasyon olayları (`infra.outbox_events`, `processed_events`) 30 gün sonra silinir (T-169) | |
| `DevSmsLogRetentionDays` | 30 | Platform | Sahte SMS günlüğü (`infra.dev_sms_log`, yalnız test ortamları) 30 gün sonra silinir (T-169) | |
| `JobRunRetentionDays` | 7 | Platform | Periyodik iş çalışma kayıtları (`infra.job_runs`; kişisel veri yok) 7 gün sonra silinir; saniyede bir çalışan dağıtıcılar günde ~160 bin satır yazar, canlıda 9 günde 345 MB'a ulaştı (2026-12-19). Sorun incelemesi için son 7 gün yeter; işin sağlığı metrikten (`IsGecikti`) izlenir | |
| `WalkInTicketRetentionDays` | 30 | Platform | Müşteri kartına bağlanmamış kapıda sıra bileti (ad, telefon) sıra gününden 30 gün sonra silinir; karta bağlı bilet kartla anonimleşir (T-169) | |
| `Retention:PurgeIntervalMinutes` | 1440 | appsettings | `PurgeExpiredRecords` çalışma aralığı (günlük) | |
| `PrivacyNoticeVersion` | `2026-12-19` | Platform | OMVILA'nın kendi aydınlatma metni (salon sahibi kaydı; tanıtım sitesi `kvkk.json` ve panel `config.ts` ile aynı, `scripts/check_legal_versions.py`) | |
| `StandardPrivacyNoticeVersion` | `2026-12-29` | Platform / Brand | Salon adına "OMVILA standart aydınlatma metni" (`StandardPrivacyNotice`); salonun kendi metninde sürüm `salon-` + son güncelleme. 2026-12-08: Google Takvim (ABD) eklendi (T-169). 2026-12-17: Meta'nın konumu, kendi sorumluluğunda işlediği veriler ve aktarımın dayanağı (H-07 K4). 2026-12-19: WhatsApp yerine SMS seçeneği ve SMS'in yurt içinden gönderildiği (H-07 K3). 2026-12-29: metindeki "salon" "işletme" oldu (T-191 (6)) | |
| `TermsOfUseVersion` | `2026-12-24` | Platform | Kayıtta kabul edilen kullanım koşulları sürümü; zaman ve IP ile `terms_acceptances`'a yazılır. Tanıtım sitesindeki metnin (`web/tanitim/content/kullanim-kosullari.json`) sürümüyle aynı olmalı (`scripts/check_legal_versions.py`, T-156) | |
| `PrivacyNoticeMode` | `Standard` | Brand (`Standard`, `Custom`) | "Kendi metnimi kullan"; `Custom` iken salonun metni (`CustomPrivacyNoticeText`, en fazla 20.000 karakter) gösterilir (`manageUpdatePrivacySettings`) | |
| `DataExportLinkValidityDays` | 7 | Platform | "Tüm verileri dışa aktar" e-postasındaki indirme bağlantısının geçerliliği (T-116) | |

## Google Takvim (K7, T-121)

| Anahtar | Varsayılan | Not | Onay |
|---|---|---|---|
| `Integrations:Calendar:StateMinutes` | 10 | connect-url state geçerliliği (sözleşme) | |
| `Integrations:Calendar:SyncWindowDays` | 60 | Bugünden bu kadar gün sonrasına kadar randevular takvime yazılır (dünden itibaren) | |
| `Integrations:Calendar:SyncIntervalSeconds` | 300 | RefreshCalendarTokens ve SyncCalendarEvents aralığı (mimari.md: 5 dk) | |
| `Integrations:Calendar:RefreshAheadMinutes` | 10 | Erişim jetonu bu süre içinde dolacaksa yenilenir | |

## Abonelik ve platform ("Planlar ve fiyat → Ortak kurallar")

| Anahtar | Varsayılan | Not | Onay |
|---|---|---|---|
| `TrialDays` | 14 | Deneme süresi; kart gerekmez | |
| `PastDueGraceDays` | 7 | 7 gün hatırlatma, sonra salt okunur | |
| `ReadOnlyToCancelledDays` | 30 | Salt okunurdan 30 gün sonra iptal (durum-makinesi.md § 8 "ReadOnly → Cancelled: 30 gün"; `CancelledArchiveDays`'ten ayrı anahtar, T-118) | |
| `CancelledArchiveDays` | 30 | İptalden 30 gün sonra arşiv | |
| `ArchivedBrandDeletionDays` | 90 | Arşivden 90 gün sonra salonun müşteri ve personel verisi anonimleşir (`PurgeArchivedBrandData`, günlük; `Platform:ArchivedBrandDeletionDays`). Veri işleme eki "en geç 90 gün" taahhüt eder: değer 90'ı geçmez. Ürün sahibi kararları 2026-12-19: anonimleştirme, personel, işletme bilgileri (fatura alanları hariç) ve işletme kullanıcı hesapları dahil (kisisel-veri-envanteri.md § 7 E5) | ✔ |
| `TrialEndingNoticeDays` | 3 | owner.trial_ending e-postası deneme bitmeden 3 gün önce (bildirimler.md § E-posta) | |
| `PaymentNoticeMatchBusinessDays` | 1 | Havale bildirimi en geç bu kadar iş günü içinde eşleştirilir; salt okunur, fatura ve "havale bildiriminiz alındı" e-postalarında işletmeye söylenir (ürün sahibi kararı 2026-12-01, T-142; `Platform:PaymentNoticeMatchBusinessDays`) | ✔ |
| `ReadOnlyNoticeDays` | 1 | owner.subscription_read_only_soon e-postası salt okunura geçmeden bu kadar gün önce, gecikme dönemi başına bir kez (T-143) | |
| `ArchiveNoticeDays` | 7 | owner.subscription_archive_soon e-postası iptal edilen hesabın arşivinden bu kadar gün önce, bir kez (T-143) | |
| `VatRate` | 20 | Fatura KDV oranı, yüzde (`Platform:VatRatePercent`; ürün sahibi kararı 2026-12-02, S-14); tanımlı değilse fatura vergisi 0 yazılır (T-118) | ✔ |
| `TrialCredits` | 200 | Deneme hediyesi SMS (`Platform:TrialCredits`; ürün sahibi kararı 2026-12-02, S-14) | ✔ |
| `TrialCampaignMaxDays` | 90 | Deneme kampanyasında en uzun süre; en kısası `TrialDays` (`Platform:TrialCampaignMaxDays`, T-188) | |
| `TrialCampaignMaxCredits` | 5000 | Deneme kampanyasında en çok hediye SMS; en azı `TrialCredits` (`Platform:TrialCampaignMaxCredits`, T-188) | |
| `TrialOfferCacheSeconds` | 60 | `publicGetTrialOffer` yanıtı bu kadar önbelleklenir (`Platform:TrialOfferCacheSeconds`, T-188) | |
| `OpsAlertEmail` | boş | OMVILA ekibinin işletim alarmı adresi (`Platform:OpsAlertEmail`; ortamdan, depoda adres yok). Boşsa alarm yalnız günlükte. OTP SMS bütçesi alarmı (T-167) ve ekip bildirimleri (T-180) buraya gider | |
| `AdminPanelBaseUrl` | `https://admin.omvila.com.tr/` | Ekip e-postalarındaki platform paneli bağlantılarının kökü (`Platform:AdminPanelBaseUrl`; test ortamında `https://admin.test.omvila.com.tr/`). Boşsa e-postada buton yazılmaz. T-180 | |
| `StalledOnboardingDays` | 3 | Kaydının üzerinden bu kadar gün geçip hizmet veya çalışma saati eksik marka, o günün ekip e-postasında (`ops.stalled_onboarding`) bir kez listelenir (`Platform:StalledOnboardingDays`). T-180 | |
| `StalledOnboardingDigestHour` | 9 | Kurulumda takılanlar e-postası Europe/Istanbul'da bu saat ile bir sonraki saat arasında kuyruğa girer (`Platform:StalledOnboardingDigestHour`, 0–23; iş `QueueStalledOnboardingDigest`, `Platform:QueueStalledOnboardingDigestIntervalMinutes` 60); o saatte iş çalışmazsa o gün atlanır. T-180 | |
| `BrandAttention:InactiveDays` | 7 | Bu kadar gündür hiçbir kullanıcısı etkin olmayan marka "Giriş yok" işareti alır (`Platform:BrandAttention:*`; Dilim 12, T-185) | |
| `BrandAttention:AppointmentDropPercent` | 50 | Son 7 günün randevusu, önceki 4 haftanın haftalık ortalamasının bu yüzdesinden azsa "Randevu düştü" (T-185) | |
| `BrandAttention:AppointmentDropMinWeekly` | 5 | Haftalık ortalama bundan azsa "Randevu düştü" hesaplanmaz (T-185) | |
| `BrandAttention:FailedMessageMinCount` | 5 | Son 7 günde en az bu kadar başarısız mesaj varsa "Mesaj iletilemiyor" değerlendirilir; kontör yetersizliği sayılmaz (T-185) | |
| `BrandAttention:FailedMessagePercent` | 10 | Başarısızların denenen mesajlara oranı en az bu yüzdeyse "Mesaj iletilemiyor" (T-185) | |
| `Plan.*Price*`, `CreditPackage.PriceMinor` | KDV hariç, kuruş: Tekil (`solo`) 54900 / yıllık 549000; Salon (`salon`) 129000 / 1290000; Salon Plus (`salon_plus`) 249000 / 2490000. Kontör: 1.000 = 34900, 5.000 = 149000, 20.000 = 499000 | Veride (platform paneli "Planı düzenle"); kodda yok. Ürün sahibi kararı 2026-12-02, S-14; gerekçe [rakip araştırması](../fiyatlandirma/rakip-arastirmasi.md) | ✔ |
| `Plan.StaffLimit`, `IncludedBranchCount`, `ExtraBranchPriceMinor` | Tekil 1 personel / 1 şube; Salon 10 / 1; Salon Plus sınırsız / 2, ek şube 99000 (aylık, KDV hariç). Ek şube yalnız Salon Plus'ta | Veride; `IncludedSmsCredits` boş (aylık yükleme işi yok) | ✔ |
| `VatNote` | "KDV hariç" | Fiyat altında "aylık · KDV hariç" (`web/tanitim/content/pricing.json` `vatNote`); faturada %20 eklenir | ✔ |
| `OmvilaBankAccount` | `[OMVILA ŞİRKET UNVANI]`, `[OMVILA IBAN]` | Abonelik havalesinde gösterilir; yapılandırmadan okunur | ✔ |
| `ReviewPublicThreshold` | 5 | Rezervasyon sayfasında puan için en az 5 yayınlanmış değerlendirme | ✔ |
| `ReviewOverviewWindowDays` | 90 | Değerlendirmeler "Ortalama · son 90 gün" ve "En çok övülen" penceresi (T-89); işletme uygulaması Primim "Puan" da aynı pencere (personelin değerlendirmeleri, T-105) | |
| `BookingDomain` | `omvila.com.tr` | Rezervasyon sayfası ve SMS/WhatsApp bağlantıları (`/{slug}`, `/r`, `/b`, `/d`) çıplak alan adında, tanıtım sitesiyle aynı kökte: `Tenancy:BookingPageBaseUrl` = `https://omvila.com.tr/` (test ortamında `https://www.test.omvila.com.tr/`). Panel `salon.omvila.com.tr`. Tanıtım sitesinin yolları kenardaki Caddy'de sayılır, salon adı olamaz (`deploy/production/Caddyfile` § kok-yollari). Eski `r.` adresi köke yönlenir. Ürün sahibi kararı 2026-12-19; 2026-12-06'daki `r.` alt alan adı kararının yerine (KARAR-GUNLUGU) | ✔ |
| `GalleryMaxPhotos` | 10 | Salon galerisinde en fazla bu kadar fotoğraf (`PlatformDefaults.GalleryMaxPhotos`; ürün sahibi kararı 2026-12-06, T-165); fazlası 400 `errors.photo = [limit_reached]` | ✔ |
| `SlugRedirectDays` | 30 | Rezervasyon bağlantı adı değişince eski adres bu kadar gün yeni adrese yönlenir (alan-modeli.md § Brand, `BrandSlugHistory`) | |
| `AppVersions.Apps.{Customer,Business}.{iOS,Android}.MinimumVersion`, `RecommendedVersion` | `0.0.0` | Mobil sürüm kuralının varsayılanı (T-183; `Platform:AppVersions:Apps:…`): platform panelinde ilk kayıttan önce geçerlidir; `0.0.0` kimseyi engellemez. Kayıttan sonra değer veride (`platform.app_version_policies`) | |
| `AppVersions.Apps.….StoreUrl` | Play: `https://play.google.com/store/apps/details?id=com.omvila.app` / `…com.omvila.isletme`; App Store: mağaza araması | "App Store'da güncelle" / "Google Play'de güncelle" butonunun açtığı sayfa ve 426 yanıtının `meta.storeUrl`'i. App Store kimlikleri belli olunca `https://apps.apple.com/tr/app/id…` ile değişir (K4) | |
| `AppVersions.DeviceWindowDays` | 30 | "Önerilenin altında" ve "… cihaz güncellemeden uygulamayı kullanamayacak" sayımı son bu kadar günde görülen aktif cihazları sayar (`Device.LastSeenUtc`) | |
| `AppVersions.CacheSeconds` | 60 | 426 denetimi kuralları bellekte bu kadar tutar; `publicGetAppVersionPolicy` yanıtı da `Cache-Control: public, max-age` ile bu kadar önbelleklenir. Panelde kayıt aynı süreçte hemen geçerli olur | |

## Yer tutucu kuralı
Köşeli parantezli değerler kodda **sabit metin olarak geçmez**. Fiyat ve plan değerleri veritabanındaki `Plan` ve `CreditPackage` satırlarından, banka bilgileri ve alan adı yapılandırmadan (`appsettings` / ortam değişkeni) okunur. Seed verisi geliştirme ortamında yer tutucu metni gösterir. Böylece değer geldiğinde tek yerde değişir.
