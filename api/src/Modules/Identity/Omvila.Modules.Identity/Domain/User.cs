using NodaTime;

namespace Omvila.Modules.Identity.Domain;

/// <summary>
/// Salon çalışanı veya OMVILA ekibi (alan-modeli.md § User). Giriş yalnız telefon + SMS koduyla; şifre yok.
/// Küreseldir (brand_id yok); markadaki rolü <see cref="UserMembership"/>'tedir.
/// </summary>
internal sealed class User
{
    private User()
    {
    }

    /// <summary>Anonim telefonun öneki (gerçek E.164 numarası +0 ile başlamaz).</summary>
    public const string AnonymizedPhonePrefix = "+000";

    public Guid Id { get; private set; }

    public string PhoneE164 { get; private set; } = string.Empty;

    /// <summary>
    /// Görünen ad. İşletme sahibinde kayıt ekranındaki "Adınız soyadınız" (T-130), personelde davetteki ad. T-130'dan
    /// önce açılmış hesaplarda boş olabilir.
    /// </summary>
    public string? FullName { get; private set; }

    public string LanguageCode { get; private set; } = "tr";

    public bool IsActive { get; private set; } = true;

    /// <summary>Doluysa platform kullanıcısıdır (OMVILA ekibi; K3) ve marka üyeliği olamaz (alan-modeli.md § User).</summary>
    public PlatformRole? PlatformRole { get; private set; }

    public Instant CreatedUtc { get; private set; }

    public Instant? LastLoginUtc { get; private set; }

    /// <summary>Kapatılan ilk giriş ipuçları (<see cref="HintKey"/> adları; T-184). Markadan bağımsızdır.</summary>
    public string[] SeenHints { get; private set; } = [];

    public static User Create(Guid id, string phoneE164, string? fullName, Instant now) => new()
    {
        Id = id,
        PhoneE164 = phoneE164,
        FullName = string.IsNullOrWhiteSpace(fullName) ? null : fullName.Trim(),
        CreatedUtc = now,
    };

    public void RecordLogin(Instant now) => LastLoginUtc = now;

    /// <summary>İpucunu görüldü olarak işaretler; zaten işaretliyse değişiklik yapmaz ve false döner.</summary>
    public bool MarkHintSeen(HintKey hint)
    {
        var name = hint.ToString();
        if (SeenHints.Contains(name, StringComparer.Ordinal))
        {
            return false;
        }

        SeenHints = [.. SeenHints, name];
        return true;
    }

    /// <summary>Kullanıcının kendi yazdığı ad (kayıt ekranı, T-130). Kurallar <see cref="PersonName"/>'dedir.</summary>
    public void Rename(string fullName)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(fullName);
        FullName = fullName.Trim();
    }

    /// <summary>
    /// Hesabı sil (R1, manageDeleteAccount): telefon ve ad silinir, hesap pasifleşir. Telefon benzersiz kaldığı için kimlikten türetilen
    /// "+000…" değeri yazılır (müşteri anonimleştirmesiyle aynı önek); aynı numara sonradan yeni hesap açabilir.
    /// </summary>
    public void Anonymize()
    {
        PhoneE164 = AnonymizedPhonePrefix + Convert.ToHexStringLower(System.Security.Cryptography.SHA256.HashData(Id.ToByteArray()))[..12];
        FullName = null;
        IsActive = false;
        SeenHints = [];
    }

    /// <summary>Platform kullanıcısı (sunucu komutuyla; K2). Ad verilirse güncellenir; hesap etkinleşir.</summary>
    public void AssignPlatformRole(PlatformRole role, string? fullName)
    {
        PlatformRole = role;
        IsActive = true;
        if (!string.IsNullOrWhiteSpace(fullName))
        {
            FullName = fullName.Trim();
        }
    }
}
