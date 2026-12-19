namespace Omvila.Modules.Customers.Contracts;

/// <summary>
/// Müşterinin randevu mesajı kanal tercihi, marka başına (KARAR-GUNLUGU K3; sözleşme MessageChannel). Tercih rıza defterinde
/// <see cref="ConsentType.WhatsAppMessages"/> satırıdır: verildi = WhatsApp, verilmedi = SMS; kayıt yoksa WhatsApp sayılır.
/// Rıza kayıtları marka RLS'indedir: çağıran markanın veya platformun bağlamında çağırır.
/// </summary>
public interface IMessageChannelPreferences
{
    /// <summary>Telefonun bu markadaki son tercihi SMS mi (kayıt yoksa false).</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="phoneE164">Alıcı telefon.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<bool> PrefersSmsAsync(Guid brandId, string phoneE164, CancellationToken ct);

    /// <summary>Son tercih, marka başına: true = WhatsApp, false = SMS; kayıt yoksa satır yok.</summary>
    /// <param name="customerId">Global müşteri.</param>
    /// <param name="brandIds">Markalar.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task<IReadOnlyDictionary<Guid, bool>> LatestAsync(Guid customerId, IReadOnlyCollection<Guid> brandIds, CancellationToken ct);

    /// <summary>
    /// Tercihi yazar; son kayıt aynı değerdeyse satır yazılmaz (defter yalnız eklenir). Kayıt yoksa seçilen kanal yazılır.
    /// </summary>
    /// <param name="choice">Seçim.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task RecordAsync(MessageChannelChoice choice, CancellationToken ct);
}
