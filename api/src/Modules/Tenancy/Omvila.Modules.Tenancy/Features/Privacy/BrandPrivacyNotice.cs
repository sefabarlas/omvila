using System.Globalization;
using NodaTime;
using Omvila.Modules.Tenancy.Domain;

namespace Omvila.Modules.Tenancy.Features.Privacy;

/// <summary>
/// Müşterinin gördüğü aydınlatma metni: salon "Standart metin" kullanıyorsa OMVILA standart metni (sürüm
/// "Legal:StandardPrivacyNoticeVersion"), "Kendi metnimi kullan" seçiliyse salonun metni. Salonun metninin sürümü son güncelleme
/// anından türer ("salon-" + UTC yyyyMMddHHmm), böylece metin her değiştiğinde randevu kaydındaki sürüm de değişir.
/// Sürüm randevu ve bekleme isteklerinde privacyNoticeVersion olarak saklanır (ispat).
/// </summary>
internal static class BrandPrivacyNotice
{
    public static string Version(BrandSettings settings, PrivacyNoticeOptions options) =>
        Custom(settings) is { } c ? CustomVersion(c.UpdatedUtc) : options.StandardPrivacyNoticeVersion;

    public static ResolvedPrivacyNotice Resolve(Domain.Brand brand, BrandSettings settings, PrivacyNoticeOptions options, DateTimeZone zone)
    {
        if (Custom(settings) is { } custom)
        {
            return new(CustomVersion(custom.UpdatedUtc), custom.UpdatedUtc.InZone(zone).Date, custom.Text);
        }

        return new(
            options.StandardPrivacyNoticeVersion,
            options.UpdatedOn!.Value,
            StandardPrivacyNotice.Render(brand.Name, brand.LegalName, brand.Email, brand.Phone, settings.TransactionRetentionYears));
    }

    private static (string Text, Instant UpdatedUtc)? Custom(BrandSettings s) =>
        string.Equals(s.PrivacyNoticeMode, PrivacySettingsRules.Custom, StringComparison.Ordinal)
        && !string.IsNullOrWhiteSpace(s.CustomPrivacyNoticeText)
        && s.CustomPrivacyNoticeUpdatedUtc is { } updated
            ? (s.CustomPrivacyNoticeText, updated)
            : null;

    private static string CustomVersion(Instant updatedUtc) =>
        "salon-" + updatedUtc.InUtc().ToString("yyyyMMddHHmm", CultureInfo.InvariantCulture);
}
