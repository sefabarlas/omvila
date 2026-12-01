namespace Omvila.Modules.Notifications.Templates;

/// <summary>Haftalık özetin sayıları (brif C9): taslak ve iptal dışı randevular, tamamlanan, gelmeyen, net tahsilat (kuruş).</summary>
internal sealed record WeeklyFigures(int Appointments, int Completed, int NoShows, long CollectedMinor)
{
    public bool IsEmpty => Appointments == 0 && CollectedMinor == 0;
}
