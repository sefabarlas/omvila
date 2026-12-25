using Omvila.SharedKernel;

namespace Omvila.Modules.Tenancy.Contracts;

/// <summary>
/// Platform paneli için marka okuma ve marka durumu yazımı (Markalar, marka detayı, genel bakış; K4). Platform okuma servisidir
/// (ADR-0006): yalnız admin yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Platform marka verisini
/// değiştirmez; tek yazım platform kavramı olan durumdur (askıya alma / yeniden açma).
/// </summary>
public interface IPlatformBrandDirectory
{
    /// <summary>Arşivlenmemiş bütün markalar (platform ölçeğinde marka sayısı küçüktür; birleştirme Platform'da).</summary>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<PlatformBrandRow>> ListAsync(CancellationToken ct);

    /// <summary>Tek marka ve şubeleri; yoksa null.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<PlatformBrandProfile?> GetAsync(Guid brandId, CancellationToken ct);

    /// <summary>
    /// Kurulum adımları (marka detayı "Kurulum"; Dilim 12). Salon panelindeki listeyle aynı kural; yalnız okur, tamamlanan
    /// kurulumda marka durumunu değiştirmez.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyList<OnboardingProgress>> GetOnboardingAsync(Guid brandId, CancellationToken ct);

    /// <summary>"Askıya al": Onboarding / Active → Suspended; marka yoksa 404, geçiş geçersizse 409 invalid_state_transition.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="messageToBrand">Salona yazılacak not.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Result> SuspendAsync(Guid brandId, string messageToBrand, CancellationToken ct);

    /// <summary>"Yeniden aç": Suspended → askıdan önceki durum; marka yoksa 404, askıda değilse 409 invalid_state_transition.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<Result> ReopenAsync(Guid brandId, CancellationToken ct);
}
