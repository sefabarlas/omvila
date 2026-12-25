using NodaTime;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Kiracı (alan-modeli.md § Brand). Salon tarafında "İşletme". Sektör sözleşmedeki industryCode ile tutulur.
/// </summary>
internal sealed class Brand
{
    private Brand()
    {
    }

    public Guid Id { get; private set; }

    public string Name { get; private set; } = string.Empty;

    public string Slug { get; private set; } = string.Empty;

    public string IndustryCode { get; private set; } = string.Empty;

    public BrandStatus Status { get; private set; }

    /// <summary>Askıya alındığı an; yalnız Suspended'da dolu (T-189).</summary>
    public Instant? SuspendedUtc { get; private set; }

    /// <summary>Yeniden açılınca dönülecek durum (Onboarding / Active); yalnız Suspended'da dolu.</summary>
    public BrandStatus? StatusBeforeSuspension { get; private set; }

    /// <summary>Salona yazılan not; salon tarafında yalnız Owner görür. İç neden denetim kaydındadır.</summary>
    public string? MessageToBrand { get; private set; }

    public string? ShortDescription { get; private set; }

    public string? LogoUrl { get; private set; }

    public string? Phone { get; private set; }

    public string? Email { get; private set; }

    public string? Instagram { get; private set; }

    public string? Website { get; private set; }

    public string? LegalName { get; private set; }

    public string? TaxOffice { get; private set; }

    public string? TaxNumber { get; private set; }

    public string DefaultCurrencyCode { get; private set; } = string.Empty;

    public Instant CreatedUtc { get; private set; }

    /// <summary>İşletme bilgileri (AyarlarIsletme). Değerler uçta doğrulanmıştır; telefon E.164.</summary>
    public void UpdateProfile(BrandProfile profile)
    {
        ArgumentNullException.ThrowIfNull(profile);
        Name = profile.Name.Trim();
        IndustryCode = profile.IndustryCode;
        ShortDescription = profile.ShortDescription;
        Phone = profile.Phone;
        Email = profile.Email;
        Instagram = profile.Instagram;
        Website = profile.Website;
        LegalName = profile.LegalName;
        TaxOffice = profile.TaxOffice;
        TaxNumber = profile.TaxNumber;
    }

    /// <summary>Brand.LogoUrl sütun uzunluğu (alan-modeli.md § Brand).</summary>
    public const int LogoUrlMaxLength = 500;

    /// <summary>
    /// Yeni logonun herkese açık adresi (T-159 (3): her yüklemede yeni adres). Önceki adresi döner; eski dosya hemen silinmez.
    /// </summary>
    public string? SetLogo(Uri logoUrl)
    {
        ArgumentNullException.ThrowIfNull(logoUrl);
        if (!logoUrl.IsAbsoluteUri || logoUrl.AbsoluteUri.Length > LogoUrlMaxLength)
        {
            throw new ArgumentException("Logo adresi mutlak ve en fazla 500 karakter olmalı.", nameof(logoUrl));
        }

        var previous = LogoUrl;
        LogoUrl = logoUrl.AbsoluteUri;
        return previous;
    }

    /// <summary>
    /// Arşivlenen markanın işletme bilgileri (kisisel-veri-envanteri.md § 7 E5, O4; ürün sahibi kararı 2026-12-19): telefon,
    /// e-posta, Instagram, web sitesi, kısa tanıtım, logo ve galeri silinir. Ad, bağlantı adı ve fatura alanları (unvan, vergi dairesi,
    /// vergi numarası; OMVILA'nın faturası bunları markadan okur) VUK süresince kalır. Silinecek dosyaların adreslerini döner.
    /// </summary>
    public IReadOnlyList<string> EraseContactDetails()
    {
        var files = _gallery.Select(p => p.Url).ToList();
        if (LogoUrl is not null)
        {
            files.Add(LogoUrl);
        }

        Phone = null;
        Email = null;
        Instagram = null;
        Website = null;
        ShortDescription = null;
        LogoUrl = null;
        _gallery.Clear();
        return files;
    }

    /// <summary>Logo kaldırılır (T-159 (4)); önceki adresi döner, logo yoksa null.</summary>
    public string? RemoveLogo()
    {
        var previous = LogoUrl;
        LogoUrl = null;
        return previous;
    }

    private readonly List<GalleryPhoto> _gallery = [];

    /// <summary>Salon galerisi, gösterim sırasıyla (T-165).</summary>
    public IReadOnlyList<GalleryPhoto> Gallery => _gallery;

    /// <summary>Galeride yeni fotoğrafa yer var mı (sınır GalleryMaxPhotos; dosya kaydedilmeden önce sorulur).</summary>
    public bool GalleryHasRoom(int maxPhotos) => _gallery.Count < maxPhotos;

    /// <summary>Fotoğraf galerinin sonuna eklenir; sınır doluysa photo/limit_reached (T-165 (2)).</summary>
    public Result AddGalleryPhoto(Guid id, Uri url, int maxPhotos)
    {
        ArgumentNullException.ThrowIfNull(url);
        if (!url.IsAbsoluteUri || url.AbsoluteUri.Length > LogoUrlMaxLength)
        {
            throw new ArgumentException("Galeri adresi mutlak ve en fazla 500 karakter olmalı.", nameof(url));
        }

        if (!GalleryHasRoom(maxPhotos))
        {
            return Error.Validation("photo", "limit_reached");
        }

        _gallery.Add(new GalleryPhoto(id, url.AbsoluteUri));
        return Result.Success();
    }

    /// <summary>Fotoğraf galeriden çıkar; adresini döner (dosyası silinsin diye), galeride yoksa null.</summary>
    public string? RemoveGalleryPhoto(Guid id)
    {
        var index = _gallery.FindIndex(p => p.Id == id);
        if (index < 0)
        {
            return null;
        }

        var url = _gallery[index].Url;
        _gallery.RemoveAt(index);
        return url;
    }

    /// <summary>Yeni sıra galerinin tamamı olmalı, her fotoğraf bir kez; değilse photoIds/invalid ve sıra değişmez.</summary>
    public Result ReorderGallery(IReadOnlyList<Guid> photoIds)
    {
        ArgumentNullException.ThrowIfNull(photoIds);
        var byId = _gallery.ToDictionary(p => p.Id);
        if (photoIds.Count != _gallery.Count || photoIds.Distinct().Count() != photoIds.Count || !photoIds.All(byId.ContainsKey))
        {
            return Error.Validation("photoIds", "invalid");
        }

        var ordered = photoIds.Select(id => byId[id]).ToList();
        _gallery.Clear();
        _gallery.AddRange(ordered);
        return Result.Success();
    }

    /// <summary>Bağlantı adı değişir; eski ad yönlendirme için geçmişe yazılır (aynı adsa null).</summary>
    public BrandSlugHistory? ChangeSlug(Slug slug, Guid historyId, Instant now)
    {
        ArgumentNullException.ThrowIfNull(slug);
        if (string.Equals(Slug, slug.Value, StringComparison.Ordinal))
        {
            return null;
        }

        var history = BrandSlugHistory.Record(historyId, Id, Slug, now);
        Slug = slug.Value;
        return history;
    }

    /// <summary>Kurulum adımlarının hepsi tamamlanınca (dilim-01): Onboarding → Active. Diğer durumlarda değişmez.</summary>
    public bool CompleteOnboarding()
    {
        if (Status != BrandStatus.Onboarding)
        {
            return false;
        }

        Status = BrandStatus.Active;
        return true;
    }

    /// <summary>
    /// Abonelik iptalinden CancelledArchiveDays sonra (durum-makinesi.md § 8 Cancelled "30 gün sonra arşiv"): her durumdan Archived.
    /// Veri silinmez. Zaten arşivdeyse false.
    /// </summary>
    public bool Archive()
    {
        if (Status == BrandStatus.Archived)
        {
            return false;
        }

        Status = BrandStatus.Archived;
        ClearSuspension();
        return true;
    }

    /// <summary>
    /// Platformun askıya alması (durum-makinesi.md § 10: Onboarding / Active → Suspended; sözleşme adminChangeBrandStatus). Askıdan
    /// önceki durum, askı anı ve salona yazılan not saklanır. Archived veya zaten askıdaki markada 409 invalid_state_transition.
    /// </summary>
    public Result Suspend(string messageToBrand, Instant now)
    {
        if (Status is not (BrandStatus.Onboarding or BrandStatus.Active))
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        StatusBeforeSuspension = Status;
        Status = BrandStatus.Suspended;
        SuspendedUtc = now;
        MessageToBrand = messageToBrand;
        return Result.Success();
    }

    /// <summary>Platformun yeniden açması: marka askıdan önceki durumuna döner, askı alanları boşalır. Askıda değilse 409.</summary>
    public Result Reopen()
    {
        if (Status != BrandStatus.Suspended)
        {
            return Error.Conflict(ErrorCodes.InvalidStateTransition);
        }

        Status = StatusBeforeSuspension ?? BrandStatus.Active;
        ClearSuspension();
        return Result.Success();
    }

    private void ClearSuspension()
    {
        StatusBeforeSuspension = null;
        SuspendedUtc = null;
        MessageToBrand = null;
    }

    /// <summary>Eşzamanlı düzenleme sürümü (PostgreSQL xmin; If-Match/ETag).</summary>
    public uint Version { get; private set; }

    /// <summary>Kayıtta: durum Onboarding; kurulum adımları bitince Active (dilim-01).</summary>
    public static Brand Register(Guid id, string name, Slug slug, string industryCode, string currencyCode, Instant now) => new()
    {
        Id = id,
        Name = name.Trim(),
        Slug = slug.Value,
        IndustryCode = industryCode,
        Status = BrandStatus.Onboarding,
        DefaultCurrencyCode = currencyCode,
        CreatedUtc = now,
    };
}
