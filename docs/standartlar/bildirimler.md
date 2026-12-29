# Bildirimler: olay kataloğu ve kurallar

Kaynak: `design/ekranlar/bildirim-dagitim/` (SMS şablonları `Main.png`, push `PushKatalog.png`, WhatsApp `WhatsAppKatalog.png`, e-posta `Eposta*.png`). Metinler oradaki gibidir. Değiştirmek ürün kararıdır.

## Genel kurallar
- **Outbox:** her bildirim iş transaction'ında `notification_outbox` satırı olarak yazılır (ADR-0005). Kodda doğrudan SMS veya push gönderilmez.
- **Kanal planı:** müşteri için uygulaması (aktif `Device`) varsa `[Push, WhatsApp, Sms]`, yoksa `[WhatsApp, Sms]`; olayın WhatsApp şablonu yoksa WhatsApp adımı atlanır. Push başarısız olursa veya 2 dk içinde teslim raporu gelmezse sıradaki kanala düşer; WhatsApp `failed` olursa SMS gider (geri düşme süresi T-176). **Doğrulama kodunda ve kapora mesajlarında push denenmez:** `[WhatsApp, Sms]` (12 ve 14 Aralık 2026 kararları). **Değerlendirme daveti yalnız push'tur:** `[Push]`; SMS ve WhatsApp açık olsa da denenmez, müşterinin uygulama hesabı yoksa satır yazılmaz, cihaz yoksa `Skipped`/`no_device` (ürün sahibi kararı, 15 Aralık 2026). **SMS kapatılabilir** (`Sms:Provider` boş; canlıya bu hâlde çıkılacaktı, canlıda 15 Aralık 2026'dan beri Mutlucell ile açık): kapalıyken `Sms` adımı gönderimde atlanır, WhatsApp'ın geçici hatası geri çekilmeyle yeniden denenir, yalnız SMS'i olan mesaj (`walkin.almost_turn`, `staff.invite`, elle gönderilen hatırlatma ve bağlantı) `Skipped`/`sms_disabled` olur; başlık onaylanınca ayar açılır, bekleyen mesajlar da SMS'e düşebilir (T-177). SMS açıkken WhatsApp gönderemezse aynı çalışmada SMS denenir. **Doğrulama kodu** WhatsApp'tan teslim edilemezse (`failed`) SMS'e düşmez, kişi yeni kod ister; SMS açıkken o kişinin 24 saat içindeki sonraki kodu WhatsApp denenmeden SMS'ten gider (`OtpSmsAfterUndeliveredWhatsAppHours`, T-177).
- **İşlem / kampanya:** randevu mesajları `Transactional`'dır; rıza istemez, kapatılamaz. `Marketing` göndermeden önce rıza + İYS kontrolü zorunlu (v1'de kampanya gönderimi yok; altyapı hazır).
- **Sessiz saatler (22:00–08:00, şube yerel):** işletme push'ları ertelenir. Müşteri hatırlatması sessiz saate denk gelirse 08:00'e kaydırılır. Kod, kapora ve bekleme teklifi kaydırılmaz.
- **SMS:** salon adıyla ve iki noktayla başlar. Tek bağlantı. Türkçe karakter setiyle (GSM 03.38 Türkçe tekli kaydırma tablosu) **≤ 150 karakter = 1 kontör**. Neden 155 değil: BTK kuralı gereği sağlayıcı her mesajın sonuna kendi "Bxxx" kodunu (ör. B038, B186) ekler; bu yaklaşık 5 birim tutar ve Türkçe başlıklı tek mesajın 155 birimlik kapasitesinden düşer (ürün sahibi kararı 8.12.2026, T-03). Birleştirilmiş mesajda parça başına 149 birim, ek son parçaya sayılır. Tutar "150 TL" yazılır (₺ işareti SMS'te değil). Tarih "Sal 25 Kas 14:30". Her şablonun en uzun değişken değerleriyle 150'yi geçmediği testle doğrulanır.
- **Push:** başlık ≤ 40, metin ≤ 90 karakter. Kilit ekranında müşteri adı "Ad S." biçiminde (soyadın baş harfi). Sağlık veya not içeriği yazılmaz.
- **Gönderen:** SMS'te salonun onaylı başlığı (`BrandSmsSender`), yoksa `OMVILA`. Giriş kodu her zaman `OMVILA`. E-postada müşteriye "Kuaför Defne <bildirim@omvila.com.tr>" (ekranda "OMVILA, Kuaför Defne adına"), işletmeye "OMVILA".
- **WhatsApp:** OMVILA'nın tek hesabından, Meta onaylı hizmet (utility) şablonuyla gider (§ WhatsApp şablonları); görünen ad OMVILA, salon adı metindedir. Serbest metin, pazarlama şablonu ve sohbet yoktur. Uzunluk sınırı SMS gibi değildir; ücret mesaj başınadır. Sağlayıcı Verimor (`wapi.verimor.com.tr`); şablon adı ve dili koddaki eşlemeyle birebir aynıdır.
- **Kontör:** WhatsApp mesajı da bir kontör düşer, teslim edilmezse iade edilir (varsayım, T-176). SMS gönderimi öncesi bakiye düşülür (`CreditTransaction.Consume`). Yetersizse SMS `Skipped`, push denenir, salona "Kontör az" uyarısı. Doğrulama kodları (OTP) salon kontöründen değil, OMVILA'dan karşılanır.
- **Bağlantılar:** kişiye özel ve sürelidir, giriş istemez. `omvila.com.tr/r/{code}` randevu, `omvila.com.tr/b/{code}` bekleme teklifi, `omvila.com.tr/d/{code}` değerlendirme, `omvila.com.tr/{slug}` rezervasyon sayfası. Kodlar `AppointmentAccessCode` tablosundan gelir.
- **İptal:** randevu iptal olunca o randevuya ait bekleyen hatırlatma ve değerlendirme satırları `Cancelled` yapılır. Saat değişince hatırlatmalar yeniden planlanır.
- **Müşteriye bildir anahtarı:** panelde "Müşteriye SMS gönder / Müşteriye bildir" kapalıysa ilgili müşteri bildirimi hiç yazılmaz.

## Müşteri olayları

| EventCode | Tetikleyici | Kanal | SMS metni (şablon) | Push başlık / metin |
|---|---|---|---|---|
| `otp.code` | OTP isteği | WhatsApp → SMS (OMVILA) | `OMVILA giriş kodunuz: {kod}. Bu kodu kimseyle paylaşmayın.` | — |
| `appointment.confirmed` | Online oluşturma (onaysız) veya panel oluşturma (bildir açık) | Push → SMS | `{salon}: {tarih} {saat} {hizmet} ({personel}) randevunuz onaylandı. Değişiklik/iptal: {bağlantı}` | Randevunuz onaylandı / `{salon} · {tarih} {saat}. Görüşmek üzere.` |
| `appointment.requested` | Online oluşturma, onay gerekli | Push → SMS | `{salon}: Talebiniz alındı. {tarih} {saat} için işletme onaylayınca haber vereceğiz. {bağlantı}` | Talebiniz alındı / `İşletme onaylayınca haber vereceğiz.` |
| `appointment.approved` | A2 | Push → SMS | `{salon} talebinizi onayladı: {tarih} {saat}, {hizmet}. Görüşmek üzere! {bağlantı}` ² | Randevunuz onaylandı / `{salon} · {tarih} {saat}. Görüşmek üzere.` |
| `appointment.approval_expired` | A5 (kapora yok) | Push → SMS | `{salon}, {tarih} {saat} talebinizi zamanında yanıtlayamadı, talep iptal edildi. Başka bir saat seçin: {rezervasyon bağlantısı}` | Talebiniz iptal edildi / `{salon}, {tarih} {saat} talebinizi zamanında yanıtlayamadı.` (dokununca rezervasyon akışı) |
| `appointment.declined` | A4 | Push → SMS | `appointment.approval_expired` ile aynı dil ("iptal edildi"); "reddedildi" yazılmaz: `{salon}, {tarih} {saat} talebinizi onaylayamadı, talep iptal edildi. Başka bir saat seçin: {rezervasyon bağlantısı}` | Talebiniz iptal edildi / `{salon}, {tarih} {saat} talebinizi onaylayamadı.` (dokununca rezervasyon akışı) |
| `deposit.awaiting` | Kaporalı randevu oluşunca (online veya panelde "Kapora iste"; panelde "Müşteriye SMS gönder"den bağımsız) | **SMS** | `{salon}: {tarih} {saat} için {tutar} TL kaporayı {süre} içinde gönderin. IBAN {iban}, {alıcı}, açıklama {kod}` (133 kr) | — |
| `deposit.received` | A3 | **SMS** | `{salon}: {tutar} TL kaporanız alındı, {tarih} {saat} randevunuz kesinleşti. {bağlantı}` | Kaporanız alındı / … |
| `deposit.not_received` | A5 (kapora vardı) | **SMS** | `{salon}: {tutar} TL kapora {süre} içinde gelmediği için {tarih} {saat} randevunuz iptal edildi. Havale yaptıysanız bizi arayın.` | — |
| `appointment.reminder` | `ReminderOffsetsMinutes` (1440) | Push → SMS | `Hatırlatma: Yarın {saat}'da {salon}'te randevunuz var. Değişiklik için: {bağlantı}` | Hatırlatma / `Yarın {saat} {salon}.` |
| `appointment.reminder` | (120) | Push → SMS | `Bugün {saat}'da {salon}'te görüşmek üzere. Yol tarifi: {bağlantı}` | Bugün {saat} {salon} / `Görüşmek üzere. Yol tarifi için dokunun.` |
| `appointment.rescheduled` | A14 (salon veya müşteri) | Push → SMS | `{salon}: Randevunuz {yeni tarih} {saat} olarak güncellendi. Detay: {bağlantı}` | Randevu saatiniz değişti / `{salon} · {tarih} {saat}. Ayrıntı için dokunun.` (yeni tarih ve saat) |
| `appointment.cancelled_by_salon` | A7 | Push → SMS | `{salon}, {tarih} {saat} randevunuzu iptal etti.` + kapora alınmışsa ` Kapora iadesi için işletme sizinle iletişime geçecek.` + ` {rezervasyon bağlantısı}` | Randevunuz iptal edildi / `{salon}, {tarih} {saat} randevunuzu iptal etti.`; kapora alınmışsa `{salon} · {tarih} {saat}. Kapora iadesi için sizi arayacak.` |
| `waitlist.offer` | Teklif oluştu | Push → SMS | `{salon}: Beklediğiniz {tarih} {saat} boşaldı. 15 dk içinde onaylarsanız sizin: {b bağlantısı}` | Beklediğiniz saat boşaldı / `{salon} · {tarih} {saat} · 15 dk.` |
| `walkin.almost_turn` | Önünde 1 kişi kalınca (telefon verildiyse) | SMS (kapalıyken gönderilmez, T-177) | `{salon}: Sıranız yaklaştı, önünüzde 1 kişi var. İşletmeye yakın olun.` ¹ | — |
| `review.invite` | Completed + 2 saat | Yalnız push (SMS ve WhatsApp'a düşmez; 15 Aralık 2026) | `{salon}'teki randevunuz nasıldı? 10 saniyenizi alır: {d bağlantısı}` | Nasıldı? / `{salon}'teki randevunuzu değerlendirin.` |
| `appointment.confirmed.email` | Onay (doğrudan onay veya salonun talep onayı; "Müşteriye bildir" açık, seride ilk randevu; e-posta adresi varsa) | E-posta (salon adına) | Bkz. `EpostaOnay.png`; konu `Randevunuz onaylandı · {tarih} {saat}` (T-149) | |
| `appointment.requested.email` | Online talep, onay gerekli (e-posta adresi varsa) | E-posta (salon adına) | Konu `Talebiniz alındı · {tarih} {saat}`; kapora bekleniyorsa tutar, havale bilgisi SMS'te (brif D1, T-149) | |
| `appointment.reminder.email` | Bir gün önceki hatırlatmayla ("Yarın") aynı anda, onaylı randevuda, e-posta adresi varsa; bildirim kuyruğundan (kanal `Email`), iptal ve saat değişikliğinde hatırlatmalarla birlikte düşer/yeniden planlanır | E-posta (salon adına) | Konu `Randevunuz yarın · {tarih} {saat}`; butonlar `Yol tarifi`, `Randevuyu görüntüle` (brif D4, T-150) | |
| `customer.account_deleted.email` | Müşteri uygulamadan hesabını silince, silinmeden önceki e-postasına, bir kez | E-posta (OMVILA) | Konu `OMVILA hesabınız silindi`; silinenler, anonimleştirilen salon kartları, iptal edilen randevular, saklama notu (brif D5, T-150) | |
| `appointment.rescheduled.email` | A14, "Müşteriye bildir" açık (e-posta adresi varsa) | E-posta (salon adına) | Konu `Randevunuzun saati değişti · {yeni tarih} {saat}`; eski saat satırı (brif D2, T-149) | |
| `appointment.cancelled.email` | A7 (bildir açık), A4, A5 (onay süresi; kapora gelmedi hariç) (e-posta adresi varsa) | E-posta (salon adına) | Konu `Randevunuz iptal edildi · {tarih} {saat}`; "reddedildi" yazılmaz; kapora alınmışsa iade notu; buton `Başka bir saat seç` (brif D3, T-149) | |

¹ Tasarımdaki metinde "Lütfen işletmeye yakın olun." yazıyor. Ses-tonu kuralı "lütfen" kullanılmasını yasakladığı için "İşletmeye yakın olun." kullanılır. Tasarım düzeltilmeli (`docs/acik-sorular.md`).

² `appointment.approved` kodda ünlemsiz yazılır ("Görüşmek üzere."). `appointment.declined` ve `appointment.approval_expired` 150 birimi aşınca kısa metin gider: `{salon}, {tarih} {saat} talebiniz iptal edildi. Başka bir saat seçin: {rezervasyon bağlantısı}` (`docs/acik-sorular.md` T-65).

Türkçe ek uyumu (`'da/'de`, `'te/'ta`) şablon motorunda `{salon|bulunma}` gibi yardımcılarla yapılır. Salon adının son hecesine göre ek seçilir; sabit "'te" yazılmaz.

## WhatsApp şablonları

Meta'ya Verimor panelinden (WhatsApp › Şablonlar) gönderilir; 11 şablonun hepsi onaylı, dil `tr`, kategori Hizmet (16.12.2026'da Verimor panelinde görüldü). Bağlantı içeren 10 şablon 19.12.2026'da `https://omvila.com.tr/…` metniyle yeniden gönderildi, 20.12.2026'da onaylandı. Hepsi kategori **Utility**, dil **tr**, alt bilgi `Bu mesaj işletme adına OMVILA ile gönderilmiştir.` Meta kuralı gereği gövde değişkenle başlamaz veya bitmez (bağlantıyla biten gövde de değişkenle biter, ardına metin satırı gelir), değişkenler sırayla `{{1}}`, `{{2}}`… yazılır ve her biri bir kez geçer. Bağlantıların adres kısmı sabittir, yalnız kod değişkendir (Verimor API'si düğmeye değişken göndermez). Tarih biçimi SMS ile aynıdır ("Sal 25 Kas 14:30", "Yarın 14:30"); tutar "150 TL". Satırlar `\n` ile ayrılır. Metinler tasarım tuvalindedir (`design/ekranlar/bildirim-dagitim/WhatsAppKatalog.png`, T-176); değişiklik önce orada ve Meta'da yapılır, sonra bu tabloya ve koda geçer.

| Şablon | EventCode | Değişkenler | Gövde |
|---|---|---|---|
| `randevu_onaylandi` | `appointment.confirmed`, `appointment.approved` | salon, tarih saat, hizmet (personel), randevu kodu | `Randevunuz onaylandı.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Hizmet: {{3}}` · `Değişiklik ve iptal: https://omvila.com.tr/r/{{4}}` · `Görüşmek üzere.` |
| `randevu_talebi_alindi` | `appointment.requested` | salon, tarih saat, randevu kodu | `Randevu talebiniz alındı.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Talebinizin durumu: https://omvila.com.tr/r/{{3}}` · `İşletme onaylayınca size haber vereceğiz.` |
| `randevu_hatirlatma` | `appointment.reminder` (1440, 120; elle gönderilen hatırlatma SMS'te kalır) | salon, tarih saat ("Yarın 14:30"), randevu kodu | `Randevu hatırlatması.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Ayrıntı, yol tarifi ve değişiklik: https://omvila.com.tr/r/{{3}}` · `Görüşmek üzere.` |
| `randevu_saati_degisti` | `appointment.rescheduled` | salon, yeni tarih saat, randevu kodu | `Randevunuzun saati değişti.` · `İşletme: {{1}}` · `Yeni tarih: {{2}}` · `Ayrıntı: https://omvila.com.tr/r/{{3}}` · `Yeni saat size uymuyorsa bu bağlantıdan değiştirebilir veya iptal edebilirsiniz.` |
| `randevu_iptal_edildi` | `appointment.cancelled_by_salon` (kapora alınmamış) | salon, tarih saat, salon slug | `İşletme randevunuzu iptal etti.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Başka bir saat seçmek için: https://omvila.com.tr/{{3}}` · `Sorunuz varsa işletmeyle iletişime geçin.` |
| `randevu_iptal_kapora_iadesi` | `appointment.cancelled_by_salon` (kapora alınmış) | salon, tarih saat, salon slug | `İşletme randevunuzu iptal etti.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Başka bir saat seçmek için: https://omvila.com.tr/{{3}}` · `Kaporanızın iadesi için işletme sizinle iletişime geçecek.` |
| `talep_iptal` | `appointment.declined`, `appointment.approval_expired` | salon, tarih saat, salon slug | `Randevu talebiniz iptal edildi.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Başka bir saat seçmek için: https://omvila.com.tr/{{3}}` · `Uygun bir saatte sizi bekleriz.` ("reddedildi" yazılmaz, neden yazılmaz) |
| `bekleme_yer_acildi` | `waitlist.offer` | salon, tarih saat, teklif süresi (dk, ayardan), teklif kodu | `Bekleme listesindeki talebiniz için yer açıldı.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Randevuyu {{3}} dakika içinde bu bağlantıdan onaylayabilirsiniz: https://omvila.com.tr/b/{{4}}` · `Süre dolarsa talebiniz bekleme listesinde kalır.` (ilk metin `bekleme_teklifi` Meta'ca Pazarlama sayıldı; "boşaldı… sizin", "teklif" dili kullanılmaz) |
| `kapora_bekleniyor` | `deposit.awaiting` | salon, tarih saat, tutar, süre ("2 saat"), IBAN, alıcı, açıklama kodu, randevu kodu | `Randevunuz için kapora bekleniyor.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Tutar: {{3}} TL` · `Gönderim süresi: {{4}}` · `IBAN: {{5}}` · `Alıcı: {{6}}` · `Açıklama: {{7}}` · `Havaleyi yaptıysanız buradan bildirin: https://omvila.com.tr/r/{{8}}` · `Kapora işletmenin hesabına gider; işletme onaylayınca randevunuz kesinleşir.` |
| `kapora_alindi` | `deposit.received` | salon, tarih saat, tutar, randevu kodu | `Kaporanız alındı, randevunuz kesinleşti.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `Tutar: {{3}} TL` · `Ayrıntı: https://omvila.com.tr/r/{{4}}` · `Görüşmek üzere.` |
| `kapora_gelmedi_iptal` | `deposit.not_received` | salon, tarih saat, tutar | `Randevunuz iptal edildi.` · `İşletme: {{1}}` · `Tarih: {{2}}` · `{{3}} TL kapora süresi içinde gelmediği için randevu iptal edildi. Havale yaptıysanız işletmeyi arayın.` |

`·` paragraf ayırır (boş satır); "İşletme/Tarih/Hizmet…" satırları tek satır sonuyla alt alta yazılır. Şablonu olmayan olaylar (`review.invite`, `walkin.almost_turn`, işletme mesajları) WhatsApp'a gitmez.

**Doğrulama kodu (`otp.code`)** yukarıdaki tabloya girmez: hizmet değil **Authentication** kategorisinde ayrı bir şablondur ve `POST /v1/messages/otp` ile gönderilir, tek parametresi koddur. Şablon `giris_kodu` 14.12.2026'da incelemeye gönderildi, onaylı (16.12.2026'da Verimor panelinde görüldü): `Doğrulama kodunuz: *{{1}}*. Güvenliğiniz için bu kodu paylaşmayın.` · `Süresi 3 dakika sonra doluyor.` · düğme `Kodu Kopyala`. Süre `OtpTtlSeconds` ile aynıdır; biri değişirse şablon yeniden onaylanır (T-177).

## Elle gönderilen SMS'ler (müşteri kartı "SMS gönder", T-140)
Serbest metin yoktur; salon yalnız bu bilgilendirme şablonlarından seçer (işlem mesajı, kampanya izni gerekmez). Yalnız SMS (push ve WhatsApp denenmez; kapora hatırlatma `deposit.awaiting` olduğu için WhatsApp → SMS), kontör harcar, salt okunur abonelikte kapalıdır. Hatırlatma ve bağlantı sessiz saatte 08:00'e kayar; kapora kaydırılmaz.

| Şablon | EventCode | SMS metni (şablon) |
|---|---|---|
| Randevu hatırlatma | `appointment.reminder` (çeşit `manual`) | `Hatırlatma: {tarih} {saat\|bulunma} {salon\|bulunma} randevunuz var. Değişiklik için: {bağlantı}` |
| Randevu bağlantısı | `appointment.link` | `{salon}: {tarih} {saat} randevunuzun ayrıntısı, değişiklik ve iptal: {bağlantı}` |
| Kapora hatırlatma | `deposit.awaiting` | Kapora metninin aynısı (yukarıda; "Hatırlat" ile aynı, randevu başına bir kez) |

## İşletme olayları (işletme uygulaması push + panel bildirim paneli)

| EventCode | Alıcı | Push başlık | Push metin | Açılan ekran |
|---|---|---|---|---|
| `staff.approval_needed` | Owner, BranchManager (salonun panelden kapora istediği randevuda yazılmaz) | `Onay bekliyor · {kalan süre}` | `{Müşteri} · {tarih saat} {hizmet}. Yanıtlanmazsa otomatik iptal olur.` | Randevu detayı |
| `staff.appointment_created` | İlgili personel (+ yöneticiler, tercihe göre) | `Yeni randevu` | `{Müşteri} · {saat} {hizmet} · sizinle.` | Randevu detayı |
| `staff.appointment_changed` | İlgili personel | `İptal` / `Saat değişti` | `{Müşteri} · {saat} iptal etti. Neden: {neden}.` / `{eski} → {yeni}` | Takvim |
| `staff.customer_checked_in` | İlgili personel | `Müşteri geldi` | `{Müşteri} check-in yaptı.` | Bugün |
| `staff.deposit_reported` | Owner, BranchManager (personel "Personel kapora işaretleyebilir" açık olsa da almaz; T-162) | `Havale bildirildi` | `{Müşteri} · {tutar} kaporayı gönderdiğini söyledi. Kontrol edin.` | Kapora geldi mi? |
| `staff.review_received` | Owner, BranchManager (+ personel kendi) | `Yeni değerlendirme` | `{puan} yıldız · {Müşteri}` | Değerlendirmeler |
| `staff.walkin_queue` | Tercihe göre | `Sırada {n} kişi` | `Kapıda sıra · tahmini bekleme {dk} dk.` | Sıra |
| `owner.credits_low` | Owner | `SMS kontörü azaldı` | `{kalan} SMS kaldı, tahmini {gün} gün yeter.` | Panel · kontör |
| `owner.subscription_payment_failed` | Owner | `Abonelik ödemesi alınamadı` | `{gün} gün içinde kartı güncelleyin ya da havale ile ödeyin; {tarih} salt okunur.` | Panel · abonelik |
| `owner.payment_notice_matched` | Owner | `Havaleniz eşleşti` | Abonelik: `Abonelik ödemeniz alındı; aboneliğiniz aktif.` · Kontör: `{kontör} SMS kontörü hesabınıza eklendi.` | Panel · abonelik |
| `owner.payment_notice_not_found` | Owner | `Havaleniz bulunamadı` | `Bildirdiğiniz havale OMVILA hesabında görünmüyor. Ayrıntı e-postanızda.` (platformun notu ve "Yeniden bildir" e-postada; push İşletme uygulamasına da gittiği için ödeme çağrısı yazmaz, mağaza R2) | Panel · abonelik |
| `owner.payment_notice_rejected` | Owner | `Havale bildiriminiz reddedildi` | `Bildirim yinelenen veya geçersiz bulundu. Nedeni e-postanızda.` (platformun notu e-postada) | Panel · abonelik |
| `owner.sms_sender_approved` | Owner | `SMS gönderen adınız onaylandı` | `SMS'leriniz bundan sonra {ad} adıyla gider.` (yalnız bildirim paneli ve e-posta; işletme push'u yok, T-132) | Panel · Bildirimler ve SMS |
| `owner.sms_sender_rejected` | Owner | `SMS gönderen adınız onaylanmadı` | `{ad} onaylanmadı. Nedeni Ayarlar → Bildirimler ve SMS'te.` (yalnız bildirim paneli ve e-posta; işletme push'u yok; ret nedeni ayar ekranında ve e-postada, T-132) | Panel · Bildirimler ve SMS |

### İşletme SMS'leri

| EventCode | Tetikleyici | Kanal | SMS metni (şablon) |
|---|---|---|---|
| `staff.invite` | Personel telefonla eklendi, "Davet SMS'i gönder" açık | SMS | `{salon}: Ekibimize eklendiniz. Bu numarayla OMVILA'ya giriş yapın: {bağlantı}` — **taslak**, tasarımda yok (acik-sorular.md T-32) |
| `staff.daily_summary` | Tercihe göre (kapalı varsayılan) | `Gün sonu özeti` | `{n} randevu tamamlandı, {tutar} tahsilat.` | Bugün |

## E-posta (işletmeye, gönderen OMVILA)
Görünüm: tasarım tuvali "OMVILA Bildirim ve Dağıtım Varlıkları" (E-posta satırları; brif `docs/eposta-tasarim-brifi.md`), kodda `EmailBuilder` (Infrastructure/Email; renkler tasarım tokenlarından üretilen `EmailColors`, T-142). İşletme e-postaları kapatılamaz: altbilgi `OMVILA · İşletme hesabınızla ilgili bilgilendirme.`, tercih cümlesi yazılmaz. OMVILA ekibine giden e-postalar yalnız aşağıdaki işletim alarmı (T-167) ve ekip bildirimleridir (T-180); günlük onay kuyruğu özeti yoktur (ürün sahibi kararı 2026-12-01; onay işleri anında gider).

| EventCode | Ne zaman |
|---|---|
| `owner.trial_ending` | Deneme bitmeden 3 gün önce. Plan seçilmediyse plan adı yazılmaz: "Planınızı seçip havale ile ödeyerek devam edebilirsiniz" ve "Plan seçmezseniz fatura kesilmez"; buton `Plan seç` (T-192) |
| `owner.credits_low` | Kontör eşiğin altına inince (push ile birlikte) |
| `owner.weekly_summary` | Pazartesi 09:00 (markanın saat dilimi), etkin marka ve `weeklySummaryEmailEnabled` açıksa, hafta başına bir kez. Konu `Geçen hafta {marka}: {n} randevu`; randevu, tamamlanan, gelmeyen, net tahsilat ve önceki haftaya göre değişim; boş haftada `Geçen hafta {marka}: randevu yok` (sayı yok); buton `Raporları aç`. Altbilgide kapatma yolu yazılır (T-145, T-146) |
| `owner.unanswered_requests` | Her gün 09:00 (markanın saat dilimi), dün onay süresi dolduğu için sistemin iptal ettiği talep varsa, gün başına bir kez. Konu `Dün {n} randevu talebi yanıtlanmadığı için iptal oldu`; satırlar müşteri "Ad S.", hizmetler ve istenen saat; not Ayarlar → Randevu kuralları; butonlar `Takvimi aç`, `Ayarları aç`. Kapora gelmedi iptali dahil değil (T-147) |
| `owner.welcome` | İşletme e-postası ilk kez girilince (Ayarlar → İşletme, boştan dolu), marka başına bir kez. Konu `{marka} OMVILA'da`; rezervasyon bağlantısı, kurulum adımları (Tamam/Bekliyor), denemedeyse bitiş günü; butonlar `Paneli aç`, `Bağlantıyı paylaş` (T-148) |
| `owner.calendar_disconnected` | Personelin Google Takvim bağlantısı koptuğunda (Active → TokenExpired), kopma başına bir kez. Konu `{personel} için Google Takvim bağlantısı koptu`; kopma anı, maskeli Google hesabı, tek yönlü aktarım; buton `Personeli aç` (T-148) |
| `owner.credits_exhausted` | Bakiye 0 iken SMS atlanınca, marka başına günde en çok bir kez (`notifications.owner_email_sends`). Konu `SMS kontörünüz bitti; SMS'ler gönderilmiyor`; gönderilmeyenler ve süren push; buton `Kontör paketi al` (T-144) |
| `owner.payment_notice_received` | Salon havaleyi bildirince (yalnız e-posta). Konu `Havale bildiriminiz alındı`; kontör/tutar (varsa), bildirim tarihi, açıklama kodu, dekont eklendi mi, `PaymentNoticeMatchBusinessDays` sözü; buton `Aboneliği aç`. Dekontun adı ve gönderen adı yazılmaz (T-144) |
| `owner.subscription_payment_failed` | Çekim başarısız / havale gelmedi. Plan seçilmediyse konu `Deneme süreniz bitti`, ödeme yerine plan seçimi istenir; buton `Plan seç` (T-192) |
| `owner.subscription_read_only_soon` | Salt okunura `ReadOnlyNoticeDays` (1) kala, gecikme dönemi başına bir kez. Konu `Paneliniz yarın salt okunur olacak`; tarih ve açıklama kodu; buton `Havale ile öde` (T-143) |
| `owner.subscription_read_only` | Gecikme süresi doldu, panel salt okunur. Konu `Paneliniz salt okunur`; iptale kalan gün, duranlar/sürenler, OMVILA hesabı (yapılandırıldıysa) ve açıklama kodu, `PaymentNoticeMatchBusinessDays` sözü; buton `Havale ile öde` (T-143) |
| `owner.subscription_cancelled` | Salt okunurdan sonra abonelik iptal edildi. Konu `OMVILA aboneliğiniz iptal edildi`; arşiv günü; buton `Verileri dışa aktar` (T-143) |
| `owner.brand_closure_requested` | İşletme sahibi OMVILA İşletme'de "Hesabı sil" ile kapatma talebi gönderdi (R1; yalnız e-posta, alıcı talep anındaki işletme e-postası). Konu `İşletmenizi kapatma talebiniz alındı`; talep anı, "Talep sonuçlanana kadar işletmeniz açık kalır", kapatılınca ne olur (abonelik biter, veriler `CancelledArchiveDays` gün salt okunur ve dışa aktarılabilir, sonra arşiv; işlem kayıtları saklama süresince kalır), "Vazgeçerseniz bu e-postayı yanıtlayın"; buton yok |
| `owner.brand_closure_rejected` | Platform ekibi kapatma talebini reddetti (yalnız e-posta). Konu `İşletmenizi kapatma talebiniz sonuçlanmadı`; "OMVILA ekibinin notu: {not}", "İşletmeniz açık; aboneliğiniz değişmedi"; buton `Paneli aç`. Talep onaylanırsa ayrı e-posta yok: abonelik iptal edildiği için `owner.subscription_cancelled` gider; metindeki neden "ödeme gelmediği için" yerine "işletmeyi kapatma talebiniz üzerine" olur |
| `owner.brand_suspended` | Platform ekibi markayı askıya aldı, geçiş başına bir kez (yalnız e-posta; bildirim tercihlerinden bağımsız). Konu `Hesabınız askıya alındı`; "OMVILA'nın notu" (salona yazılan not; iç neden yazılmaz), kapananlar ve sürenler, "Abonelik süreniz: Durdu" (iptal edilmiş abonelikte yok); butonlar `OMVILA'ya yaz`, `Verileri dışa aktar` (T-189) |
| `owner.brand_reopened` | Askıdaki marka yeniden açıldı, geçiş başına bir kez (yalnız e-posta; tercihlerden bağımsız). Konu `Hesabınız yeniden açıldı`; denemedeyse kalan gün, askıda saati geçen randevu varsa sayısı ve ne yapılacağı; kurulumu bitmemiş veya salt okunur markada online rezervasyon "Kapalı" yazar; buton `Paneli aç` (T-189) |
| `owner.subscription_archive_soon` | İptal edilen hesabın arşivine `ArchiveNoticeDays` (7) kala, bir kez. Konu `Hesabınız 7 gün sonra arşivlenecek`; buton `Verileri dışa aktar` (T-143) |
| `owner.payment_notice_matched` | Havale bildirimi eşleşti (push ile birlikte). Konu `Havaleniz eşleşti`; abonelikte "Aboneliğiniz aktif", kontörde eklenen SMS sayısı; buton `Aboneliği aç` (T-124) |
| `owner.data_export_ready` | "Tüm verileri dışa aktar" arşivi hazır: indirme bağlantısı (`DataExportLinkValidityDays` geçerli; alıcı isteği yapanın verdiği adres; metin taslak, T-121) |
| `owner.payment_notice_not_found` / `owner.payment_notice_rejected` | Havale bulunamadı / bildirim reddedildi (push ile birlikte). Konu `Havaleniz bulunamadı` / `Havale bildiriminiz reddedildi`; "OMVILA ekibinin notu: {not}"; buton `Yeniden bildir` / `Aboneliği aç` (T-124) |
| `owner.sms_sender_approved` / `owner.sms_sender_rejected` | SMS gönderen adı onaylandı / onaylanmadı (bildirim paneli kaydıyla birlikte, push yok; T-124, T-132). Konu `SMS gönderen adınız onaylandı` / `SMS gönderen adınız onaylanmadı`; retde "Neden: {neden}"; buton `Ayarları aç` |

### OMVILA ekibine işletim alarmı (T-167)
Alıcı `Platform:OpsAlertEmail` (boşsa e-posta yok, alarm yalnız Critical günlükte). Altbilgi `OMVILA · Platform işletim uyarısı. Adres Platform:OpsAlertEmail ayarındadır.`; panel bağlantısı ve kişisel veri (telefon) yoktur.

| EventCode | Ne zaman |
|---|---|
| `ops.otp_budget` | Platform geneli OTP SMS bütçesinin (`OtpGlobalMaxPerHour` 300 / `OtpGlobalMaxPerDay` 3000) `OtpGlobalAlertPercent` (50) yüzdesine ulaşıldığında ve bütçe dolduğunda; pencere ve düzey başına pencere süresinde bir kez. Konu `Doğrulama kodu SMS bütçesi uyarı eşiğinde: son 1 saat 150 / 300` veya `Doğrulama kodu SMS bütçesi doldu: son 24 saat 3.000 / 3.000`; gönderilen kod / sınır, pencere, zaman (Europe/Istanbul) ve kontrol notu. Dolunca yeni kod istekleri 429 alır |

### OMVILA ekibine iş bildirimleri (T-180)
Alıcı yine `Platform:OpsAlertEmail` (boşsa e-posta yok). Altbilgi `OMVILA · Ekip bildirimi. Adres Platform:OpsAlertEmail ayarındadır.` Bağlantılar platform paneline `Platform:AdminPanelBaseUrl` ile kurulur; ayar boşsa buton yazılmaz. Kayıt, kayıp ve kurulumda takılanlar e-postalarında sahibin adı ve telefonu (`0532 123 45 67`) yazılır: ekip salonu arar (ürün sahibi kararı 2026-12-19). Onay işlerinde telefon yazılmaz. Ad ve telefon günlüğe yazılmaz. Demo tohumlaması bu olayları üretmez. İşleyiciler işletmeye giden e-postalardan bağımsızdır; biri hata verirse diğeri yine gider.

| EventCode | Ne zaman | Konu ve içerik |
|---|---|---|
| `ops.brand_signed_up` | İşletme kaydı tamamlanınca | Konu `Yeni işletme kaydı: {marka}`; sektör, sahibin adı ve telefonu, kayıt anı (Europe/Istanbul); buton `Markayı aç` (`markalar/{id}`) |
| `ops.payment_notice_submitted` | Salon havaleyi bildirince (abonelik veya kontör) | Konu `Havale bildirimi: {marka}`; amaç (abonelik / {n} SMS), beklenen tutar (varsa), açıklama kodu, dekont eklendi mi; buton `Bildirimi aç` (`onay/havale/{id}`) |
| `ops.sms_sender_requested` | Salon SMS gönderen adı başvurusu yapınca (ilk başvuru ve ret sonrası yeniden) | Konu `SMS başlığı başvurusu: {marka}`; istenen ad; buton `Onay kuyruğunu aç` (`onay`) |
| `ops.brand_closure_requested` | Sahip işletmeyi kapatma talebi gönderince | Konu `İşletmeyi kapatma talebi: {marka}`; talep anı, bildirim e-postası var mı; buton `Onay kuyruğunu aç` (`onay`) |
| `ops.subscription_read_only` | Abonelik salt okunura geçince (`AdvanceSubscriptionStatuses`) | Konu `Panel salt okunura geçti: {marka}`; sahibin adı ve telefonu, iptal günü, açıklama kodu; buton `Markayı aç` |
| `ops.subscription_cancelled` | Abonelik iptal edilince (ödeme gelmedi ya da kapatma talebi onaylandı) | Konu `Abonelik iptal edildi: {marka}`; neden, sahibin adı ve telefonu, arşiv günü; buton `Markayı aç` |
| `ops.stalled_onboarding` | Her gün `StalledOnboardingDigestHour` (09:00–10:00, Europe/Istanbul; `QueueStalledOnboardingDigest`), liste boş değilse; gün başına bir kez | Konu `Kurulumda takılan {n} işletme`; kaydı tam `StalledOnboardingDays` (3) gün önce olan, arşivlenmemiş ve hizmet **veya** çalışma saati eksik markalar: marka, sahibin adı ve telefonu, kayıt günü, eksik adımlar, satır başına `Markayı aç`. Her marka bir kez görünür; o saatte iş çalışmazsa o günün listesi atlanır |

## Şablon testi (zorunlu)
`Notifications.Tests/TemplateLengthTests`: her SMS şablonu, en uzun gerçekçi değerlerle (salon adı 30 karakter, en uzun Türkçe ay ve gün kısaltması, 4 haneli tutar, 26 karakter IBAN, 10 karakter kod) render edilir. GSM-7 Türkçe ile 150 karakteri geçmemeli (sağlayıcının BTK eki için 5 birim ayrılır). Geçerse test başarısız olur; şablon kısaltılır veya değişken kırpılır (salon adı kısaltması).
