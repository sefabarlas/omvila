using NodaTime;

namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Markanın OMVILA İşletme cihazı (push jetonu dönmez).</summary>
/// <param name="UserId">Cihazın kullanıcısı.</param>
/// <param name="Platform">iOS veya Android.</param>
/// <param name="AppVersion">Son bildirilen sürüm.</param>
/// <param name="LastSeenUtc">Son görülme.</param>
public sealed record PlatformBrandDevice(Guid UserId, string Platform, string AppVersion, Instant LastSeenUtc);
