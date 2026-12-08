namespace Omvila.Infrastructure.Files;

/// <summary>
/// Dosya anahtarı <c>{alan}/{kimlik:N}{uzantı}</c>: yalnız sunucunun ürettiği parçalardan (ASCII harf, rakam, tire) oluşur. Disk ve S3
/// depoları aynı biçimi kullanır; depo değişince veritabanındaki anahtarlar geçerli kalır.
/// </summary>
internal static class FileKeys
{
    /// <summary>Anahtarı üretir; alan veya uzantı geçersizse <see cref="ArgumentException"/>.</summary>
    public static string Create(string area, Guid id, string extension)
    {
        if (!IsSafeSegment(area) || !extension.StartsWith('.') || !IsSafeSegment(extension[1..]))
        {
            throw new ArgumentException("Geçersiz dosya alanı veya uzantısı.", nameof(area));
        }

        return $"{area}/{id:N}{extension}";
    }

    /// <summary>Anahtar <c>{alan}/{ad}.{uzantı}</c> biçiminde mi (yol geçişi ve fazladan parça yok).</summary>
    public static bool IsValid(string? key)
    {
        if (string.IsNullOrEmpty(key) || key.Split('/') is not [var area, var name])
        {
            return false;
        }

        var dot = name.LastIndexOf('.');
        return IsSafeSegment(area) && dot > 0 && IsSafeSegment(name[..dot]) && IsSafeSegment(name[(dot + 1)..]);
    }

    private static bool IsSafeSegment(string value) => value.Length > 0 && value.All(c => char.IsAsciiLetterOrDigit(c) || c == '-');
}
