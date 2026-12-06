namespace Omvila.Modules.Scheduling.Features.Appointments;

/// <summary>Kapora çözümünün randevu dışı girdileri (sureler-ve-ayarlar.md § Kapora).</summary>
/// <param name="CustomerNoShowCount">Müşteri kartının gelmeme sayısı (riskli müşteri kuralı).</param>
/// <param name="TransferCodePrefix">Aktif hesabın açıklama kodu öneki.</param>
/// <param name="TransferWindow">Aktif hesabın havale süresi (TransferWindowMinutes).</param>
/// <param name="RequestedBySalon">Panelde "Kapora iste" (B4): politika aranmaz, tutar salonun veya hizmet ayarının (T-161).</param>
/// <param name="SalonAmount">Salonun girdiği tutar; verilmezse hizmetlerin kapora ayarından.</param>
internal sealed record DepositTerms(
    int CustomerNoShowCount,
    string TransferCodePrefix,
    NodaTime.Duration TransferWindow,
    bool RequestedBySalon = false,
    Omvila.SharedKernel.Money? SalonAmount = null);
