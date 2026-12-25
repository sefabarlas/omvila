namespace Omvila.Modules.Scheduling.Contracts;

/// <summary>Markanın açık randevuları (platform paneli "Markayı askıya al" penceresi; T-189).</summary>
/// <param name="Upcoming">Başlangıcı gelmemiş onaylı randevular.</param>
/// <param name="Pending">Onay veya kapora bekleyen talepler.</param>
public sealed record PlatformOpenAppointments(int Upcoming, int Pending);
