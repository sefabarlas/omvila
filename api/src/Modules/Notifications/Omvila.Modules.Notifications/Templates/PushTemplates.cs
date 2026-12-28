using System.Text.RegularExpressions;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// Push başlık ve metinleri (bildirimler.md § Müşteri olayları ve § İşletme olayları, metinler birebir). Başlık
/// <see cref="PlatformDefaults.PushTitleMaxChars"/>, metin <see cref="PlatformDefaults.PushBodyMaxChars"/> karakteri aşarsa
/// sondan kısaltılır ("…"). Müşteri adı çağıran tarafından "Ad S." biçiminde verilir; not ve sağlık içeriği yazılmaz.
/// Olayın push metni yoksa (ör. otp.code) <see cref="TryRender"/> false döner: o satır yalnız SMS'tir.
/// </summary>
internal static partial class PushTemplates
{
    /// <summary>staff.appointment_changed: iptal metni.</summary>
    public const string CancelledVariant = "cancelled";

    /// <summary>staff.appointment_changed: saat değişikliği metni.</summary>
    public const string RescheduledVariant = "rescheduled";

    /// <summary>owner.credits_low: tüketim geçmişi yokken tahmini gün yazılmaz; staff.walkin_queue: müsait personel yokken tahmini bekleme yazılmaz.</summary>
    public const string WithoutEstimateVariant = "without_estimate";

    /// <summary>owner.payment_notice_matched: abonelik dönemi ödendi.</summary>
    public const string SubscriptionVariant = "subscription";

    /// <summary>owner.payment_notice_matched: kontör eklendi.</summary>
    public const string CreditsVariant = "credits";

    private const int RegexTimeoutMilliseconds = 1000;

    private static readonly Dictionary<string, (string Title, string Body)> Templates = new(StringComparer.Ordinal)
    {
        [Key(NotificationEvents.AppointmentConfirmed, null)] = ("Randevunuz onaylandı", "{salon} · {tarih} {saat}. Görüşmek üzere."),
        [Key(NotificationEvents.AppointmentConfirmed, SmsTemplates.WithoutStaffVariant)] = ("Randevunuz onaylandı", "{salon} · {tarih} {saat}. Görüşmek üzere."),
        [Key(NotificationEvents.AppointmentRequested, null)] = ("Talebiniz alındı", "İşletme onaylayınca haber vereceğiz."),
        [Key(NotificationEvents.AppointmentApproved, null)] = ("Randevunuz onaylandı", "{salon} · {tarih} {saat}. Görüşmek üzere."),
        [Key(NotificationEvents.AppointmentRescheduled, null)] = ("Randevu saatiniz değişti", "{salon} · {yeni tarih} {saat}. Ayrıntı için dokunun."),
        [Key(NotificationEvents.AppointmentCancelledBySalon, null)] = ("Randevunuz iptal edildi", "{salon}, {tarih} {saat} randevunuzu iptal etti."),
        [Key(NotificationEvents.AppointmentCancelledBySalon, SmsTemplates.DepositReceivedVariant)] = ("Randevunuz iptal edildi", "{salon} · {tarih} {saat}. Kapora iadesi için sizi arayacak."),

        // Talep iptali: "reddedildi" yazılmaz; bildirim rezervasyon akışını açar (Booking hedefi), "Başka bir saat seçin" 90 karaktere sığmadığı için yalnız SMS'te.
        [Key(NotificationEvents.AppointmentDeclined, null)] = ("Talebiniz iptal edildi", "{salon}, {tarih} {saat} talebinizi onaylayamadı."),
        [Key(NotificationEvents.AppointmentApprovalExpired, null)] = ("Talebiniz iptal edildi", "{salon}, {tarih} {saat} talebinizi zamanında yanıtlayamadı."),
        [Key(NotificationEvents.AppointmentReminder, null)] = ("Hatırlatma", "Yarın {saat} {salon}."),
        [Key(NotificationEvents.AppointmentReminder, SmsTemplates.SameDayVariant)] = ("Bugün {saat} {salon}", "Görüşmek üzere. Yol tarifi için dokunun."),
        [Key(NotificationEvents.ReviewInvite, null)] = ("Nasıldı?", "{salon|bulunma}ki randevunuzu değerlendirin."),
        [Key(NotificationEvents.WaitlistOffer, null)] = ("Beklediğiniz saat boşaldı", "{salon} · {tarih} {saat} · {dakika} dk."),
        [Key(NotificationEvents.StaffApprovalNeeded, null)] = ("Onay bekliyor · {kalan süre}", "{müşteri} · {tarih saat} {hizmet}. Yanıtlanmazsa otomatik iptal olur."),
        [Key(NotificationEvents.StaffAppointmentCreated, null)] = ("Yeni randevu", "{müşteri} · {saat} {hizmet} · sizinle."),
        [Key(NotificationEvents.StaffAppointmentChanged, CancelledVariant)] = ("İptal", "{müşteri} · {saat} iptal etti. Neden: {neden}."),
        [Key(NotificationEvents.StaffAppointmentChanged, RescheduledVariant)] = ("Saat değişti", "{eski} → {yeni}"),
        [Key(NotificationEvents.StaffCustomerCheckedIn, null)] = ("Müşteri geldi", "{müşteri} check-in yaptı."),
        [Key(NotificationEvents.StaffDepositReported, null)] = ("Havale bildirildi", "{müşteri} · {tutar} kaporayı gönderdiğini söyledi. Kontrol edin."),
        [Key(NotificationEvents.StaffReviewReceived, null)] = ("Yeni değerlendirme", "{puan} yıldız · {müşteri}"),
        [Key(NotificationEvents.StaffWalkInQueue, null)] = ("Sırada {n} kişi", "Kapıda sıra · tahmini bekleme {dk} dk."),

        // Katalog metninin tahminsiz hâli (şubede şu an çalışan personel yok; T-105).
        [Key(NotificationEvents.StaffWalkInQueue, WithoutEstimateVariant)] = ("Sırada {n} kişi", "Kapıda sıra."),
        [Key(NotificationEvents.StaffDailySummary, null)] = ("Gün sonu özeti", "{n} randevu tamamlandı, {tutar} tahsilat."),
        [Key(NotificationEvents.OwnerCreditsLow, null)] = ("SMS kontörü azaldı", "{kalan} SMS kaldı, tahmini {gün} gün yeter."),

        // Katalog metninin tahminsiz hâli (son 30 günde tüketim yok; T-71).
        [Key(NotificationEvents.OwnerCreditsLow, WithoutEstimateVariant)] = ("SMS kontörü azaldı", "{kalan} SMS kaldı."),

        // Havale bildirimi sonuçları (T-124; platform ekibinin notu e-postadadır).
        [Key(NotificationEvents.OwnerPaymentNoticeMatched, SubscriptionVariant)] = ("Havaleniz eşleşti", "Abonelik ödemeniz alındı; aboneliğiniz aktif."),
        [Key(NotificationEvents.OwnerPaymentNoticeMatched, CreditsVariant)] = ("Havaleniz eşleşti", "{kontör} SMS kontörü hesabınıza eklendi."),
        // Mağaza R2: push OMVILA İşletme'ye de gider; yeniden bildirme çağrısı yalnız e-postada (Apple 3.1.1).
        [Key(NotificationEvents.OwnerPaymentNoticeNotFound, null)] = ("Havaleniz bulunamadı", "Bildirdiğiniz havale OMVILA hesabında görünmüyor. Ayrıntı e-postanızda."),
        [Key(NotificationEvents.OwnerPaymentNoticeRejected, null)] = ("Havale bildiriminiz reddedildi", "Bildirim yinelenen veya geçersiz bulundu. Nedeni e-postanızda."),

        // SMS gönderen adı kararı (T-132): yalnız bildirim paneli metni, işletme push'u gönderilmez. Ret nedeni ayar ekranında ve e-postadadır.
        [Key(NotificationEvents.OwnerSmsSenderApproved, null)] = ("SMS gönderen adınız onaylandı", "SMS'leriniz bundan sonra {ad} adıyla gider."),
        [Key(NotificationEvents.OwnerSmsSenderRejected, null)] = ("SMS gönderen adınız onaylanmadı", "{ad} onaylanmadı. Nedeni Ayarlar → Bildirimler ve SMS'te."),
    };

    /// <summary>Tanımlı (olay kodu, çeşit) çiftleri.</summary>
    public static IReadOnlyList<(string EventCode, string? Variant)> Keys =>
        [.. Templates.Keys.Select(k => k.Split('#') is [var code, var variant] ? (code, (string?)variant) : (k, null))];

    public static bool Has(string eventCode, string? variant) => Templates.ContainsKey(Key(eventCode, variant));

    /// <summary>Push metni; olayın push şablonu yoksa false. Eksik değişken <see cref="InvalidOperationException"/>.</summary>
    public static bool TryRender(string eventCode, IReadOnlyDictionary<string, string> values, string? variant, out string title, out string body)
    {
        ArgumentNullException.ThrowIfNull(values);
        title = body = string.Empty;
        if (!Templates.TryGetValue(Key(eventCode, variant), out var template))
        {
            return false;
        }

        title = Fit(Fill(eventCode, template.Title, values), PlatformDefaults.PushTitleMaxChars);
        body = Fit(Fill(eventCode, template.Body, values), PlatformDefaults.PushBodyMaxChars);
        return true;
    }

    // {ad|bulunma}: SmsTemplates ile aynı Türkçe bulunma eki ("Kuaför Defne'deki").
    private static string Fill(string eventCode, string text, IReadOnlyDictionary<string, string> values) =>
        Placeholder().Replace(text, match =>
        {
            var name = match.Groups["name"].Value;
            if (!values.TryGetValue(name, out var value))
            {
                throw new InvalidOperationException($"Push şablonunda doldurulmamış değişken: {eventCode} {name}");
            }

            return match.Groups["helper"].Value switch
            {
                "" => value,
                "bulunma" => TurkishSuffix.Locative(value),
                var helper => throw new InvalidOperationException($"Bilinmeyen şablon yardımcısı: {helper}"),
            };
        });

    private static string Fit(string text, int max) => text.Length <= max ? text : string.Concat(text.AsSpan(0, max - 1).TrimEnd(), "…");

    private static string Key(string eventCode, string? variant) => variant is null ? eventCode : eventCode + "#" + variant;

    [GeneratedRegex(@"\{(?<name>[^{}|]+)(\|(?<helper>[^{}]+))?\}", RegexOptions.ExplicitCapture, RegexTimeoutMilliseconds)]
    private static partial Regex Placeholder();
}
