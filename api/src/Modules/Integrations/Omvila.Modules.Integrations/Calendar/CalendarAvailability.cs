using Microsoft.Extensions.Options;
using Omvila.Modules.Integrations.Contracts;

namespace Omvila.Modules.Integrations.Calendar;

/// <summary>Bağlantı adresi üretmenin önkoşuluyla aynı kural (<c>CalendarConnections.CreateConnectUrl</c>): sağlayıcı açık ve web adresi var.</summary>
internal sealed class CalendarAvailability(ICalendarProvider provider, IOptions<CalendarOptions> options) : ICalendarAvailability
{
    public bool IsGoogleCalendarEnabled => provider.IsEnabled && options.Value.RedirectUris.Web is not null;
}
