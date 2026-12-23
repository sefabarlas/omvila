using NodaTime;

namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Marka detayı "Zaman çizelgesi": ilk randevuların oluşturulma anları.</summary>
/// <param name="FirstUtc">İlk randevu; yoksa null.</param>
/// <param name="FirstOnlineUtc">İlk online randevu; yoksa null.</param>
public sealed record PlatformFirstAppointments(Instant? FirstUtc, Instant? FirstOnlineUtc);
