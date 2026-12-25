using NodaTime;

namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>Markanın bir askı süresi (geçmiş veya süren; T-189).</summary>
/// <param name="FromUtc">Askıya alındığı an.</param>
/// <param name="ToUtc">Yeniden açıldığı an; süren askıda null.</param>
public sealed record BrandSuspensionPeriod(Instant FromUtc, Instant? ToUtc)
{
    /// <summary>[<paramref name="start"/>, <paramref name="end"/>] aralığı askı süresine değiyor mu.</summary>
    /// <param name="start">Aralık başı.</param>
    /// <param name="end">Aralık sonu.</param>
    public bool Overlaps(Instant start, Instant end) => end >= FromUtc && (ToUtc is not { } to || start <= to);
}
