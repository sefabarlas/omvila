using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Tenancy.Contracts;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// İşletmeye giden OMVILA e-postaları (bildirimler.md § E-posta; tasarım bildirim-dagitim/EpostaDeneme, EpostaOdemeHata,
/// EpostaKontor ve brif A grubu: EpostaA1–A5; görünüm <see cref="EmailBuilder"/>). Kart akışı (T-06) olmadığından kart butonları
/// yoktur; ödeme yolu "Havale ile öde". Bu e-postalar kapatılamaz; altbilgide tercih cümlesi yoktur.
/// </summary>
internal static class EmailTemplates
{
    public const string SubscriptionPath = "ayarlar/abonelik";
    public const string SmsSettingsPath = "ayarlar/bildirimler";
    public const string DataExportPath = "ayarlar/kvkk";
    public const string ReportsPath = "raporlar";
    public const string BookingPagePath = "ayarlar/rezervasyon";
    public const string CalendarPath = "takvim";
    public const string BookingRulesPath = "ayarlar/randevu-kurallari";
    public const string StaffPath = "personel";
    private const string WeeklyFooter = "OMVILA · İşletme hesabınızla ilgili bilgilendirme. Haftalık özeti salon panelinde Ayarlar › Bildirimler altından kapatabilirsiniz.";
    private const string TeamNote = "OMVILA ekibinin notu";
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    // Kural: bildirimler.md owner.trial_ending; tasarım EpostaDeneme
    // Plan seçilmediyse (planName boş; T-192) plan adı yazılmaz, plan seçimi istenir.
    public static EmailMessage TrialEnding(
        string to, string brandName, string? planName, int trialDays, LocalDate trialEndsOn, int daysLeft, int graceDays, Uri panel)
    {
        var title = $"Deneme sürenizin bitmesine {daysLeft} gün kaldı";
        return new EmailBuilder(title, planName is null
                ? "Planınızı seçip havale ile ödeyin; online randevularınız kesintisiz devam etsin."
                : "Havale ile ödeyin; online randevularınız kesintisiz devam etsin.")
            .Paragraph($"Merhaba, {brandName} için {trialDays} günlük deneme süresi {TurkishSuffix.Locative(Day(trialEndsOn))} bitiyor. "
                + (planName is null
                    ? "Planınızı seçip havale ile ödeyerek devam edebilirsiniz."
                    : $"Havale ile ödeyerek {planName} planıyla devam edebilirsiniz."))
            .Summary(EmailTone.Uyari, "Deneme bitişi", Day(trialEndsOn), $"{daysLeft} gün kaldı")
            .Button(planName is null ? "Plan seç" : "Havale ile öde", new Uri(panel, SubscriptionPath))
            .Note((planName is null ? "Plan seçmezseniz fatura kesilmez. " : string.Empty)
                + $"Ödeme yapılmazsa {graceDays} günlük hatırlatma süresi başlar. Sonra panel salt okunur olur ve online randevu kapanır. "
                + "Verileriniz silinmez.")
            .Build(to, title, NotificationEvents.OwnerTrialEnding);
    }

    // Kural: bildirimler.md owner.subscription_payment_failed ("{gün} gün içinde … havale ile ödeyin; {tarih} salt okunur"); EpostaOdemeHata
    public static EmailMessage PaymentFailed(
        string to, string brandName, string? planName, LocalDate periodStart, LocalDate today, LocalDate readOnlyOn, int graceDay, Uri panel)
    {
        // Plan seçilmediyse (T-192) fatura kesilmemiştir: ödeme yerine plan seçimi istenir.
        var title = planName is null ? "Deneme süreniz bitti" : "Abonelik ödemeniz alınamadı";
        var daysLeft = Math.Max(0, Period.DaysBetween(today, readOnlyOn));
        return new EmailBuilder(title, planName is null
                ? $"{daysLeft} gün içinde planınızı seçip havale ile ödeyin; aksi hâlde panel salt okunur olur."
                : $"{daysLeft} gün içinde havale ile ödeyin; aksi hâlde panel salt okunur olur.")
            .Paragraph(planName is null
                ? $"Merhaba, {brandName} için deneme süresi {TurkishSuffix.Locative(Day(periodStart))} bitti ve henüz plan seçilmedi. "
                    + "Planınızı seçince faturanız kesilir; havale ile ödeyebilirsiniz."
                : $"Merhaba, {brandName} için {Day(periodStart)} dönemine ait {planName} planı ödemesi henüz ulaşmadı. Havaleniz bekleniyor.")
            .Summary(EmailTone.Uyari, "Salt okunur olacağı tarih", Day(readOnlyOn), $"{daysLeft} gün kaldı")
            .Row("Bugün", $"Hatırlatma süresi · {graceDay}. gün")
            .Row(Day(readOnlyOn), "Panel salt okunur olur")
            .Row("Verileriniz", "Silinmez")
            .Paragraph("Salt okunurda randevularınızı görmeye devam edersiniz; yeni randevu, online rezervasyon ve SMS durur. "
                + "Ödeme tamamlanınca hepsi hemen geri açılır.")
            .Button(planName is null ? "Plan seç" : "Havale ile öde", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerSubscriptionPaymentFailed);
    }

    // Kural: bildirimler.md owner.credits_low ("{kalan} SMS kaldı, tahmini {gün} gün yeter"); EpostaKontor
    public static EmailMessage CreditsLow(string to, string brandName, int balance, int? daysLeft, Uri panel)
    {
        var remaining = $"{StaffText.Count(balance)} SMS";
        var preview = daysLeft is { } d
            ? $"Mevcut kullanımla yaklaşık {StaffText.Count(d)} gün yeter. Hatırlatmalar durmadan paket alın."
            : "Hatırlatmalar durmadan paket alın.";
        return new EmailBuilder("SMS kontörünüz azaldı", preview)
            .Paragraph($"Merhaba, {brandName} için SMS bakiyesi azaldı.")
            .Summary(EmailTone.Uyari, "Kalan", remaining, daysLeft is { } days ? $"tahmini {StaffText.Count(days)} gün yeter" : null)
            .Paragraph("Kontör biterse onay, hatırlatma ve bekleme listesi SMS'leri gönderilmez. "
                + "Uygulaması olan müşterilere push bildirimleri gitmeye devam eder.")
            .Button("Kontör paketi al", new Uri(panel, SubscriptionPath))
            .Build(to, $"SMS kontörünüz azaldı: {remaining} kaldı", NotificationEvents.OwnerCreditsLow);
    }

    // Kural: bildirimler.md owner.payment_notice_matched (T-124); tasarım EpostaA1Abonelik, EpostaA1Kontor
    public static EmailMessage PaymentNoticeMatched(string to, string brandName, int? credits, Uri panel)
    {
        const string title = "Havaleniz eşleşti";
        var builder = credits is { } added
            ? new EmailBuilder(title, $"{StaffText.Count(added)} SMS kontörü hesabınıza eklendi.")
                .Paragraph($"Merhaba, {brandName} için bildirdiğiniz kontör havalesi OMVILA hesabındaki hareketle eşleşti.")
                .Summary(EmailTone.Marka, "Eklenen", $"{StaffText.Count(added)} SMS", "Kontör hesabınıza eklendi")
            : new EmailBuilder(title, "Abonelik ödemeniz alındı; aboneliğiniz aktif.")
                .Paragraph($"Merhaba, {brandName} için bildirdiğiniz abonelik havalesi OMVILA hesabındaki hareketle eşleşti. "
                    + "Faturanızı Abonelik sayfasında görebilirsiniz.")
                .Summary(EmailTone.Marka, "Abonelik durumu", "Aktif", "Abonelik ödemeniz alındı");
        return builder.Button("Aboneliği aç", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerPaymentNoticeMatched);
    }

    // Kural: bildirimler.md owner.payment_notice_not_found (T-124): platformun notu eklenir, salon yeniden bildirebilir; EpostaA2
    public static EmailMessage PaymentNoticeNotFound(string to, string brandName, string? message, Uri panel)
    {
        const string title = "Havaleniz bulunamadı";
        var builder = new EmailBuilder(title, "Bildirdiğiniz havale OMVILA hesabında görünmüyor.")
            .Paragraph($"Merhaba, {brandName} için bildirdiğiniz havaleyi OMVILA hesabındaki hareketler arasında bulamadık.");
        if (message is not null)
        {
            builder.Note(message, TeamNote);
        }

        return builder.Paragraph("Dekontu ve açıklama kodunu kontrol edip havaleyi yeniden bildirebilirsiniz. Abonelik durumunuz değişmedi.")
            .Button("Yeniden bildir", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerPaymentNoticeNotFound);
    }

    // Kural: bildirimler.md owner.payment_notice_rejected (T-124): platformun notu eklenir; EpostaA3
    public static EmailMessage PaymentNoticeRejected(string to, string brandName, string message, Uri panel)
    {
        const string title = "Havale bildiriminiz reddedildi";
        return new EmailBuilder(title, "Bildirim yinelenen veya geçersiz bulundu.")
            .Paragraph($"Merhaba, {brandName} için gönderdiğiniz havale bildirimi işleme alınmadı.")
            .Summary(EmailTone.Uyari, "Bildirim durumu", "Reddedildi")
            .Note(message, TeamNote)
            .Paragraph("Ödemeniz henüz eşleşmediyse havaleyi doğru açıklama koduyla yeniden bildirebilirsiniz.")
            .Button("Aboneliği aç", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerPaymentNoticeRejected);
    }

    // Kural: bildirimler.md § E-posta owner.sms_sender_approved / owner.sms_sender_rejected (T-124); EpostaA4, EpostaA5
    public static EmailMessage SmsSenderDecided(string to, string brandName, string senderName, bool approved, string? reason, Uri panel)
    {
        var title = approved ? "SMS gönderen adınız onaylandı" : "SMS gönderen adınız onaylanmadı";
        EmailBuilder builder;
        if (approved)
        {
            builder = new EmailBuilder(title, $"SMS'leriniz bundan sonra {senderName} adıyla gider.")
                .Paragraph($"Merhaba, {brandName} için başvurduğunuz gönderen adı onaylandı. Müşterilerinize giden SMS'ler bundan sonra bu adla gider.")
                .Summary(EmailTone.Marka, "Onaylanan gönderen adı", senderName)
                .Paragraph("Onay, hatırlatma, kapora ve bekleme listesi SMS'lerinin hepsi bu adla gider. Gönderen adı yanıt kabul etmez.");
        }
        else
        {
            builder = new EmailBuilder(title, "Önceki gönderen adınız kullanılmaya devam ediyor.")
                .Paragraph($"Merhaba, {brandName} için başvurduğunuz {senderName} gönderen adı onaylanmadı. SMS'leriniz önceki adla gitmeye devam ediyor.")
                .Summary(EmailTone.Uyari, "Başvurduğunuz ad", senderName, "Onaylanmadı");
            if (!string.IsNullOrWhiteSpace(reason))
            {
                builder.Note(reason, "Neden");
            }

            builder.Paragraph("Adı düzeltip Ayarlar → Bildirimler ve SMS'ten yeniden başvurabilirsiniz.");
        }

        return builder.Button("Ayarları aç", new Uri(panel, SmsSettingsPath))
            .Build(to, title, approved ? NotificationEvents.OwnerSmsSenderApproved : NotificationEvents.OwnerSmsSenderRejected);
    }

    // Kural: brif C2 (salt okunur oldu; durum-makinesi.md § 8 PastDue → ReadOnly); tasarım EpostaC2SaltOkunur
    public static EmailMessage ReadOnly(
        string to, string brandName, LocalDate today, LocalDate cancelsOn, string transferCode, string? accountHolder, string? iban, int matchDays, Uri panel)
    {
        const string title = "Paneliniz salt okunur";
        var daysLeft = Math.Max(0, Period.DaysBetween(today, cancelsOn));
        var builder = new EmailBuilder(title, "Yeni randevu, online rezervasyon ve SMS durdu. Ödeme gelince hemen açılır.")
            .Paragraph($"Merhaba, {brandName} için abonelik ödemesine tanınan süre doldu. Ödeme eşleştiği anda paneliniz yeniden açılır.")
            .Summary(EmailTone.Uyari, "İptale kalan süre", $"{daysLeft} gün", $"Ödeme gelmezse abonelik {Day(cancelsOn)} tarihinde iptal edilir.")
            .Row("Duranlar", "Yeni randevu, online rezervasyon, SMS gönderimi")
            .Row("Sürenler", "Mevcut randevuları görme, verileriniz ve müşteri kartları");
        if (accountHolder is not null && iban is not null)
        {
            builder.Row("Alıcı", accountHolder).Row("IBAN", iban);
        }

        return builder.Row("Açıklama kodu", transferCode)
            .Note($"Açıklama koduna başka bir şey eklemeyin. Havale {matchDays} iş günü içinde eşleştirilir.")
            .Button("Havale ile öde", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerSubscriptionReadOnly);
    }

    // Kural: brif C3 (salt okunurdan önceki son hatırlatma); tasarım EpostaC3SonGun
    public static EmailMessage ReadOnlySoon(string to, string brandName, LocalDate today, LocalDate readOnlyOn, string transferCode, Uri panel)
    {
        var daysLeft = Math.Max(1, Period.DaysBetween(today, readOnlyOn));
        var title = daysLeft == 1 ? "Paneliniz yarın salt okunur olacak" : $"Paneliniz {daysLeft} gün sonra salt okunur olacak";
        return new EmailBuilder(title, $"Ödeme gelmezse {Day(readOnlyOn)} tarihinde yeni randevu, online rezervasyon ve SMS durur.")
            .Paragraph($"Merhaba, {brandName} için abonelik ödemesi henüz eşleşmedi.")
            .Summary(EmailTone.Uyari, "Salt okunur olacağı tarih", Day(readOnlyOn), "Yeni randevu, online rezervasyon ve SMS durur.")
            .Row("Açıklama kodu", transferCode)
            .Paragraph("Havaleyi bugün yaparsanız panel kesintisiz açık kalır. Alıcı ve IBAN bilgisi Abonelik sayfasında.")
            .Button("Havale ile öde", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerSubscriptionReadOnlySoon);
    }

    // Kural: brif C4 (abonelik iptal; durum-makinesi.md § 8 ReadOnly → Cancelled, veri silinmez, arşiv CancelledArchiveDays sonra)
    // Kapatma talebiyle iptalde (R1, T-179) neden cümlesi değişir; gerisi aynıdır.
    public static EmailMessage Cancelled(string to, string brandName, LocalDate archivesOn, Uri panel, bool onRequest = false)
    {
        const string title = "OMVILA aboneliğiniz iptal edildi";
        var reason = onRequest ? "işletmeyi kapatma talebiniz üzerine" : "ödeme gelmediği için";
        return new EmailBuilder(title, $"Hesabınız {Day(archivesOn)} tarihinde arşivlenecek. O güne kadar verilerinizi indirebilirsiniz.")
            .Paragraph($"Merhaba, {brandName} aboneliği {reason} iptal edildi. Rezervasyon bağlantınız kapandı.")
            .Summary(EmailTone.Uyari, "Hesabın arşivleneceği tarih", Day(archivesOn), "Bu tarihe kadar verilerinizi dışa aktarabilirsiniz.")
            .Row("Verileri dışa aktarma", "Açık · CSV olarak")
            .Row("Dosyalar", "Müşteriler, randevular, ödemeler")
            .Button("Verileri dışa aktar", new Uri(panel, DataExportPath))
            .Build(to, title, NotificationEvents.OwnerSubscriptionCancelled);
    }

    // Kural: bildirimler.md § E-posta owner.brand_closure_requested (R1, T-179); buton yok
    public static EmailMessage BrandClosureRequested(string to, string brandName, Instant requestedUtc, int archiveAfterDays)
    {
        const string title = "İşletmenizi kapatma talebiniz alındı";
        var at = requestedUtc.InZone(DateTimeZoneProviders.Tzdb[Omvila.SharedKernel.PlatformDefaults.DefaultTimeZoneId]).LocalDateTime;
        return new EmailBuilder(title, "Talep sonuçlanana kadar işletmeniz açık kalır.")
            .Paragraph($"Merhaba, {brandName} için OMVILA İşletme'den gönderdiğiniz kapatma talebini aldık. OMVILA ekibi talebi inceleyip size bu adresten bilgi verecek.")
            .Summary(EmailTone.Notr, "Talep durumu", "İnceleniyor", $"Gönderildi: {at.ToString("d MMMM yyyy, HH:mm", Turkish)}")
            .Row("Abonelik", "Kapatılınca biter")
            .Row("Veriler", $"{archiveAfterDays} gün salt okunur ve dışa aktarılabilir, sonra arşiv")
            .Row("İşlem kayıtları", "Yasal saklama süresince kalır")
            .Paragraph("Vazgeçerseniz bu e-postayı yanıtlayın; talep kapatılmadan geri çekilir.")
            .Build(to, title, NotificationEvents.OwnerBrandClosureRequested);
    }

    // Kural: bildirimler.md § E-posta owner.brand_closure_rejected (R1, T-179)
    public static EmailMessage BrandClosureRejected(string to, string brandName, string message, Uri panel)
    {
        const string title = "İşletmenizi kapatma talebiniz sonuçlanmadı";
        return new EmailBuilder(title, "İşletmeniz açık; aboneliğiniz değişmedi.")
            .Paragraph($"Merhaba, {brandName} için gönderdiğiniz kapatma talebi işleme alınmadı.")
            .Summary(EmailTone.Uyari, "Talep durumu", "Sonuçlanmadı")
            .Note(message, TeamNote)
            .Paragraph("İşletmeniz açık; aboneliğiniz değişmedi. İsterseniz OMVILA İşletme'den yeniden talep gönderebilirsiniz.")
            .Button("Paneli aç", panel)
            .Build(to, title, NotificationEvents.OwnerBrandClosureRejected);
    }

    // Kural: brif C5 (arşivden önceki uyarı); tasarım EpostaC5Arsiv
    public static EmailMessage ArchiveSoon(string to, string brandName, LocalDate today, LocalDate archivesOn, Uri panel)
    {
        var daysLeft = Math.Max(1, Period.DaysBetween(today, archivesOn));
        var title = $"Hesabınız {daysLeft} gün sonra arşivlenecek";
        return new EmailBuilder(title, $"Verilerinizi {Day(archivesOn)} tarihine kadar indirebilirsiniz.")
            .Paragraph($"Merhaba, {brandName} hesabı {Day(archivesOn)} tarihinde arşivlenecek. Arşivlendikten sonra verilere panelden ulaşılamaz.")
            .Summary(EmailTone.Uyari, "Kalan süre", $"{daysLeft} gün", $"Arşiv tarihi: {Day(archivesOn)}")
            .Row("musteriler.csv", "Müşteri kartları")
            .Row("randevular.csv", "Randevular")
            .Row("odemeler.csv", "Tahsilatlar")
            .Button("Verileri dışa aktar", new Uri(panel, DataExportPath))
            .Build(to, title, NotificationEvents.OwnerSubscriptionArchiveSoon);
    }

    // Kural: brif C7 (havale bildirimi alındı; sonuç e-postaları owner.payment_notice_*); tasarım EpostaC7HavaleAlindi
    public static EmailMessage PaymentNoticeReceived(
        string to, string brandName, int? credits, long? amountMinor, string transferCode, bool hasReceipt, int matchDays, LocalDate today, Uri panel)
    {
        const string title = "Havale bildiriminiz alındı";
        var kind = credits is null ? "abonelik" : "kontör";
        var builder = new EmailBuilder(title, "OMVILA ekibi inceleyip size haber verecek.")
            .Paragraph($"Merhaba, {brandName} için bildirdiğiniz {kind} havalesini OMVILA ekibi inceleyip banka hareketiyle eşleştirecek.")
            .Summary(EmailTone.Marka, "Bildirim durumu", "İnceleniyor", $"En geç {matchDays} iş günü içinde yanıt verilir");
        if (credits is { } count)
        {
            builder.Row("Kontör", $"{StaffText.Count(count)} SMS");
        }

        if (amountMinor is { } amount)
        {
            builder.Row("Bildirilen tutar", StaffText.Amount(amount));
        }

        return builder.Row("Bildirim tarihi", Day(today))
            .Row("Açıklama kodu", transferCode)
            .Row("Dekont", hasReceipt ? "Eklendi" : "Eklenmedi")
            .Paragraph("Sonucu e-postayla bildireceğiz: havale eşleşti, bulunamadı ya da bildirim kapatıldı.")
            .Button("Aboneliği aç", new Uri(panel, SubscriptionPath))
            .Build(to, title, NotificationEvents.OwnerPaymentNoticeReceived);
    }

    // Kural: brif C8 (kontör bitti; günde en çok bir kez); tasarım EpostaC8KontorBitti
    public static EmailMessage CreditsExhausted(string to, string brandName, Uri panel) =>
        new EmailBuilder("SMS kontörünüz bitti", "Kontör yüklenene kadar müşterilerinize SMS gitmiyor. Push bildirimleri devam ediyor.")
            .Paragraph($"Merhaba, {brandName} için SMS bakiyesi bitti. Kontör yüklenene kadar müşterilerinize SMS gitmiyor.")
            .Summary(EmailTone.Uyari, "Kalan", "0 SMS", "SMS'ler gönderilmiyor")
            .Row("Gönderilmeyenler", "Onay, hatırlatma ve bekleme listesi SMS'leri")
            .Row("Devam edenler", "Uygulaması olan müşterilere push bildirimleri")
            .Paragraph("Kontör havalesinin açıklama kodu Abonelik sayfasında.")
            .Button("Kontör paketi al", new Uri(panel, SubscriptionPath))
            .Build(to, "SMS kontörünüz bitti; SMS'ler gönderilmiyor", NotificationEvents.OwnerCreditsExhausted);

    // Kural: brif C9 (haftalık özet; boş haftada sayı gösterilmez); tasarım EpostaC9Haftalik, EpostaC9Bos
    public static EmailMessage WeeklySummary(string to, string brandName, LocalDate weekStart, WeeklyFigures week, WeeklyFigures previous, Uri panel)
    {
        var range = $"{Day(weekStart)} – {Day(weekStart.PlusDays(6))}";
        if (week.IsEmpty)
        {
            return new EmailBuilder("Geçen hafta randevu yok", $"{range} haftasında randevu kaydı yok.")
                .Paragraph($"Merhaba, {brandName} için {range} haftasında randevu kaydı yok. Bu yüzden bu hafta sayı göstermiyoruz.")
                .Summary(EmailTone.Uyari, range, "Randevu yok", "Online ve panelden randevu kaydı yok")
                .Paragraph("Rezervasyon bağlantınızı Instagram profilinize ve Google işletme kaydınıza koymak ilk online randevuları getirir.")
                .Button("Raporları aç", new Uri(panel, ReportsPath))
                .Button("Bağlantıyı paylaş", new Uri(panel, BookingPagePath), primary: false)
                .Build(to, $"Geçen hafta {brandName}: randevu yok", NotificationEvents.OwnerWeeklySummary, WeeklyFooter);
        }

        var change = Change(week.Appointments, previous.Appointments);
        return new EmailBuilder($"Geçen hafta: {week.Appointments} randevu", $"{week.Completed} tamamlandı. Önceki haftaya göre {change}.")
            .Paragraph($"Merhaba, {brandName} için {range} haftasının özeti. Parantez içindeki sayılar önceki haftaya göre değişim.")
            .Summary(EmailTone.Marka, "Tamamlanan", StaffText.Count(week.Completed), $"{range} · önceki hafta {StaffText.Count(previous.Completed)}")
            .Row("Randevu", $"{StaffText.Count(week.Appointments)} ({Change(week.Appointments, previous.Appointments)})")
            .Row("Tamamlanan", $"{StaffText.Count(week.Completed)} ({Change(week.Completed, previous.Completed)})")
            .Row("Gelmeyen", $"{StaffText.Count(week.NoShows)} ({Change(week.NoShows, previous.NoShows)})")
            .Row("Net tahsilat", $"{StaffText.Amount(week.CollectedMinor)} ({MoneyChange(week.CollectedMinor, previous.CollectedMinor)})")
            .Button("Raporları aç", new Uri(panel, ReportsPath))
            .Build(to, $"Geçen hafta {brandName}: {StaffText.Count(week.Appointments)} randevu", NotificationEvents.OwnerWeeklySummary, WeeklyFooter);
    }

    // Kural: brif C10 (yanıtlanmayan talepler); tasarım EpostaC10Yanitsiz
    public static EmailMessage UnansweredRequests(string to, string brandName, LocalDate day, IReadOnlyList<UnansweredRequestRow> requests, Uri panel)
    {
        ArgumentNullException.ThrowIfNull(requests);
        var count = StaffText.Count(requests.Count);
        var names = requests.Select(r => r.CustomerShortName).Distinct(StringComparer.Ordinal).ToList();
        var who = names.Count switch
        {
            1 => names[0],
            2 or 3 => $"{string.Join(", ", names.Take(names.Count - 1))} ve {names[^1]}",
            _ => $"{string.Join(", ", names.Take(2))} ve {StaffText.Count(names.Count - 2)} kişi daha",
        };
        var builder = new EmailBuilder($"Dün {count} talep yanıtlanmadığı için iptal oldu", $"{who} talepleri onay süresinde yanıtlanmadı.")
            .Paragraph($"Merhaba, {brandName} için {Day(day)} tarihinde {count} randevu talebi onay süresinde yanıtlanmadı ve iptal oldu. "
                + "Müşterilere iptal bildirimi gitti.");
        foreach (var request in requests)
        {
            var services = request.Services.Length > 0 ? $"{request.Services} · " : string.Empty;
            builder.Row(request.CustomerShortName, $"{services}{SmsFormat.Date(request.Start.Date)} {SmsFormat.Time(request.Start.TimeOfDay)}");
        }

        return builder.Note("Onay süresini Ayarlar → Randevu kuralları bölümünden uzatabilir ya da talepleri onaysız alabilirsiniz.")
            .Button("Takvimi aç", new Uri(panel, CalendarPath))
            .Button("Ayarları aç", new Uri(panel, BookingRulesPath), primary: false)
            .Build(to, $"Dün {count} randevu talebi yanıtlanmadığı için iptal oldu", NotificationEvents.OwnerUnansweredRequests);
    }

    // Kural: brif C1 (hoş geldiniz; kurulum adımları sözleşme OnboardingChecklist); tasarım EpostaC1Hosgeldiniz
    public static EmailMessage Welcome(
        string to, string brandName, Uri bookingUrl, IReadOnlyList<OnboardingProgress> steps, LocalDate? trialEndsOn, Uri panel)
    {
        ArgumentNullException.ThrowIfNull(bookingUrl);
        ArgumentNullException.ThrowIfNull(steps);
        var remaining = steps.Count(s => !s.Done);
        var preview = remaining == 0
            ? "Rezervasyon bağlantınız hazır; kurulum tamam."
            : $"Rezervasyon bağlantınız hazır; ilk randevuyu almak için {StaffText.Count(remaining)} adım kaldı.";
        var title = $"{brandName} OMVILA'da";
        var builder = new EmailBuilder(title, preview)
            .Paragraph("Merhaba, hesabınız açıldı ve rezervasyon bağlantınız hazır. Kalan adımları tamamladığınızda müşterileriniz online randevu alabilir.")
            .Summary(EmailTone.Marka, "Rezervasyon bağlantınız", bookingUrl.Host + bookingUrl.AbsolutePath.TrimEnd('/'),
                "Instagram profilinize, Google işletme kaydınıza ve vitrine koyun.");
        foreach (var step in steps)
        {
            builder.Row(StepName(step.Step), step.Done ? "Tamam" : "Bekliyor");
        }

        if (trialEndsOn is { } end)
        {
            builder.Row("Deneme süresi", $"{Day(end)} tarihine kadar");
        }

        return builder.Button("Paneli aç", panel)
            .Button("Bağlantıyı paylaş", new Uri(panel, BookingPagePath), primary: false)
            .Build(to, title, NotificationEvents.OwnerWelcome);
    }

    // Kural: brif C11 (Google Takvim bağlantısı koptu; durum-makinesi.md § CalendarLink → TokenExpired); tasarım EpostaC11Takvim
    public static EmailMessage CalendarDisconnected(string to, string brandName, string staffName, string? accountMasked, LocalDateTime since, Uri panel)
    {
        var title = $"{staffName} için Google Takvim bağlantısı koptu";
        var builder = new EmailBuilder(title, $"{staffName} için randevular Google Takvim'e aktarılmıyor.")
            .Paragraph($"Merhaba, {brandName} için {staffName} kişisinin Google hesabıyla kurulan bağlantının süresi doldu. OMVILA'daki randevular etkilenmedi.")
            .Summary(EmailTone.Uyari, "Bağlantı durumu", "Koptu", $"{Day(since.Date)} {SmsFormat.Time(since.TimeOfDay)} itibarıyla",
                "Bu andan sonraki randevular Google Takvim'e aktarılmıyor.")
            .Row("Personel", staffName);
        if (accountMasked is not null)
        {
            builder.Row("Google hesabı", accountMasked);
        }

        return builder.Row("Aktarım", "Tek yönlü · OMVILA'dan Google'a")
            .Paragraph("Bağlantıyı personelin kendi Google hesabıyla yeniden kurması gerekiyor. Personel sayfasında bağlantı durumunu görebilirsiniz.")
            .Button("Personeli aç", new Uri(panel, StaffPath))
            .Build(to, title, NotificationEvents.OwnerCalendarDisconnected);
    }

    private static string StepName(OnboardingStep step) => step switch
    {
        OnboardingStep.BusinessCreated => "İşletme",
        OnboardingStep.WorkingHours => "Çalışma saatleri",
        OnboardingStep.Services => "Hizmetler",
        OnboardingStep.Staff => "Personel",
        OnboardingStep.ShareBookingLink => "Bağlantıyı paylaşma",
        _ => step.ToString(),
    };

    private static string Change(long current, long previous) => (current - previous) switch
    {
        0 => "değişmedi",
        > 0 and var d => $"+{StaffText.Count((int)d)}",
        var d => $"−{StaffText.Count((int)-d)}",
    };

    private static string MoneyChange(long current, long previous) => (current - previous) switch
    {
        0 => "değişmedi",
        > 0 and var d => $"+{StaffText.Amount(d)}",
        var d => $"−{StaffText.Amount(-d)}",
    };

    private static string Day(LocalDate date) => date.ToString("d MMMM", Turkish);
}
