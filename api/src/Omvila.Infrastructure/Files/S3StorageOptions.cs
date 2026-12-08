namespace Omvila.Infrastructure.Files;

/// <summary>
/// appsettings "FileStorage:S3". Gizli değerler (<see cref="AccessKey"/>, <see cref="SecretKey"/>) depoya yazılmaz; ortam değişkeniyle
/// verilir (<c>FileStorage__S3__AccessKey</c>).
/// </summary>
public sealed class S3StorageOptions
{
    /// <summary>Uç nokta (ör. sağlayıcının <c>https://…</c> adresi; yerelde <c>http://localhost:7070</c>).</summary>
    public Uri? ServiceUrl { get; set; }

    /// <summary>İmza bölgesi (SigV4); AWS dışı adlar da geçerlidir (ör. <c>tr-ist-1</c>).</summary>
    public string Region { get; set; } = string.Empty;

    /// <summary>Kova adı (canlıda <c>omvila-prod-files</c>).</summary>
    public string Bucket { get; set; } = string.Empty;

    /// <summary>Erişim anahtarı kimliği.</summary>
    public string AccessKey { get; set; } = string.Empty;

    /// <summary>Gizli anahtar.</summary>
    public string SecretKey { get; set; } = string.Empty;

    /// <summary>Kova adresi yolda (<c>{ServiceUrl}/{kova}/{anahtar}</c>); kapalıysa alt alan adında (<c>{kova}.{host}</c>).</summary>
    public bool ForcePathStyle { get; set; } = true;

    internal bool IsValid() =>
        ServiceUrl is { IsAbsoluteUri: true } url
        && (string.Equals(url.Scheme, Uri.UriSchemeHttps, StringComparison.Ordinal) || string.Equals(url.Scheme, Uri.UriSchemeHttp, StringComparison.Ordinal))
        && !string.IsNullOrWhiteSpace(Region) && !string.IsNullOrWhiteSpace(Bucket)
        && !string.IsNullOrWhiteSpace(AccessKey) && !string.IsNullOrWhiteSpace(SecretKey);
}
