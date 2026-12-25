namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Bildirim olay kodları (docs/standartlar/bildirimler.md § Olay kataloğu).</summary>
public static class NotificationEvents
{
    /// <summary>OTP isteği: "OMVILA giriş kodunuz: {kod}…" (her zaman SMS, gönderen OMVILA).</summary>
    public const string OtpCode = "otp.code";

    /// <summary>Personel daveti: "{salon}: Ekibimize eklendiniz…" (SMS; metin taslak, T-32).</summary>
    public const string StaffInvite = "staff.invite";

    /// <summary>Onaylı randevu oluştu (online onaysız veya panel "Müşteriye SMS gönder" açık): "{salon}: Randevunuz onaylandı…".</summary>
    public const string AppointmentConfirmed = "appointment.confirmed";

    /// <summary>Onay gerektiren talep oluştu (A1) veya müşteri saati değiştirince yeniden onaya düştü (A13): "{salon}: Talebiniz alındı…".</summary>
    public const string AppointmentRequested = "appointment.requested";

    /// <summary>Salon talebi onayladı (A2): "{salon} talebinizi onayladı…"; hatırlatmalar bu anda planlanır.</summary>
    public const string AppointmentApproved = "appointment.approved";

    /// <summary>Salon talebi onaylamadı (A4): "…talebinizi onaylayamadı, talep iptal edildi…" ("reddedildi" yazılmaz).</summary>
    public const string AppointmentDeclined = "appointment.declined";

    /// <summary>Talep süresinde yanıtlanmadı (A5, kapora yok): "…talebinizi zamanında yanıtlayamadı, talep iptal edildi…".</summary>
    public const string AppointmentApprovalExpired = "appointment.approval_expired";

    /// <summary>Randevu saati değişti (A14): "{salon}: Randevunuz {yeni tarih} {saat} olarak güncellendi…".</summary>
    public const string AppointmentRescheduled = "appointment.rescheduled";

    /// <summary>Salon iptal etti (A7): "{salon}, {tarih} {saat} randevunuzu iptal etti…".</summary>
    public const string AppointmentCancelledBySalon = "appointment.cancelled_by_salon";

    /// <summary>
    /// Kaporalı online randevu oluştu (Kapora bekleniyor): "{salon}: {tarih} {saat} için {tutar} TL kaporayı {süre} içinde
    /// gönderin. IBAN …". Her zaman SMS (push denenmez), sessiz saatte kaydırılmaz.
    /// </summary>
    public const string DepositAwaiting = "deposit.awaiting";

    /// <summary>
    /// Salon "Kapora geldi" dedi (A3): "{salon}: {tutar} TL kaporanız alındı, {tarih} {saat} randevunuz kesinleşti…". Yalnız SMS
    /// (V3; push denenmez), sessiz saatte kaydırılmaz.
    /// </summary>
    public const string DepositReceived = "deposit.received";

    /// <summary>
    /// Kapora süresinde gelmedi, randevu sistemce iptal edildi (A5, kapora vardı): "{salon}: {tutar} TL kapora {süre} içinde
    /// gelmediği için {tarih} {saat} randevunuz iptal edildi. Havale yaptıysanız salonu arayın." Yalnız SMS.
    /// </summary>
    public const string DepositNotReceived = "deposit.not_received";

    /// <summary>
    /// Kapıda sırada önünde 1 kişi kaldı (telefon verildiyse, bilet başına bir kez): "{salon}: Sıranız yaklaştı, önünüzde 1 kişi
    /// var. Salona yakın olun." Yalnız SMS; "Sırası geldi" mesajı yoktur (W5).
    /// </summary>
    public const string WalkInAlmostTurn = "walkin.almost_turn";

    /// <summary>
    /// Bekleme teklifi (durum-makinesi.md § 3): "{salon}: Beklediğiniz {tarih} {saat} boşaldı. 15 dk içinde onaylarsanız sizin:
    /// {b bağlantısı}". Push → SMS, sessiz saatte kaydırılmaz.
    /// </summary>
    public const string WaitlistOffer = "waitlist.offer";

    /// <summary>Hatırlatma (ReminderOffsetsMinutes): zamanlanmış outbox satırı; randevu iptal olunca veya saati değişince düşer.</summary>
    public const string AppointmentReminder = "appointment.reminder";

    /// <summary>
    /// Müşteri kartı "SMS gönder" · randevu bağlantısı (T-140): "{salon}: {tarih} {saat} randevunuzun ayrıntısı, değişiklik ve iptal:
    /// {bağlantı}". Yalnız SMS; sessiz saatte 08:00'e kayar; randevu iptal olunca veya saati değişince bekleyen satır düşer.
    /// </summary>
    public const string AppointmentLink = "appointment.link";

    /// <summary>
    /// Değerlendirme daveti (A11; tamamlandıktan ReviewInviteDelayMinutes sonra): "{salon}'teki randevunuz nasıldı? 10 saniyenizi
    /// alır: {d bağlantısı}". Push → SMS; randevu iptal olunca bekleyen satır düşer.
    /// </summary>
    public const string ReviewInvite = "review.invite";

    /// <summary>İşletme push'u (Owner, BranchManager): "Onay bekliyor · {kalan süre}". Tercih: newOnlineAppointment.</summary>
    public const string StaffApprovalNeeded = "staff.approval_needed";

    /// <summary>İşletme push'u (ilgili personel): "Yeni randevu".</summary>
    public const string StaffAppointmentCreated = "staff.appointment_created";

    /// <summary>İşletme push'u (ilgili personel): "İptal" / "Saat değişti" (çeşit cancelled / rescheduled).</summary>
    public const string StaffAppointmentChanged = "staff.appointment_changed";

    /// <summary>İşletme push'u (ilgili personel): "Müşteri geldi".</summary>
    public const string StaffCustomerCheckedIn = "staff.customer_checked_in";

    /// <summary>İşletme push'u (Owner, BranchManager): "Havale bildirildi".</summary>
    public const string StaffDepositReported = "staff.deposit_reported";

    /// <summary>İşletme push'u: "Yeni değerlendirme".</summary>
    public const string StaffReviewReceived = "staff.review_received";

    /// <summary>İşletme push'u: "Sırada {n} kişi".</summary>
    public const string StaffWalkInQueue = "staff.walkin_queue";

    /// <summary>İşletme push'u: "Gün sonu özeti".</summary>
    public const string StaffDailySummary = "staff.daily_summary";

    /// <summary>İşletme push'u ve bildirim paneli (Owner): "SMS kontörü azaldı" (eşik altına iniş veya yetersiz kontör).</summary>
    public const string OwnerCreditsLow = "owner.credits_low";

    /// <summary>İşletme e-postası (Owner): "SMS kontörünüz bitti" (bakiye 0, SMS atlandı; günde en çok bir kez; brif C8, T-144).</summary>
    public const string OwnerCreditsExhausted = "owner.credits_exhausted";

    /// <summary>İşletme e-postası (Owner): "Geçen hafta {marka}: {n} randevu" (pazartesi 09:00; kapatılabilir; brif C9, T-146).</summary>
    public const string OwnerWeeklySummary = "owner.weekly_summary";

    /// <summary>İşletme e-postası (Owner): "Dün N randevu talebi yanıtlanmadığı için iptal oldu" (her gün 09:00; brif C10, T-147).</summary>
    public const string OwnerUnansweredRequests = "owner.unanswered_requests";

    /// <summary>İşletme e-postası (Owner): "{marka} OMVILA'da" (işletme e-postası ilk kez girilince, bir kez; brif C1, T-148).</summary>
    public const string OwnerWelcome = "owner.welcome";

    /// <summary>Müşteri e-postası (salon adına): "Randevunuz onaylandı" (bildirimler.md appointment.confirmed.email; tasarım EpostaOnay; T-149).</summary>
    public const string AppointmentConfirmedEmail = "appointment.confirmed.email";

    /// <summary>Müşteri e-postası: "Talebiniz alındı" (brif D1, T-149).</summary>
    public const string AppointmentRequestedEmail = "appointment.requested.email";

    /// <summary>Müşteri e-postası: "Randevunuzun saati değişti" (brif D2, T-149).</summary>
    public const string AppointmentRescheduledEmail = "appointment.rescheduled.email";

    /// <summary>Müşteri e-postası: "Randevunuz iptal edildi" (salon iptali, onaylanmayan veya süresi dolan talep; brif D3, T-149).</summary>
    public const string AppointmentCancelledEmail = "appointment.cancelled.email";

    /// <summary>Müşteri e-postası: "Randevunuz yarın" (bir gün önceki hatırlatmayla aynı anda; bildirim kuyruğundan; brif D4, T-150).</summary>
    public const string AppointmentReminderEmail = "appointment.reminder.email";

    /// <summary>Müşteri e-postası (OMVILA): "OMVILA hesabınız silindi" (uygulamadan hesap silme özeti; brif D5, T-150).</summary>
    public const string CustomerAccountDeletedEmail = "customer.account_deleted.email";

    /// <summary>İşletme e-postası (Owner): "{personel} için Google Takvim bağlantısı koptu" (brif C11, T-148).</summary>
    public const string OwnerCalendarDisconnected = "owner.calendar_disconnected";

    /// <summary>İşletme e-postası (Owner): "Havale bildiriminiz alındı" (salon havaleyi bildirdi; brif C7, T-144).</summary>
    public const string OwnerPaymentNoticeReceived = "owner.payment_notice_received";

    /// <summary>İşletme e-postası (Owner): "Deneme sürenizin bitmesine 3 gün kaldı" (bildirimler.md § E-posta).</summary>
    public const string OwnerTrialEnding = "owner.trial_ending";

    /// <summary>İşletme e-postası (Owner): "Abonelik ödemeniz alınamadı" (PastDue'ya geçiş; kart yok, havale bekleniyor).</summary>
    public const string OwnerSubscriptionPaymentFailed = "owner.subscription_payment_failed";

    /// <summary>İşletme e-postası (Owner): "Paneliniz salt okunur" (PastDue → ReadOnly; brif C2, T-143).</summary>
    public const string OwnerSubscriptionReadOnly = "owner.subscription_read_only";

    /// <summary>İşletme e-postası (Owner): "Paneliniz yarın salt okunur olacak" (ReadOnlyNoticeDays kala; brif C3, T-143).</summary>
    public const string OwnerSubscriptionReadOnlySoon = "owner.subscription_read_only_soon";

    /// <summary>İşletme e-postası (Owner): "OMVILA aboneliğiniz iptal edildi" (ReadOnly → Cancelled; brif C4, T-143).</summary>
    public const string OwnerSubscriptionCancelled = "owner.subscription_cancelled";

    /// <summary>İşletme e-postası (Owner): "Hesabınız N gün sonra arşivlenecek" (ArchiveNoticeDays kala; brif C5, T-143).</summary>
    public const string OwnerSubscriptionArchiveSoon = "owner.subscription_archive_soon";

    /// <summary>İşletme push'u, bildirim paneli ve e-posta (Owner): "Havaleniz eşleşti" (abonelik dönemi ödendi veya kontör eklendi; T-124).</summary>
    public const string OwnerPaymentNoticeMatched = "owner.payment_notice_matched";

    /// <summary>İşletme push'u, bildirim paneli ve e-posta (Owner): "Havaleniz bulunamadı" (T-124).</summary>
    public const string OwnerPaymentNoticeNotFound = "owner.payment_notice_not_found";

    /// <summary>İşletme push'u, bildirim paneli ve e-posta (Owner): "Havale bildiriminiz reddedildi" (T-124).</summary>
    public const string OwnerPaymentNoticeRejected = "owner.payment_notice_rejected";

    /// <summary>E-posta (Owner): "İşletmenizi kapatma talebiniz alındı" (R1, T-179).</summary>
    public const string OwnerBrandClosureRequested = "owner.brand_closure_requested";

    /// <summary>E-posta (Owner): "İşletmenizi kapatma talebiniz sonuçlanmadı" (R1, T-179).</summary>
    public const string OwnerBrandClosureRejected = "owner.brand_closure_rejected";

    /// <summary>Marka askıya alındı (T-189; yalnız e-posta, tercihlerden bağımsız).</summary>
    public const string OwnerBrandSuspended = "owner.brand_suspended";

    /// <summary>Askıdaki marka yeniden açıldı (T-189; yalnız e-posta, tercihlerden bağımsız).</summary>
    public const string OwnerBrandReopened = "owner.brand_reopened";

    /// <summary>Bildirim paneli ve e-posta (Owner): "SMS gönderen adınız onaylandı" (T-124, T-132; push yok).</summary>
    public const string OwnerSmsSenderApproved = "owner.sms_sender_approved";

    /// <summary>Bildirim paneli ve e-posta (Owner): "SMS gönderen adınız onaylanmadı" (T-124, T-132; push yok).</summary>
    public const string OwnerSmsSenderRejected = "owner.sms_sender_rejected";

    /// <summary>İşletme e-postası (isteyen kullanıcı): "Verileriniz hazır" (Tüm verileri dışa aktar indirme bağlantısı; T-121).</summary>
    public const string OwnerDataExportReady = "owner.data_export_ready";

    /// <summary>
    /// OMVILA ekibine e-posta (<c>Platform:OpsAlertEmail</c>): platform geneli OTP SMS bütçesinin uyarı eşiğine veya sınırına
    /// ulaşıldı (T-167). Adres boşsa yalnız günlük.
    /// </summary>
    public const string OpsOtpBudget = "ops.otp_budget";

    /// <summary>OMVILA ekibine e-posta: yeni işletme kaydı; sahibin adı ve telefonuyla (T-180).</summary>
    public const string OpsBrandSignedUp = "ops.brand_signed_up";

    /// <summary>OMVILA ekibine e-posta: salon havaleyi bildirdi, onay kuyruğunda (T-180).</summary>
    public const string OpsPaymentNoticeSubmitted = "ops.payment_notice_submitted";

    /// <summary>OMVILA ekibine e-posta: SMS gönderen adı başvurusu, onay kuyruğunda (T-180).</summary>
    public const string OpsSmsSenderRequested = "ops.sms_sender_requested";

    /// <summary>OMVILA ekibine e-posta: işletmeyi kapatma talebi, onay kuyruğunda (T-180).</summary>
    public const string OpsBrandClosureRequested = "ops.brand_closure_requested";

    /// <summary>OMVILA ekibine e-posta: abonelik salt okunura geçti; sahibin adı ve telefonuyla (T-180).</summary>
    public const string OpsSubscriptionReadOnly = "ops.subscription_read_only";

    /// <summary>OMVILA ekibine e-posta: abonelik iptal edildi; sahibin adı ve telefonuyla (T-180).</summary>
    public const string OpsSubscriptionCancelled = "ops.subscription_cancelled";

    /// <summary>OMVILA ekibine günlük e-posta: kurulumda takılan işletmeler; gün başına bir kez (T-180).</summary>
    public const string OpsStalledOnboarding = "ops.stalled_onboarding";
}
