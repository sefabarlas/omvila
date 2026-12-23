namespace Omvila.Modules.Identity.Contracts;

/// <summary>
/// Markaların giriş bilgisi (platform paneli marka detayı; Dilim 12, T-185). Platform okuma servisidir (ADR-0006): yalnız admin
/// yüzeyinin platform bağlamında çağrılır, başka bağlamda istisna atar. Telefon ve IP dönmez.
/// </summary>
public interface IBrandSignInDirectory
{
    /// <summary>
    /// Markanın kullanıcıları arasında en son giriş; kimse girmediyse null. Aynı zamanda platform kullanıcısı olan üyenin (T-128)
    /// platform paneline girişi de sayılır.
    /// </summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<BrandSignInInfo?> GetLastSignInAsync(Guid brandId, CancellationToken ct);
}
