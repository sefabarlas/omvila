namespace Omvila.Infrastructure.Files;

/// <summary>Yeniden kodlama sonucu: resim ya da alan hata kodu (<c>invalid_format</c>, <c>too_small</c>, <c>too_large</c>).</summary>
public sealed record ReencodeResult(ReencodedImage? Image, string? ErrorCode);
