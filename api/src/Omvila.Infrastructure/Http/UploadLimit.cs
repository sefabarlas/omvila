using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Metadata;
using Omvila.SharedKernel;

namespace Omvila.Infrastructure.Http;

/// <summary>
/// Çok parçalı yükleme ucunun gövde sınırı: dosya sınırı + <see cref="PlatformDefaults.MultipartOverheadBytes"/>. Uç yönlendirmesi
/// sınırı <see cref="IRequestSizeLimitMetadata"/> ile gövde okunmadan uygular (Kestrel Content-Length'i hemen, parçalı gövdeyi
/// okurken keser). Aşan istek sözleşmedeki alan hatasıyla döner: 400 <c>validation_failed</c>, <c>errors[Field] = [too_large]</c>
/// (sözleşmede 413 yok; <see cref="BadRequestExceptionHandler"/> ve <see cref="ReadUploadFormAsync"/>).
/// </summary>
/// <param name="Field">Doğrulama hatasının alan adı (ör. "logo", "file", "receipt").</param>
/// <param name="MaxFileBytes">Dosyanın en büyük boyutu (bayt).</param>
public sealed record UploadLimit(string Field, long MaxFileBytes) : IRequestSizeLimitMetadata
{
    public long? MaxRequestBodySize => MaxFileBytes + PlatformDefaults.MultipartOverheadBytes;

    /// <summary>
    /// Formu ucun gövde sınırı içinde okur. Sınır aşılırsa (Content-Length veya okuma sırasında) <c>null</c> döner ve çağıran
    /// alan hatasını yazar; ucun <see cref="UploadLimit"/>'i yoksa doğrudan okur.
    /// </summary>
    public static async Task<IFormCollection?> ReadUploadFormAsync(HttpRequest request, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(request);
        var limit = request.HttpContext.GetEndpoint()?.Metadata.GetMetadata<UploadLimit>()?.MaxRequestBodySize;
        if (limit is not null && request.ContentLength > limit)
        {
            return null;
        }

        try
        {
            return await request.ReadFormAsync(ct);
        }
        catch (BadHttpRequestException exception) when (exception.StatusCode == StatusCodes.Status413PayloadTooLarge)
        {
            return null;
        }
    }
}
