namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// Kullanıcının kendi bilgileri (Profilim, T-159; sözleşme manageGetMyProfile, manageUpdateMyProfile). Ad kuralları kayıttaki
/// ad soyadla aynıdır (T-130). Ad ve telefon kişisel veridir: günlüğe yazılmaz. Panel isteğinin transaction'ı içinde çağrılır.
/// </summary>
public interface IUserProfiles
{
    /// <summary>Adı normalleştirir (kırpma, tek boşluk, NFC) ve doğrular; geçerliyse null, değilse alan hata kodu.</summary>
    /// <param name="input">Kişinin yazdığı ad.</param>
    /// <param name="normalized">Normalleştirilmiş ad.</param>
    /// <returns>required, too_short, too_long, invalid_format veya null.</returns>
    string? ValidateFullName(string? input, out string normalized);

    /// <summary>Kullanıcının giriş telefonu (E.164); kullanıcı yoksa null.</summary>
    /// <param name="userId">Kullanıcı (jetondaki sub).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<string?> GetPhoneAsync(Guid userId, CancellationToken ct);

    /// <summary>Kullanıcının adını değiştirir (session.user.fullName); ad <see cref="ValidateFullName"/> ile doğrulanmış olmalı.</summary>
    /// <param name="userId">Kullanıcı (jetondaki sub).</param>
    /// <param name="fullName">Normalleştirilmiş, geçerli ad.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task RenameAsync(Guid userId, string fullName, CancellationToken ct);
}
