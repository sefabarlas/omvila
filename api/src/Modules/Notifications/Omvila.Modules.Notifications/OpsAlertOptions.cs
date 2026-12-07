using System.Net.Mail;

namespace Omvila.Modules.Notifications;

/// <summary>
/// "Platform" bölümünden OMVILA ekibinin işletim alarmı adresi (sureler-ve-ayarlar.md OpsAlertEmail; T-167). Platform modülünün
/// ayar sınıfı modül içi olduğundan Notifications yalnız bu anahtarı kendi sınıfıyla okur. Boşsa e-posta gitmez, alarm yalnız
/// günlüktedir. Depoda adres yoktur; ortamdan verilir (<c>Platform__OpsAlertEmail</c>).
/// </summary>
public sealed class OpsAlertOptions
{
    public const string Section = "Platform";

    public string OpsAlertEmail { get; set; } = string.Empty;

    internal bool IsValid() => string.IsNullOrWhiteSpace(OpsAlertEmail) || MailAddress.TryCreate(OpsAlertEmail, out _);
}
