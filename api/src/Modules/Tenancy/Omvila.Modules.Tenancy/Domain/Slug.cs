using System.Diagnostics.CodeAnalysis;
using System.Text.RegularExpressions;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Rezervasyon bağlantı adı: <c>omvila.com.tr/{slug}</c> (alan-modeli.md § Brand). Küçük harf, <c>[a-z0-9-]</c>,
/// 3–60 karakter (sözleşme BookingPageSettingsUpdate.slug); ayrılmış adlar kullanılamaz.
/// </summary>
internal sealed partial record Slug
{
    public const int MinLength = 3;
    public const int MaxLength = 60;

    // dilim-01 § Alan kuralları: r, b, d, api, giris, kayit, admin, panel, www… Kısa bağlantı ve site yolları. Tanıtım
    // sitesi aynı alan adını paylaşır (deploy/production/Caddyfile § kok-yollari): onun üst düzey yolları da burada
    // olmalı (scripts/check_kok_yollari.py denetler). Müşteri uygulaması derin bağlantıda aynı yolları kendi ekranlarına
    // eşler (mobile/musteri lib/app/router.dart Routes): o adlar da salon adı olamaz.
    private static readonly HashSet<string> ReservedNames = new(StringComparer.Ordinal)
    {
        "r", "b", "d", "api", "giris", "kayit", "admin", "panel", "www",
        "app", "health", "openapi", "static", "assets", "destek", "yardim", "iletisim",
        "gizlilik", "kosullar", "kvkk", "fiyatlar", "blog", "omvila",
        "yasal", "yakinda", "ekranlar", "imza",
        "kapora", "kuafor", "berber", "guzellik-merkezi", "spa-masaj", "diyetisyen", "musteriler",
        "dovme-piercing", "pet-kuaforu", "kisisel-antrenor", "ozel-ders", "fotograf-studyosu", "danismanlik",
        "rehber",
        "acilis", "bildirim-izni", "paketler", "profil", "randevu-al", "bildirimler", "odemeler", "izinler",
        "hesap-sil", "hesap-silindi",
    };

    private Slug(string value) => Value = value;

    public string Value { get; }

    public static bool IsReserved(string value) => ReservedNames.Contains(value);

    /// <summary>Biçim ve ayrılmış ad denetimi. Hata kodu: biçim için invalid_format, ayrılmış ad için slug_unavailable.</summary>
    public static Result<Slug> Create(string? value)
    {
        if (value is null || !Pattern().IsMatch(value))
        {
            return Error.Validation("slug", "invalid_format");
        }

        return IsReserved(value) ? Error.Conflict(ErrorCodes.SlugUnavailable) : new Slug(value);
    }

    public static bool TryCreate(string? value, [NotNullWhen(true)] out Slug? slug)
    {
        var result = Create(value);
        slug = result.IsSuccess ? result.Value : null;
        return slug is not null;
    }

    public override string ToString() => Value;

    [GeneratedRegex("^[a-z0-9-]{3,60}$", RegexOptions.CultureInvariant, matchTimeoutMilliseconds: 100)]
    private static partial Regex Pattern();
}
