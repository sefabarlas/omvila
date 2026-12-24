namespace Omvila.Modules.Notifications.Contracts;

/// <summary>Markanın bir penceredeki mesaj sonucu; kontör yetersizliği iki sayıda da yoktur.</summary>
/// <param name="Attempted">Gönderilen ve başarısız olan mesaj.</param>
/// <param name="Failed">Başarısız olan mesaj.</param>
public sealed record PlatformMessageFailures(int Attempted, int Failed);
