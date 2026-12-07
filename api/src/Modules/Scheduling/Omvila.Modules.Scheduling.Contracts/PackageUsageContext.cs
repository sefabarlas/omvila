using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>
/// Paket seans kullanımının randevu bilgisi (Sales: müşteri kartı Paketler, "Seans geri ver"; sözleşme PackageSessionUsageView).
/// </summary>
/// <param name="AppointmentId">Randevu.</param>
/// <param name="StartUtc">Randevu başlangıcı.</param>
/// <param name="StaffName">Kalemin personelinin ad soyadı; yoksa null.</param>
/// <param name="IsNoShow">Randevu Gelmedi (seans yanmıştır; T-164).</param>
public sealed record PackageUsageContext(Guid AppointmentId, Instant StartUtc, string? StaffName, bool IsNoShow);
