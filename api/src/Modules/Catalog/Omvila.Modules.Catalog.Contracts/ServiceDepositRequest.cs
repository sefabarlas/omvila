namespace Omvila.Modules.Catalog.Contracts;

/// <summary><see cref="IServiceDeposits.ResolveAsync"/> girdisi.</summary>
/// <param name="IsOnlineChannel">Randevu kanalı Online mı (panel ve telefon kendiliğinden kapora istemez).</param>
/// <param name="CustomerNoShowCount">Markadaki müşteri kartının gelmeme sayısı (riskli müşteri kuralı).</param>
/// <param name="Items">Kalemler.</param>
/// <param name="RequestedBySalon">
/// Salon panelde "Kapora iste" dedi (B4): marka politikası ve riskli müşteri kuralı aranmaz, hizmetin tanımlı tutarı veya
/// yüzdesi önerilir ("Hiç isteme" hizmet katkı vermez).
/// </param>
public sealed record ServiceDepositRequest(
    bool IsOnlineChannel, int CustomerNoShowCount, IReadOnlyList<ServiceDepositItem> Items, bool RequestedBySalon = false);
