using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Elle SMS önizlemesi.</summary>
/// <param name="PreviewText">Gidecek metin (kapora metninde IBAN maskeli).</param>
/// <param name="Credits">Harcanacak kontör (gerçek metnin parça sayısı).</param>
/// <param name="DeferredUntilUtc">Sessiz saat nedeniyle kaydırılacağı an; hemen gidecekse null.</param>
public sealed record CustomerSmsDraft(string PreviewText, int Credits, Instant? DeferredUntilUtc);
