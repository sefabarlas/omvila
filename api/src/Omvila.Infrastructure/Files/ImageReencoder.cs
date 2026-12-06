using SkiaSharp;

namespace Omvila.Infrastructure.Files;

/// <summary>
/// Yüklenen resmi yeniden kodlar (guvenlik-kvkk.md § Dosya yükleme; T-159 (2)). Biçim ilk baytlardan anlaşılır (PNG, JPEG);
/// dosya adına ve başlığa bakılmaz. Resim çözülür, EXIF yönü uygulanır, uzun kenar sınırın üstündeyse en-boy oranıyla
/// küçültülür ve aynı biçimde yeniden yazılır: PNG saydamlığı korunur, meta veri (EXIF, metin parçaları) atılır.
/// </summary>
public static class ImageReencoder
{
    // Sıkıştırma bombasına karşı: küçük dosyada çok büyük piksel alanı çözülmez (yaklaşık 100 MB bellek).
    private const long MaxDecodedPixels = 25_000_000;
    private const int JpegQuality = 85;

    private static readonly byte[] Png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A];
    private static readonly byte[] Jpeg = [0xFF, 0xD8, 0xFF];

    /// <summary>Resmi yeniden kodlar; olmazsa null ve alan hata kodu (<c>invalid_format</c>, <c>too_small</c>).</summary>
    public static ReencodedImage? TryReencode(byte[] data, int minSide, int maxSide, out string? errorCode)
    {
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
        if (codec is null || codec.EncodedFormat != format || (long)codec.Info.Width * codec.Info.Height > MaxDecodedPixels)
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

        var png = format == SKEncodedImageFormat.Png;
        using var source = SKBitmap.Decode(codec, codec.Info.WithAlphaType(png ? SKAlphaType.Premul : SKAlphaType.Opaque));
        if (source is null)
        {
            return null;
        }

        var scale = Math.Min(1f, (float)maxSide / Math.Max(width, height));
        var targetWidth = Math.Max(1, (int)Math.Round(width * scale));
        var targetHeight = Math.Max(1, (int)Math.Round(height * scale));
        using var target = new SKBitmap(new SKImageInfo(targetWidth, targetHeight, SKColorType.Rgba8888, png ? SKAlphaType.Premul : SKAlphaType.Opaque));
        using (var canvas = new SKCanvas(target))
        using (var image = SKImage.FromBitmap(source))
        {
            canvas.Clear(png ? SKColors.Transparent : SKColors.White);
            canvas.Scale((float)targetWidth / width, (float)targetHeight / height);
            canvas.Concat(OriginMatrix(codec.EncodedOrigin, codec.Info.Width, codec.Info.Height));
            canvas.DrawImage(image, 0, 0, new SKSamplingOptions(SKCubicResampler.Mitchell));
        }

        using var encoded = target.Encode(format.Value, png ? 100 : JpegQuality);
        if (encoded is null)
        {
            return null;
        }

        errorCode = null;
        return new ReencodedImage(
            encoded.ToArray(), png ? "image/png" : "image/jpeg", png ? ".png" : ".jpg", targetWidth, targetHeight);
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
