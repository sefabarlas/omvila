namespace Omvila.Modules.Notifications.Contracts;

/// <summary>
/// Salon kullanıcısının hesabı silmesinde (sözleşme manageDeleteAccount; R1) Notifications'ın payı: kullanıcının bu markadaki uygulama
/// cihazları, bildirim paneli kayıtları ve bildirim tercihleri silinir (push jetonu ve bildirim metni kişisel veridir). Çağıranın
/// transaction'ında, markanın bağlamında çalışır.
/// </summary>
public interface IUserAppDataEraser
{
    /// <summary>Kullanıcının markadaki cihazlarını, bildirimlerini ve tercihlerini siler.</summary>
    /// <param name="brandId">Marka.</param>
    /// <param name="userId">Kullanıcı.</param>
    /// <param name="ct">İptal belirteci.</param>
    Task EraseAsync(Guid brandId, Guid userId, CancellationToken ct);
}
