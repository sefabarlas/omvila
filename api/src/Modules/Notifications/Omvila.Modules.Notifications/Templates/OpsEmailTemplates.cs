using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.Modules.Platform.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// OMVILA ekibine giden e-postalar (bildirimler.md § E-posta "OMVILA ekibine"; görünüm <see cref="EmailBuilder"/>): işletim
/// alarmları (T-167; panel bağlantısı ve kişisel veri yok) ve iş bildirimleri (T-180; platform paneli bağlantısı, kayıtta sahibin
/// adı ve telefonu). İşletmeye gitmez. Saat OMVILA takviminde (Europe/Istanbul).
/// </summary>
internal static class OpsEmailTemplates
{
    public const string Footer = "OMVILA · Platform işletim uyarısı. Adres Platform:OpsAlertEmail ayarındadır.";
    public const string TeamFooter = "OMVILA · Ekip bildirimi. Adres Platform:OpsAlertEmail ayarındadır.";
    private static readonly CultureInfo Turkish = CultureInfo.GetCultureInfo("tr-TR");

    // Kural: T-167 (ürün sahibi kararı 2026-12-07): saatlik ve günlük OTP SMS bütçesi, uyarı eşiğinde ve dolunca bir kez
    public static EmailMessage OtpBudget(string to, OtpBudgetAlertRaised alert)
    {
        ArgumentNullException.ThrowIfNull(alert);
        var window = alert.Window == OtpBudgetWindow.Hour ? "Son 1 saat" : "Son 24 saat";
        var figure = $"{StaffText.Count(alert.Count)} / {StaffText.Count(alert.Limit)}";
        var at = alert.OccurredUtc.InZone(DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).LocalDateTime;
        var full = alert.Level == OtpBudgetLevel.Limit;
        var title = full ? "Doğrulama kodu SMS bütçesi doldu" : "Doğrulama kodu SMS bütçesi uyarı eşiğinde";
        var preview = full
            ? $"{window.ToLower(Turkish)} içinde {figure} kod gönderildi; yeni kod istekleri reddediliyor."
            : $"{window.ToLower(Turkish)} içinde {figure} kod gönderildi.";
        var builder = new EmailBuilder(title, preview)
            .Paragraph(full
                ? "Platform genelinde gönderilen doğrulama kodu sayısı sınıra ulaştı. Pencereden eski kodlar çıkana kadar yeni kod istekleri "
                    + "429 ile reddediliyor: salon girişi, müşteri uygulaması girişi ve rezervasyon sayfası doğrulaması etkilenir."
                : "Platform genelinde gönderilen doğrulama kodu sayısı uyarı eşiğine ulaştı. Sınır dolarsa yeni kod istekleri bir süre "
                    + "429 ile reddedilir.")
            .Summary(EmailTone.Uyari, "Gönderilen kod", figure, window)
            .Row("Pencere", window)
            .Row("Zaman", $"{at.Date.ToString("d MMMM yyyy", Turkish)} {SmsFormat.Time(at.TimeOfDay)}")
            .Note("Olağan dışı trafik olabilir. İstek kaynaklarını ve SMS sağlayıcısının gönderim raporunu kontrol edin. "
                + "Sınırlar Auth:Otp ayarlarındadır (GlobalMaxPerHour, GlobalMaxPerDay).");
        return builder.Build(to, $"{title}: {window.ToLower(Turkish)} {figure}", NotificationEvents.OpsOtpBudget, Footer);
    }

    // Kural: T-180 (ürün sahibi kararı 2026-12-19): yeni kayıt; sahibin adı ve telefonu yazılır, ekip arar
    public static EmailMessage BrandSignedUp(string to, BrandSignedUp signup, string? industry, BrandOwnerInfo? owner, Uri? brandLink)
    {
        ArgumentNullException.ThrowIfNull(signup);
        var title = $"Yeni işletme kaydı: {signup.BrandName}";
        var builder = new EmailBuilder(title, "Deneme süresi başladı.")
            .Paragraph($"{signup.BrandName} OMVILA'ya kaydoldu; deneme süresi başladı.")
            .Row("İşletme", signup.BrandName)
            .Row("Sektör", industry ?? signup.IndustryCode);
        if (owner is not null)
        {
            builder.Row("Sahibi", owner.FullName);
            builder.Row("Telefon", PhoneNumber.TryParse(owner.PhoneE164, out var phone) ? phone.Display : owner.PhoneE164);
        }

        builder.Row("Kayıt anı", At(signup.SignedUpUtc));
        AddButton(builder, "Markayı aç", brandLink);
        return builder.Build(to, title, NotificationEvents.OpsBrandSignedUp, TeamFooter);
    }

    // Kural: T-180: havale bildirimi onay kuyruğunda; telefon, dekont adı ve gönderen adı yazılmaz
    public static EmailMessage PaymentNoticeSubmitted(string to, string brandName, PaymentNoticeSubmitted notice, Uri? noticeLink)
    {
        ArgumentNullException.ThrowIfNull(notice);
        var title = $"Havale bildirimi: {brandName}";
        var builder = new EmailBuilder(title, "Onay kuyruğunda eşleştirme bekliyor.")
            .Paragraph($"{brandName} havale bildirdi. Bildirim onay kuyruğunda eşleştirme bekliyor.")
            .Row("İşletme", brandName)
            .Row("Amaç", notice.Credits is { } credits ? $"Kontör ({StaffText.Count(credits)} SMS)" : "Abonelik");
        if (notice.AmountMinor is { } amount)
        {
            builder.Row("Beklenen tutar", StaffText.Amount(amount));
        }

        builder.Row("Açıklama kodu", notice.TransferCode)
            .Row("Dekont", notice.HasReceipt ? "Eklendi" : "Eklenmedi")
            .Row("Eşleştirme süresi", $"{notice.MatchBusinessDays} iş günü");
        AddButton(builder, "Bildirimi aç", noticeLink);
        return builder.Build(to, title, NotificationEvents.OpsPaymentNoticeSubmitted, TeamFooter);
    }

    // Kural: T-180: SMS gönderen adı başvurusu onay kuyruğunda
    public static EmailMessage SmsSenderRequested(string to, string brandName, string senderName, Uri? queueLink)
    {
        var title = $"SMS başlığı başvurusu: {brandName}";
        var builder = new EmailBuilder(title, "Onay kuyruğunda karar bekliyor.")
            .Paragraph($"{brandName} SMS gönderen adı için başvurdu. Başvuru onay kuyruğunda karar bekliyor.")
            .Row("İşletme", brandName)
            .Row("İstenen ad", senderName);
        AddButton(builder, "Onay kuyruğunu aç", queueLink);
        return builder.Build(to, title, NotificationEvents.OpsSmsSenderRequested, TeamFooter);
    }

    // Kural: T-180, T-179 (3): işletmeyi kapatma talebi onay kuyruğunda
    public static EmailMessage BrandClosureRequested(string to, string brandName, BrandClosureRequested request, Uri? queueLink)
    {
        ArgumentNullException.ThrowIfNull(request);
        var title = $"İşletmeyi kapatma talebi: {brandName}";
        var builder = new EmailBuilder(title, "Onay kuyruğunda karar bekliyor.")
            .Paragraph($"{brandName} sahibi işletmeyi kapatma talebi gönderdi. Talep onay kuyruğunda karar bekliyor.")
            .Row("İşletme", brandName)
            .Row("Talep anı", At(request.RequestedUtc))
            .Row("İşletme e-postası", string.IsNullOrWhiteSpace(request.NotifyEmail) ? "Yok" : "Var");
        if (string.IsNullOrWhiteSpace(request.NotifyEmail))
        {
            builder.Note("İşletmenin e-postası yok; kararı sahibe telefonla bildirin.");
        }

        AddButton(builder, "Onay kuyruğunu aç", queueLink);
        return builder.Build(to, title, NotificationEvents.OpsBrandClosureRequested, TeamFooter);
    }

    private static void AddButton(EmailBuilder builder, string label, Uri? link)
    {
        if (link is not null)
        {
            builder.Button(label, link);
        }
    }

    private static string At(Instant at)
    {
        var local = at.InZone(DateTimeZoneProviders.Tzdb[PlatformDefaults.DefaultTimeZoneId]).LocalDateTime;
        return $"{local.Date.ToString("d MMMM yyyy", Turkish)} {SmsFormat.Time(local.TimeOfDay)}";
    }
}
