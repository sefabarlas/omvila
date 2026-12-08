using NodaTime;

namespace Omvila.Infrastructure.Retention;

/// <summary>
/// Saklama süresi dolan kayıtları silen modül katkısı (guvenlik-kvkk.md § Saklama; T-169). Her modül yalnız kendi tablolarını
/// siler veya kişisel alanlarını boşaltır (modül sınırı); <see cref="PurgeExpiredRecords"/> hepsini aynı platform kapsamlı
/// transaction'da çağırır. Süreler <c>PlatformDefaults</c>'tadır.
/// </summary>
public interface IExpiredRecordPurger
{
    /// <summary>Kararlı ad (günlükte sayıyla yazılır).</summary>
    string Name { get; }

    /// <summary>Silinen veya boşaltılan satır sayısını döner.</summary>
    /// <param name="now">Şimdi (IClock).</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<int> PurgeAsync(Instant now, CancellationToken ct);
}
