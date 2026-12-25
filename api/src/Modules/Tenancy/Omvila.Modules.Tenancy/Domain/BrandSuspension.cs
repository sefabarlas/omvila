using NodaTime;

namespace Omvila.Modules.Tenancy.Domain;

/// <summary>
/// Markanın bir askı süresi (alan-modeli.md § BrandSuspension). Marka yeniden açılınca <see cref="Brand.SuspendedUtc"/> boşaldığı için
/// geçmiş süreler burada kalır: MarkNoShows askıya denk gelen randevuyu sonradan Gelmedi yapmaz (K4). Not ve neden burada yoktur.
/// </summary>
internal sealed class BrandSuspension
{
    private BrandSuspension()
    {
    }

    public Guid Id { get; private set; }

    public Guid BrandId { get; private set; }

    public Instant SuspendedUtc { get; private set; }

    /// <summary>Yeniden açıldığı veya arşivlendiği an; süren askıda null.</summary>
    public Instant? EndedUtc { get; private set; }

    public static BrandSuspension Start(Guid id, Guid brandId, Instant now) => new() { Id = id, BrandId = brandId, SuspendedUtc = now };

    public void End(Instant now) => EndedUtc = now;
}
