namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Markanın bir penceredeki iletilemeyen mesajları (yalnız sayı; alıcı ve metin yoktur).</summary>
/// <param name="AttemptedCount">Denenen mesaj: gönderilenler ve iletilemeyenler.</param>
/// <param name="Groups">Neden ve kanala göre iletilemeyenler, sayısı çoktan aza.</param>
public sealed record PlatformUndeliveredMessages(int AttemptedCount, IReadOnlyList<PlatformUndeliveredGroup> Groups);
