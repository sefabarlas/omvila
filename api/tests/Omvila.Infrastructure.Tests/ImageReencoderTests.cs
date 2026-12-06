using System.Text;
using Omvila.Infrastructure.Files;
using SkiaSharp;

namespace Omvila.Infrastructure.Tests;

// Kural: guvenlik-kvkk.md § Dosya yükleme (resim yeniden kodlanır), T-158 (2): PNG/JPG içerikten, iki kenar ≥ 400 px,
// uzun kenar ≤ 1024 px, PNG saydamlığı korunur, meta veri atılır.
public sealed class ImageReencoderTests
{
    private const int MinSide = 400;
    private const int MaxSide = 1024;

    [Fact]
    public void Reencode_SmallPng_KeepsSizeAndTransparency()
    {
        var png = Encode(400, 420, SKEncodedImageFormat.Png, new SKColor(200, 30, 60, 128));

        var image = ImageReencoder.TryReencode(png, MinSide, MaxSide, out var error);

        error.ShouldBeNull();
        image.ShouldNotBeNull();
        image.ContentType.ShouldBe("image/png");
        image.Extension.ShouldBe(".png");
        using var decoded = SKBitmap.Decode(image.Content);
        decoded.Width.ShouldBe(400);
        decoded.Height.ShouldBe(420);
        decoded.GetPixel(10, 10).Alpha.ShouldBeInRange((byte)120, (byte)136);
    }

    [Fact]
    public void Reencode_LargeJpeg_ScalesLongerSideTo1024_KeepsAspect()
    {
        var jpeg = Encode(2000, 1000, SKEncodedImageFormat.Jpeg, new SKColor(20, 120, 90));

        var image = ImageReencoder.TryReencode(jpeg, MinSide, MaxSide, out var error);

        error.ShouldBeNull();
        image!.ContentType.ShouldBe("image/jpeg");
        image.Extension.ShouldBe(".jpg");
        using var decoded = SKBitmap.Decode(image.Content);
        decoded.Width.ShouldBe(1024);
        decoded.Height.ShouldBe(512);
    }

    [Theory]
    [InlineData(399, 800)]
    [InlineData(800, 399)]
    public void Reencode_EitherSideUnder400_IsTooSmall(int width, int height)
    {
        ImageReencoder.TryReencode(Encode(width, height, SKEncodedImageFormat.Png, SKColors.Black), MinSide, MaxSide, out var error)
            .ShouldBeNull();
        error.ShouldBe("too_small");
    }

    [Fact]
    public void Reencode_NotPngOrJpeg_OrBrokenBody_IsInvalidFormat()
    {
        byte[] gif = [.. "GIF89a"u8, .. new byte[64]];
        var png = Encode(400, 400, SKEncodedImageFormat.Png, SKColors.White);
        byte[] broken = [.. png.AsSpan(0, 16), .. new byte[64]];
        var webp = Encode(400, 400, SKEncodedImageFormat.Webp, SKColors.White);

        foreach (var bytes in new[] { gif, broken, webp, [] })
        {
            ImageReencoder.TryReencode(bytes, MinSide, MaxSide, out var error).ShouldBeNull();
            error.ShouldBe("invalid_format");
        }
    }

    [Fact]
    public void Reencode_DropsMetadataChunks()
    {
        var png = WithTextChunk(Encode(400, 400, SKEncodedImageFormat.Png, SKColors.White), "Author", "Defne Kaya");
        Encoding.Latin1.GetString(png).ShouldContain("Defne Kaya");

        var image = ImageReencoder.TryReencode(png, MinSide, MaxSide, out _);

        Encoding.Latin1.GetString(image!.Content).ShouldNotContain("Defne Kaya");
    }

    private static byte[] Encode(int width, int height, SKEncodedImageFormat format, SKColor color)
    {
        using var bitmap = new SKBitmap(new SKImageInfo(width, height, SKColorType.Rgba8888, SKAlphaType.Unpremul));
        bitmap.Erase(color);
        using var data = bitmap.Encode(format, 90);
        return data.ToArray();
    }

    // IHDR'den sonra bir tEXt parçası (PNG imzası 8 + IHDR 25 bayt).
    private static byte[] WithTextChunk(byte[] png, string key, string value)
    {
        var body = Encoding.Latin1.GetBytes($"{key}\0{value}");
        var typeAndBody = (byte[])[.. "tEXt"u8, .. body];
        var chunk = new List<byte>();
        chunk.AddRange(BigEndian((uint)body.Length));
        chunk.AddRange(typeAndBody);
        chunk.AddRange(BigEndian(Crc32(typeAndBody)));
        return [.. png.AsSpan(0, 33), .. chunk, .. png.AsSpan(33)];
    }

    private static byte[] BigEndian(uint value) => [(byte)(value >> 24), (byte)(value >> 16), (byte)(value >> 8), (byte)value];

    private static uint Crc32(byte[] data)
    {
        var crc = 0xFFFFFFFFu;
        foreach (var b in data)
        {
            crc ^= b;
            for (var i = 0; i < 8; i++)
            {
                crc = (crc & 1) != 0 ? (crc >> 1) ^ 0xEDB88320u : crc >> 1;
            }
        }

        return ~crc;
    }
}
