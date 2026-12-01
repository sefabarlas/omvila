using NodaTime;
using Omvila.Modules.Integrations.Domain;

namespace Omvila.Modules.Integrations.Features.GoogleCalendar;

/// <summary>
/// Sözleşme GoogleCalendarConnection. Bağlantı yoksa NotConnected; TokenExpired "Google Takvim bağlantısı koptu" (Durumlar).
/// Yalnız oturumdaki personelin kendi bağlantısı için kurulur; tam adres yalnız Active iken (T-137).
/// </summary>
internal sealed record GoogleCalendarConnection(string Status, string? AccountEmailMasked, string? AccountEmail, Instant? ConnectedUtc, Instant? LastSyncedUtc)
{
    public static GoogleCalendarConnection NotConnected { get; } = new("NotConnected", null, null, null, null);

    public static GoogleCalendarConnection From(CalendarLink? link) =>
        link is null
            ? NotConnected
            : new(
                link.Status.ToString(),
                link.AccountEmailMasked,
                link.Status == CalendarLinkStatus.Active ? link.AccountEmail : null,
                link.ConnectedUtc,
                link.LastSyncedUtc);
}
