namespace Omvila.Infrastructure.Files;

/// <summary>
/// appsettings "ImageProcessing": yüklenen resmin çözme sınırları (guvenlik-kvkk.md § Dosya yükleme; A3 bulgu 17).
/// Değerler sureler-ve-ayarlar.md § Dosya yükleme tablosundadır.
/// </summary>
public sealed class ImageProcessingOptions
{
    public const string Section = "ImageProcessing";

    /// <summary>Başlıkta bildirilen kaynak piksel alanı en fazla (sıkıştırma bombası; aşan resim çözülmez, invalid_format).</summary>
    public long MaxSourcePixels { get; set; }

    /// <summary>
    /// Bellekte çözülen bitmap'in piksel alanı en fazla (piksel başına 4 bayt). JPEG ölçekli çözülür (1/8 adımlarla, uzun kenar
    /// hedefin altına inmeden); ölçeklenemeyen (PNG) veya ölçekli hâli de büyük kalan resim too_large.
    /// </summary>
    public long MaxDecodedPixels { get; set; }

    /// <summary>Aynı anda çözülen resim sayısı en fazla (süreç geneli); fazlası sırada bekler.</summary>
    public int MaxConcurrentDecodes { get; set; }

    internal bool IsValid() =>
        MaxSourcePixels > 0 && MaxDecodedPixels > 0 && MaxDecodedPixels <= MaxSourcePixels && MaxConcurrentDecodes > 0;
}
