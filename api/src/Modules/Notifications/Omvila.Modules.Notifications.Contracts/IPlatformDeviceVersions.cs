using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Platform paneli "Uygulama sürümleri" cihaz sayımı (T-183; alan-modeli.md § Device: App, Platform, AppVersion, LastSeenUtc). Platform
/// servisidir (ADR-0006): yalnız admin yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar.
/// </summary>
public interface IPlatformDeviceVersions
{
    /// <summary>
    /// <paramref name="seenSinceUtc"/>'den beri görülen, aktif ve sürümü <paramref name="major"/>.<paramref name="minor"/>.<paramref name="patch"/>'ten
    /// eski kayıtlı cihaz sayısı. Sürümü üç sayı biçiminde olmayan kayıt sayılmaz; karşılaştırma sayısaldır.
    /// </summary>
    /// <param name="app">Device.App: Customer veya Business.</param>
    /// <param name="platform">iOS veya Android.</param>
    /// <param name="major">Sürümün ilk sayısı.</param>
    /// <param name="minor">İkinci sayı.</param>
    /// <param name="patch">Üçüncü sayı.</param>
    /// <param name="seenSinceUtc">Pencerenin başı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int> CountOlderThanAsync(string app, string platform, int major, int minor, int patch, Instant seenSinceUtc, CancellationToken ct);
}
