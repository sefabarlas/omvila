using System.Text;
using Microsoft.Extensions.Options;
using Omvila.Infrastructure.Files;
using SkiaSharp;

namespace Omvila.Infrastructure.Tests;

// Kural: guvenlik-kvkk.md § Dosya yükleme (resim yeniden kodlanır), T-159 (2): PNG/JPG içerikten, iki kenar ≥ 400 px,
// uzun kenar ≤ 1024 px, PNG saydamlığı korunur, meta veri atılır. A3 bulgu 17: JPEG ölçekli çözülür, çözülen bitmap
// MaxDecodedPixels ile ve aynı anda çözme MaxConcurrentDecodes ile sınırlı (ImageProcessing ayarı).
public sealed class ImageReencoderTests
{
    private const int MinSide = 400;
    private const int MaxSide = 1024;

    private static readonly ImageProcessingOptions Limits = new()
    {
        MaxSourcePixels = 25_000_000,
        MaxDecodedPixels = 8_000_000,
        MaxConcurrentDecodes = 2,
    };

    // Bellek sınırını küçük resimle sınamak için düşük çözme sınırı: 3000×2000 (6 MP) tam çözülemez.
    private static readonly ImageProcessingOptions TightLimits = new()
    {
        MaxSourcePixels = 25_000_000,
        MaxDecodedPixels = 1_000_000,
        MaxConcurrentDecodes = 1,
    };

    [Fact]
    public void ScaledSize_Jpeg_DecodesAtSmallestEighthKeepingLongSideAtLeastMax()
    {
        using var codec = SKCodec.Create(new SKMemoryStream(Encode(3000, 2000, SKEncodedImageFormat.Jpeg, SKColors.Gray)));

        // 3/8 ölçek: 1125×750 (≈3,4 MB bitmap; tam çözme 24 MB olurdu). 2/8 ölçek uzun kenarı 1024'ün altına indirirdi.
        var size = ImageReencoder.ScaledSize(codec, MaxSide);

        size.Width.ShouldBe(1125);
        size.Height.ShouldBe(750);
    }

    [Fact]
    public void Reencode_JpegOverDecodedLimit_IsScaledDecoded_PngOfSameSize_IsTooLarge()
    {
        var jpeg = ImageReencoder.TryReencode(Encode(3000, 2000, SKEncodedImageFormat.Jpeg, SKColors.Gray), MinSide, MaxSide, TightLimits, out var jpegError);

        jpegError.ShouldBeNull();
        using (var decoded = SKBitmap.Decode(jpeg!.Content))
        {
            decoded.Width.ShouldBe(1024);
            decoded.Height.ShouldBe(683);
        }

        ImageReencoder.TryReencode(Encode(3000, 2000, SKEncodedImageFormat.Png, SKColors.Gray), MinSide, MaxSide, TightLimits, out var pngError)
            .ShouldBeNull();
        pngError.ShouldBe("too_large");
    }

    [Fact]
    public void Reencode_OverSourcePixelLimit_IsInvalidFormat()
    {
        var limits = new ImageProcessingOptions { MaxSourcePixels = 1_000_000, MaxDecodedPixels = 1_000_000, MaxConcurrentDecodes = 1 };

        ImageReencoder.TryReencode(Encode(1200, 1000, SKEncodedImageFormat.Jpeg, SKColors.Gray), MinSide, MaxSide, limits, out var error)
            .ShouldBeNull();
        error.ShouldBe("invalid_format");
    }

    [Fact]
    public async Task ReencodeAsync_RunsAtMostMaxConcurrentDecodes_AndQueuedCallHonorsCancellation()
    {
        using var reencoder = new ImageReencoder(Options.Create(Limits));
        var running = 0;
        var peak = 0;
        using var release = new ManualResetEventSlim();
        var work = Enumerable.Range(0, 4).Select(_ => Task.Run(() => reencoder.RunGatedAsync(
            () =>
            {
                var now = Interlocked.Increment(ref running);
                InterlockedMax(ref peak, now);
                release.Wait(TimeSpan.FromSeconds(5));
                return Interlocked.Decrement(ref running);
            },
            CancellationToken.None))).ToArray();

        await WaitUntilAsync(() => Volatile.Read(ref running) == Limits.MaxConcurrentDecodes);
        using var cancelled = new CancellationTokenSource(TimeSpan.FromMilliseconds(50));
        await Should.ThrowAsync<OperationCanceledException>(() => reencoder.RunGatedAsync(() => 0, cancelled.Token));
        Volatile.Read(ref peak).ShouldBe(Limits.MaxConcurrentDecodes);

        release.Set();
        await Task.WhenAll(work);
        peak.ShouldBe(Limits.MaxConcurrentDecodes);
        (await reencoder.ReencodeAsync(Encode(400, 400, SKEncodedImageFormat.Png, SKColors.White), MinSide, MaxSide, CancellationToken.None))
            .Image.ShouldNotBeNull();
    }

    private static void InterlockedMax(ref int target, int value)
    {
        int current;
        while (value > (current = Volatile.Read(ref target)) && Interlocked.CompareExchange(ref target, value, current) != current)
        {
        }
    }

    private static async Task WaitUntilAsync(Func<bool> condition)
    {
        for (var i = 0; i < 200 && !condition(); i++)
        {
            await Task.Delay(10);
        }

        condition().ShouldBeTrue();
    }

    [Fact]
    public void Reencode_SmallPng_KeepsSizeAndTransparency()
    {
        var png = Encode(400, 420, SKEncodedImageFormat.Png, new SKColor(200, 30, 60, 128));

        var image = ImageReencoder.TryReencode(png, MinSide, MaxSide, Limits, out var error);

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

        var image = ImageReencoder.TryReencode(jpeg, MinSide, MaxSide, Limits, out var error);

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
        ImageReencoder.TryReencode(Encode(width, height, SKEncodedImageFormat.Png, SKColors.Black), MinSide, MaxSide, Limits, out var error)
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
            ImageReencoder.TryReencode(bytes, MinSide, MaxSide, Limits, out var error).ShouldBeNull();
            error.ShouldBe("invalid_format");
        }
    }

    [Fact]
    public void Reencode_DropsMetadataChunks()
    {
        var png = WithTextChunk(Encode(400, 400, SKEncodedImageFormat.Png, SKColors.White), "Author", "Defne Kaya");
        Encoding.Latin1.GetString(png).ShouldContain("Defne Kaya");

        var image = ImageReencoder.TryReencode(png, MinSide, MaxSide, Limits, out _);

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
