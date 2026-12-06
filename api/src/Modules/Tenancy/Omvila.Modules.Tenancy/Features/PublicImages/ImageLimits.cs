namespace Omvila.Modules.Tenancy.Features.PublicImages;

/// <summary>Herkese açık resim için yükleme sınırları (T-159 (2), T-160 (2)).</summary>
/// <param name="MaxBytes">Dosya en fazla bu kadar bayt.</param>
/// <param name="MinSidePixels">İki kenar da en az bu kadar piksel.</param>
/// <param name="MaxSidePixels">Uzun kenar en fazla bu kadar piksele küçültülür.</param>
internal sealed record ImageLimits(long MaxBytes, int MinSidePixels, int MaxSidePixels);
