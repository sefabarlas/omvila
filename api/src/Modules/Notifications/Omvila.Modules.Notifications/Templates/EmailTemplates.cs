using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Notifications.Contracts;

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
    private const string TeamNote = "OMVILA ekibinin notu";
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    // Kural: bildirimler.md owner.trial_ending; tasarım EpostaDeneme
    public static EmailMessage TrialEnding(
        string to, string brandName, string planName, int trialDays, LocalDate trialEndsOn, int daysLeft, int graceDays, Uri panel)
    {
        var title = $"Deneme sürenizin bitmesine {daysLeft} gün kaldı";
        return new EmailBuilder(title, "Havale ile ödeyin; online randevularınız kesintisiz devam etsin.")
            .Paragraph($"Merhaba, {brandName} için {trialDays} günlük deneme süresi {TurkishSuffix.Locative(Day(trialEndsOn))} bitiyor. "
                + $"Havale ile ödeyerek {planName} planıyla devam edebilirsiniz.")
            .Summary(EmailTone.Uyari, "Deneme bitişi", Day(trialEndsOn), $"{daysLeft} gün kaldı")
            .Button("Havale ile öde", new Uri(panel, SubscriptionPath))
            .Note($"Ödeme yapılmazsa {graceDays} günlük hatırlatma süresi başlar. Sonra panel salt okunur olur ve online randevu kapanır. "
                + "Verileriniz silinmez.")
            .Build(to, title, NotificationEvents.OwnerTrialEnding);
    }

    // Kural: bildirimler.md owner.subscription_payment_failed ("{gün} gün içinde … havale ile ödeyin; {tarih} salt okunur"); EpostaOdemeHata
    public static EmailMessage PaymentFailed(
        string to, string brandName, string planName, LocalDate periodStart, LocalDate today, LocalDate readOnlyOn, int graceDay, Uri panel)
    {
        const string title = "Abonelik ödemeniz alınamadı";
        var daysLeft = Math.Max(0, Period.DaysBetween(today, readOnlyOn));
        return new EmailBuilder(title, $"{daysLeft} gün içinde havale ile ödeyin; aksi hâlde panel salt okunur olur.")
            .Paragraph($"Merhaba, {brandName} için {Day(periodStart)} dönemine ait {planName} planı ödemesi henüz ulaşmadı. Havaleniz bekleniyor.")
            .Summary(EmailTone.Uyari, "Salt okunur olacağı tarih", Day(readOnlyOn), $"{daysLeft} gün kaldı")
            .Row("Bugün", $"Hatırlatma süresi · {graceDay}. gün")
            .Row(Day(readOnlyOn), "Panel salt okunur olur")
            .Row("Verileriniz", "Silinmez")
            .Paragraph("Salt okunurda randevularınızı görmeye devam edersiniz; yeni randevu, online rezervasyon ve SMS durur. "
                + "Ödeme tamamlanınca hepsi hemen geri açılır.")
            .Button("Havale ile öde", new Uri(panel, SubscriptionPath))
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

    private static string Day(LocalDate date) => date.ToString("d MMMM", Turkish);
}
