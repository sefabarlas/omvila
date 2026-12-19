namespace Omvila.Modules.Integrations.Contracts;

/// <summary>
/// Google Takvim sağlayıcısının açık olup olmadığı (K7, T-181; sözleşme ManageSession.googleCalendarEnabled). Kapalıyken bağlanılamaz;
/// istemciler Google Takvim kartını ve menü satırını gizler.
/// </summary>
public interface ICalendarAvailability
{
    /// <summary>Sağlayıcı seçili ve yapılandırılmış, web geri dönüş adresi tanımlı.</summary>
    bool IsGoogleCalendarEnabled { get; }
}
