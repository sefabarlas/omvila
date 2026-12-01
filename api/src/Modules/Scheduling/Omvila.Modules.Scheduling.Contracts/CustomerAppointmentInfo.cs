using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Müşteri kartındaki randevu satırı (sözleşme CustomerAppointmentRow).</summary>
/// <param name="AppointmentId">Randevu.</param>
/// <param name="BranchId">Şube.</param>
/// <param name="StartUtc">Başlangıç.</param>
/// <param name="Status">AppointmentStatus metni.</param>
/// <param name="DisplayStatus">DisplayStatus metni.</param>
/// <param name="ServiceNames">Kalemlerin kopyalanan hizmet adları, sırayla.</param>
/// <param name="StaffNames">Kalemlerin personel adları (personel başına bir kez, sırayla).</param>
/// <param name="TotalAmountMinor">Kopyalanan kalem fiyatlarının toplamı (kuruş).</param>
/// <param name="CurrencyCode">Para birimi.</param>
/// <param name="Items">Kalemler (sırayla): hizmet adı ve paketten düşülüp düşülmediği.</param>
/// <param name="PayableAmountMinor">Toplamdan paketten düşülen (iptal edilmemiş) kalemler çıkarılmış tutar (kuruş).</param>
/// <param name="StaffIds">Personel kimlikleri, <paramref name="StaffNames"/> ile aynı sırada.</param>
public sealed record CustomerAppointmentInfo(
    Guid AppointmentId,
    Guid BranchId,
    Instant StartUtc,
    string Status,
    string DisplayStatus,
    IReadOnlyList<string> ServiceNames,
    IReadOnlyList<string> StaffNames,
    long TotalAmountMinor,
    string CurrencyCode,
    IReadOnlyList<CustomerAppointmentItemInfo> Items,
    long PayableAmountMinor,
    IReadOnlyList<Guid> StaffIds);
