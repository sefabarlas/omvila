namespace Omvila.Infrastructure.Files;

/// <summary>Yeniden kodlanmış resim (meta verisiz).</summary>
public sealed record ReencodedImage(byte[] Content, string ContentType, string Extension, int Width, int Height);
