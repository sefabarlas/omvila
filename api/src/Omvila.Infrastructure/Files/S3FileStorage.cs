using System.Net;
using Amazon.Runtime;
using Amazon.S3;
using Amazon.S3.Model;
using Microsoft.Extensions.Options;

namespace Omvila.Infrastructure.Files;

/// <summary>
/// S3 uyumlu nesne deposu (canlıda sunucu.com.tr Nesne Depolama, ADR-0011): <c>{kova}/{alan}/{kimlik}{uzantı}</c>. Anahtar biçimi
/// <see cref="DiskFileStorage"/> ile aynıdır. Kova herkese açık değildir; dosyalar API uçlarından akışla sunulur. Silme güncel nesneyi
/// siler: sürümlemeli kovada eski sürümleri sağlayıcının yaşam döngüsü kuralı temizler (canli-ortam.md § 1 Depo düzeni).
/// </summary>
internal sealed class S3FileStorage : IFileStorage, IDisposable
{
    private readonly AmazonS3Client _client;
    private readonly string _bucket;

    public S3FileStorage(IOptions<FileStorageOptions> options)
    {
        var s3 = options.Value.S3;
        _bucket = s3.Bucket;
        var config = new AmazonS3Config
        {
            ServiceURL = s3.ServiceUrl!.AbsoluteUri,
            AuthenticationRegion = s3.Region,
            ForcePathStyle = s3.ForcePathStyle,

            // AWS dışı sağlayıcılar (Ceph RGW) yeni bütünlük başlıklarını (CRC trailer) her zaman tanımaz; yalnız işlem isteyince gönderilir.
            RequestChecksumCalculation = RequestChecksumCalculation.WHEN_REQUIRED,
            ResponseChecksumValidation = ResponseChecksumValidation.WHEN_REQUIRED,
        };
        _client = new AmazonS3Client(new BasicAWSCredentials(s3.AccessKey, s3.SecretKey), config);
    }

    public async Task<string> SaveAsync(string area, Guid id, string extension, Stream content, CancellationToken ct)
    {
        ArgumentNullException.ThrowIfNull(content);
        var key = FileKeys.Create(area, id, extension);

        // İstek gövdesinin boyu bilinmeli: akış geri sarılamıyorsa belleğe alınır (yüklemeler birkaç MB ile sınırlı).
        MemoryStream? buffer = null;
        if (!content.CanSeek)
        {
            buffer = new MemoryStream();
            await content.CopyToAsync(buffer, ct);
            buffer.Position = 0;
        }

        try
        {
            await _client.PutObjectAsync(
                new PutObjectRequest
                {
                    BucketName = _bucket,
                    Key = key,
                    InputStream = buffer ?? content,
                    AutoCloseStream = false,
                    ContentType = ContentTypeOf(extension),
                },
                ct);
        }
        finally
        {
            if (buffer is not null)
            {
                await buffer.DisposeAsync();
            }
        }

        return key;
    }

    public async Task<Stream?> OpenReadAsync(string key, CancellationToken ct)
    {
        if (!FileKeys.IsValid(key))
        {
            return null;
        }

        try
        {
            var response = await _client.GetObjectAsync(new GetObjectRequest { BucketName = _bucket, Key = key }, ct);
            return new S3ObjectStream(response);
        }
        catch (AmazonS3Exception e) when (e.StatusCode == HttpStatusCode.NotFound)
        {
            return null;
        }
    }

    public async Task DeleteAsync(string key, CancellationToken ct)
    {
        if (!FileKeys.IsValid(key))
        {
            return;
        }

        try
        {
            await _client.DeleteObjectAsync(new DeleteObjectRequest { BucketName = _bucket, Key = key }, ct);
        }
        catch (AmazonS3Exception e) when (e.StatusCode == HttpStatusCode.NotFound)
        {
            // Yok: silinecek bir şey yok.
        }
    }

    public void Dispose() => _client.Dispose();

    private static string ContentTypeOf(string extension) => extension.ToLowerInvariant() switch
    {
        ".png" => "image/png",
        ".jpg" or ".jpeg" => "image/jpeg",
        ".pdf" => "application/pdf",
        _ => "application/octet-stream",
    };

    /// <summary>Nesne gövdesi; kapatılınca yanıt (ve HTTP bağlantısı) da bırakılır.</summary>
    private sealed class S3ObjectStream(GetObjectResponse response) : Stream
    {
        private readonly Stream _inner = response.ResponseStream;

        public override bool CanRead => true;

        public override bool CanSeek => false;

        public override bool CanWrite => false;

        public override long Length => throw new NotSupportedException();

        public override long Position
        {
            get => throw new NotSupportedException();
            set => throw new NotSupportedException();
        }

        public override int Read(byte[] buffer, int offset, int count) => _inner.Read(buffer, offset, count);

        public override Task<int> ReadAsync(byte[] buffer, int offset, int count, CancellationToken cancellationToken) =>
            _inner.ReadAsync(buffer, offset, count, cancellationToken);

        public override ValueTask<int> ReadAsync(Memory<byte> buffer, CancellationToken cancellationToken = default) =>
            _inner.ReadAsync(buffer, cancellationToken);

        public override void Flush()
        {
        }

        public override long Seek(long offset, SeekOrigin origin) => throw new NotSupportedException();

        public override void SetLength(long value) => throw new NotSupportedException();

        public override void Write(byte[] buffer, int offset, int count) => throw new NotSupportedException();

        protected override void Dispose(bool disposing)
        {
            if (disposing)
            {
                response.Dispose();
            }

            base.Dispose(disposing);
        }
    }
}
