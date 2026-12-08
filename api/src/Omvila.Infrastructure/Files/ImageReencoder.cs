using Microsoft.Extensions.Options;
using SkiaSharp;

namespace Omvila.Infrastructure.Files;

/// <summary>
/// Yüklenen resmi yeniden kodlar (guvenlik-kvkk.md § Dosya yükleme; T-159 (2)). Biçim ilk baytlardan anlaşılır (PNG, JPEG);
/// dosya adına ve başlığa bakılmaz. Resim çözülür, EXIF yönü uygulanır, uzun kenar sınırın üstündeyse en-boy oranıyla
/// küçültülür ve aynı biçimde yeniden yazılır: PNG saydamlığı korunur, meta veri (EXIF, metin parçaları) atılır.
/// Bellek (A3 bulgu 17): JPEG ölçekli çözülür, çözülen bitmap <see cref="ImageProcessingOptions.MaxDecodedPixels"/> ile ve
/// aynı anda çözülen resim sayısı <see cref="ImageProcessingOptions.MaxConcurrentDecodes"/> ile sınırlıdır.
/// </summary>
public sealed class ImageReencoder : IDisposable
{
    private const int JpegQuality = 85;

    // libjpeg-turbo ölçekli çözme adımları: n/8 (n = 1…8).
    private const int ScaleSteps = 8;

    private static readonly byte[] Png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF];

    private readonly ImageProcessingOptions _options;
    private readonly SemaphoreSlim _gate;

    public ImageReencoder(IOptions<ImageProcessingOptions> options)
    {
        ArgumentNullException.ThrowIfNull(options);
        _options = options.Value;
        _gate = new SemaphoreSlim(_options.MaxConcurrentDecodes, _options.MaxConcurrentDecodes);
    }

    /// <summary>Eşzamanlılık sınırı içinde yeniden kodlar; sıra beklerken istek iptal edilirse OperationCanceledException.</summary>
    public Task<ReencodeResult> ReencodeAsync(byte[] data, int minSide, int maxSide, CancellationToken ct) =>
        RunGatedAsync(
            () => new ReencodeResult(TryReencode(data, minSide, maxSide, _options, out var error), error),
            ct);

    public void Dispose() => _gate.Dispose();

    internal async Task<T> RunGatedAsync<T>(Func<T> work, CancellationToken ct)
    {
        await _gate.WaitAsync(ct).ConfigureAwait(false);
        try
        {
            return work();
        }
        finally
        {
            _gate.Release();
        }
    }

    /// <summary>Resmi yeniden kodlar; olmazsa null ve alan hata kodu (<c>invalid_format</c>, <c>too_small</c>, <c>too_large</c>).</summary>
    public static ReencodedImage? TryReencode(byte[] data, int minSide, int maxSide, ImageProcessingOptions limits, out string? errorCode)
    {
        ArgumentNullException.ThrowIfNull(limits);
        ArgumentNullException.ThrowIfNull(data);
        errorCode = "invalid_format";
        var format = data.AsSpan().StartsWith(Png) ? SKEncodedImageFormat.Png
            : data.AsSpan().StartsWith(Jpeg) ? SKEncodedImageFormat.Jpeg
            : (SKEncodedImageFormat?)null;
        if (format is null)
        {
            return null;
        }

        using var codec = SKCodec.Create(new SKMemoryStream(data));
        if (codec is null || codec.EncodedFormat != format || (long)codec.Info.Width * codec.Info.Height > limits.MaxSourcePixels)
        {
            return null;
        }

        var swap = codec.EncodedOrigin is SKEncodedOrigin.LeftTop or SKEncodedOrigin.RightTop or SKEncodedOrigin.RightBottom
            or SKEncodedOrigin.LeftBottom;
        var (width, height) = swap ? (codec.Info.Height, codec.Info.Width) : (codec.Info.Width, codec.Info.Height);
        if (Math.Min(width, height) < minSide)
        {
            errorCode = "too_small";
            return null;
        }

        // Ölçekli çözme: uzun kenarı hedefin (maxSide) altına inmeyen en küçük boyut; PNG ölçeklenmez (tam boyut döner).
        var decoded = ScaledSize(codec, maxSide);
        if ((long)decoded.Width * decoded.Height > limits.MaxDecodedPixels)
        {
            errorCode = "too_large";
            return null;
        }

        var png = format == SKEncodedImageFormat.Png;
        var info = new SKImageInfo(decoded.Width, decoded.Height, codec.Info.ColorType, png ? SKAlphaType.Premul : SKAlphaType.Opaque);
        using var source = SKBitmap.Decode(codec, info);
        if (source is null)
        {
            return null;
        }

        var result = Render(source, codec.EncodedOrigin, swap, maxSide, format.Value);
        errorCode = result is null ? "invalid_format" : null;
        return result;
    }

    // Çözülmüş resmi doğru duruşa çevirip uzun kenarı maxSide'a sığdırır ve aynı biçimde kodlar (meta veri yazılmaz).
    private static ReencodedImage? Render(SKBitmap source, SKEncodedOrigin origin, bool swap, int maxSide, SKEncodedImageFormat format)
    {
        var png = format == SKEncodedImageFormat.Png;
        var (decodedWidth, decodedHeight) = swap ? (source.Height, source.Width) : (source.Width, source.Height);
        var scale = Math.Min(1f, (float)maxSide / Math.Max(decodedWidth, decodedHeight));
        var targetWidth = Math.Max(1, (int)Math.Round(decodedWidth * scale));
        var targetHeight = Math.Max(1, (int)Math.Round(decodedHeight * scale));
        using var target = new SKBitmap(new SKImageInfo(targetWidth, targetHeight, SKColorType.Rgba8888, png ? SKAlphaType.Premul : SKAlphaType.Opaque));
        using (var canvas = new SKCanvas(target))
        using (var image = SKImage.FromBitmap(source))
        {
            canvas.Clear(png ? SKColors.Transparent : SKColors.White);
            canvas.Scale((float)targetWidth / decodedWidth, (float)targetHeight / decodedHeight);
            canvas.Concat(OriginMatrix(origin, source.Width, source.Height));
            canvas.DrawImage(image, 0, 0, new SKSamplingOptions(SKCubicResampler.Mitchell));
        }

        using var encoded = target.Encode(format, png ? 100 : JpegQuality);
        if (encoded is null)
        {
            return null;
        }

        return new ReencodedImage(
            encoded.ToArray(), png ? "image/png" : "image/jpeg", png ? ".png" : ".jpg", targetWidth, targetHeight);
    }

    /// <summary>Çözülecek boyut: codec'in desteklediği n/8 ölçeklerinden uzun kenarı maxSide'ın altına inmeyen en küçüğü.</summary>
    internal static SKSizeI ScaledSize(SKCodec codec, int maxSide)
    {
        for (var n = 1; n < ScaleSteps; n++)
        {
            var size = codec.GetScaledDimensions((float)n / ScaleSteps);
            if (Math.Max(size.Width, size.Height) >= maxSide && size.Width <= codec.Info.Width && size.Height <= codec.Info.Height)
            {
                return size;
            }
        }

        return codec.Info.Size;
    }

    // EXIF yönü: çözülmüş (w × h) resmi doğru duruşa çeviren dönüşüm (x' = sx·x + kx·y + tx, y' = ky·x + sy·y + ty).
    private static SKMatrix OriginMatrix(SKEncodedOrigin origin, int w, int h) => origin switch
    {
        SKEncodedOrigin.TopRight => new SKMatrix(-1, 0, w, 0, 1, 0, 0, 0, 1),
        SKEncodedOrigin.BottomRight => new SKMatrix(-1, 0, w, 0, -1, h, 0, 0, 1),
        SKEncodedOrigin.BottomLeft => new SKMatrix(1, 0, 0, 0, -1, h, 0, 0, 1),
        SKEncodedOrigin.LeftTop => new SKMatrix(0, 1, 0, 1, 0, 0, 0, 0, 1),
        SKEncodedOrigin.RightTop => new SKMatrix(0, -1, h, 1, 0, 0, 0, 0, 1),
        SKEncodedOrigin.RightBottom => new SKMatrix(0, -1, h, -1, 0, w, 0, 0, 1),
        SKEncodedOrigin.LeftBottom => new SKMatrix(0, 1, 0, -1, 0, w, 0, 0, 1),
        _ => SKMatrix.Identity,
    };
}
