using System.Text.RegularExpressions;
using Microsoft.AspNetCore.Http;
using Microsoft.Extensions.DependencyInjection;
using Omvila.Infrastructure.Files;
using Omvila.Infrastructure.Http;
using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Features.PublicImages;

/// <summary>
/// Herkese açık resim dosyaları (marka logosu T-159, personel fotoğrafı T-160): çok parçalı formdan okuma, doğrulama ve
/// yeniden kodlama, kaydetme ve herkese açık adres, kaldırmada dosya silme, herkese açık GET yanıtı. Her yükleme yeni
/// dosya kimliği üretir; adres değişmez içeriğe gider ve yanıt uzun süre önbelleklenir.
/// </summary>
/// <param name="area">IFileStorage alanı (ör. "brand-logos"); herkese açık yolun son parçasıyla aynıdır.</param>
/// <param name="field">Çok parçalı form alanı ve doğrulama hatasının alan adı (ör. "logo").</param>
/// <param name="limits">Yükleme sınırları.</param>
internal sealed partial class PublicImageFiles(string area, string field, ImageLimits limits)
{
    private string PublicPath => $"api/v1/public/{area}/";

    /// <summary>Yükleme ucunun gövde sınırı (<see cref="UploadLimit"/>): form okunmadan kesilir, aşan istek alanda too_large.</summary>
    public UploadLimit BodyLimit => new(@field, limits.MaxBytes);

    /// <summary>Formdaki dosyayı doğrular ve yeniden kodlar; olmazsa alan doğrulama hatası (required, too_large, invalid_format, too_small).</summary>
    public async Task<Result<ReencodedImage>> ReadAsync(HttpContext http, CancellationToken ct)
    {
        var (file, tooLarge) = await ReadFileAsync(http, ct);
        if (tooLarge)
        {
            return Error.Validation(field, "too_large");
        }

        if (file is null || file.Length == 0)
        {
            return Error.Validation(field, "required");
        }

        if (file.Length > limits.MaxBytes)
        {
            return Error.Validation(field, "too_large");
        }

        byte[] bytes;
        await using (var stream = file.OpenReadStream())
        using (var buffer = new MemoryStream((int)file.Length))
        {
            await stream.CopyToAsync(buffer, ct);
            bytes = buffer.ToArray();
        }

        // Biçim içerikten, iki kenar ≥ en az, yeniden kodlama (meta veri atılır), uzun kenar ≤ en fazla.
        // Çözme belleği ve eşzamanlılığı ImageReencoder'da sınırlıdır (ImageProcessing ayarı; A3 bulgu 17).
        var reencoder = http.RequestServices.GetRequiredService<ImageReencoder>();
        var result = await reencoder.ReencodeAsync(bytes, limits.MinSidePixels, limits.MaxSidePixels, ct);
        return result.Image is { } image ? image : Error.Validation(field, result.ErrorCode!);
    }

    /// <summary>Resmi yeni kimlikle kaydeder ve herkese açık adresini döner (<c>{PublicBaseUrl}api/v1/public/{alan}/{kimlik}.{uzantı}</c>).</summary>
    public async Task<Uri> SaveAsync(ReencodedImage image, IFileStorage files, Guid id, FileStorageOptions options, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(image);
        ArgumentNullException.ThrowIfNull(files);
        ArgumentNullException.ThrowIfNull(options);
        var baseUrl = options.PublicBaseUrl
            ?? throw new InvalidOperationException("Herkese açık resim adresi için \"FileStorage:PublicBaseUrl\" ayarı gerekli.");
        using var content = new MemoryStream(image.Content, writable: false);
        var key = await files.SaveAsync(area, id, image.Extension, content, ct);
        return new Uri(WithTrailingSlash(baseUrl), PublicPath + key[(area.Length + 1)..]);
    }

    /// <summary>Önceki herkese açık adresin dosyasını siler; adres yoksa veya bu alanın dosya adı değilse bir şey yapmaz.</summary>
    public async Task DeleteAsync(string? previousUrl, IFileStorage files, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(files);
        var fileName = previousUrl is null ? null : previousUrl[(previousUrl.LastIndexOf('/') + 1)..];
        if (fileName is not null && FileNamePattern().IsMatch(fileName))
        {
            await files.DeleteAsync($"{area}/{fileName}", ct);
        }
    }

    /// <summary>Herkese açık GET: dosya adı desene uymuyorsa veya dosya yoksa 404; değişmez önbellek ve nosniff.</summary>
    public async Task<IResult> ServeAsync(string fileName, HttpContext http, IFileStorage files, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(http);
        ArgumentNullException.ThrowIfNull(files);
        if (!FileNamePattern().IsMatch(fileName) || await files.OpenReadAsync($"{area}/{fileName}", ct) is not { } stream)
        {
            return Error.NotFound().ToProblem();
        }

        // Her yükleme yeni adres üretir (T-159 (3)): içerik değişmez, uzun süre önbelleklenir.
        http.Response.Headers.CacheControl = "public, max-age=31536000, immutable";
        http.Response.Headers.XContentTypeOptions = "nosniff";
        return TypedResults.Stream(stream, fileName.EndsWith(".png", StringComparison.Ordinal) ? "image/png" : "image/jpeg");
    }

    // Çok parçalı form elle okunur: dosya bağlama (IFormFile parametresi) antiforgery ister; panel uçları jetonla korunur.
    private async Task<(IFormFile? File, bool TooLarge)> ReadFileAsync(HttpContext http, CancellationToken ct)
    {
        if (!http.Request.HasFormContentType)
        {
            return (null, false);
        }

        try
        {
            return await UploadLimit.ReadUploadFormAsync(http.Request, ct) is { } form ? (form.Files.GetFile(field), false) : (null, true);
        }
        catch (InvalidDataException)
        {
            // Boş veya bozuk çok parçalı gövde: dosya yok.
            return (null, false);
        }
    }

    private static Uri WithTrailingSlash(Uri baseUrl) =>
        baseUrl.AbsoluteUri.EndsWith('/') ? baseUrl : new Uri(baseUrl.AbsoluteUri + "/");

    // Sözleşme publicGetBrandLogo / publicGetStaffPhoto fileName deseni (UUID v7 "N" biçimi + uzantı).
    [GeneratedRegex("^[0-9a-f]{32}\\.(png|jpg)$", RegexOptions.CultureInvariant | RegexOptions.ExplicitCapture, matchTimeoutMilliseconds: 100)]
    private static partial Regex FileNamePattern();
}
