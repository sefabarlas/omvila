using System.Globalization;
using NodaTime;
using Omvila.Infrastructure.Email;
using Omvila.Modules.Identity.Contracts;
using Omvila.Modules.Notifications.Contracts;
using Omvila.SharedKernel;

namespace Omvila.Modules.Notifications.Templates;

/// <summary>
/// OMVILA ekibine giden işletim alarmları (bildirimler.md § E-posta "OMVILA ekibine"; T-167; görünüm <see cref="EmailBuilder"/>).
/// İşletmeye gitmez, panel bağlantısı ve kişisel veri taşımaz. Saat OMVILA takviminde (Europe/Istanbul).
/// </summary>
internal static class OpsEmailTemplates
{
    public const string Footer = "OMVILA · Platform işletim uyarısı. Adres Platform:OpsAlertEmail ayarındadır.";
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
}
