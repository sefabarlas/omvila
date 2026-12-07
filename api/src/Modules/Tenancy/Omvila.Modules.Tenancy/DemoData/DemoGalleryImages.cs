using Omvila.Infrastructure.Email;
using SkiaSharp;

namespace Omvila.Modules.Tenancy.DemoData;

/// <summary>
/// Demo galerisi için soyut görseller (T-165 (9)): gerçek kişi fotoğrafı yok. Renkler tasarım tokenlarından üretilen
/// <see cref="EmailColors"/>'tan; tasarım tuvalindeki galeri çizimleriyle aynı biçimler (4:3, 1024 × 768).
/// </summary>
internal static class DemoGalleryImages
{
    private const int Width = 1024;
    private const int Height = 768;

    // Tuval 400 × 300 birimle çizildi; 1024 / 400 = 2,56.
    private const float Unit = Width / 400f;

    public static int Count => Painters.Length;

    private static readonly Action<SKCanvas>[] Painters =
    [
        c =>
        {
            Fill(c, EmailColors.BlokKum);
            Circle(c, EmailColors.ZeminMarka, 300, 120, 88);
            Rect(c, EmailColors.BlokVurgu, 40, 200, 150, 70, 14);
        },
        c =>
        {
            Fill(c, EmailColors.ZeminMarka);
            Circle(c, EmailColors.Marka, 80, 260, 120);
            Rect(c, EmailColors.BlokKum, 230, 40, 110, 110, 26);
        },
        c =>
        {
            Fill(c, EmailColors.ZeminVurguYumusak);
            Rect(c, EmailColors.BlokVurgu, 60, 60, 160, 180, 80);
            Circle(c, EmailColors.ZeminMarka, 300, 90, 40);
        },
        c =>
        {
            Fill(c, EmailColors.BlokVurgu);
            Circle(c, EmailColors.BlokKum, 200, 150, 96);
            Circle(c, EmailColors.ZeminMarka, 200, 150, 44);
        },
    ];

    /// <summary>Sıradaki görsel, JPEG.</summary>
    public static byte[] Render(int index)
    {
        using var surface = SKSurface.Create(new SKImageInfo(Width, Height));
        Painters[index % Painters.Length](surface.Canvas);
        using var image = surface.Snapshot();
        using var data = image.Encode(SKEncodedImageFormat.Jpeg, 90);
        return data.ToArray();
    }

    private static void Fill(SKCanvas canvas, string hex) => canvas.Clear(SKColor.Parse(hex));

    private static void Circle(SKCanvas canvas, string hex, float cx, float cy, float r)
    {
        using var paint = Paint(hex);
        canvas.DrawCircle(cx * Unit, cy * Unit, r * Unit, paint);
    }

    private static void Rect(SKCanvas canvas, string hex, float x, float y, float w, float h, float radius)
    {
        using var paint = Paint(hex);
        canvas.DrawRoundRect(x * Unit, y * Unit, w * Unit, h * Unit, radius * Unit, radius * Unit, paint);
    }

    private static SKPaint Paint(string hex) => new() { Color = SKColor.Parse(hex), IsAntialias = true };
}
