using System.Net.Mail;

namespace Omvila.Modules.Notifications;

/// <summary>
/// "Platform" bölümünden OMVILA ekibinin adresi (sureler-ve-ayarlar.md OpsAlertEmail; T-167, T-180) ve ekip e-postalarındaki
/// platform paneli bağlantılarının kökü (AdminPanelBaseUrl). Platform modülünün ayar sınıfı modül içi olduğundan Notifications
/// yalnız bu anahtarları kendi sınıfıyla okur. Adres boşsa e-posta gitmez; kök boşsa e-postada buton yazılmaz. Depoda adres
/// yoktur; ortamdan verilir (<c>Platform__OpsAlertEmail</c>).
/// </summary>
public sealed class OpsAlertOptions
{
    public const string Section = "Platform";

    public string OpsAlertEmail { get; set; } = string.Empty;

    public string AdminPanelBaseUrl { get; set; } = string.Empty;

    /// <summary>Platform panelinde yol (ör. <c>onay</c>); kök tanımlı değilse null.</summary>
    internal Uri? AdminLink(string path) =>
        Uri.TryCreate(AdminPanelBaseUrl, UriKind.Absolute, out var root) ? new Uri(root, path) : null;

    internal bool IsValid() =>
        (string.IsNullOrWhiteSpace(OpsAlertEmail) || MailAddress.TryCreate(OpsAlertEmail, out _))
        && (string.IsNullOrWhiteSpace(AdminPanelBaseUrl)
            || (Uri.TryCreate(AdminPanelBaseUrl, UriKind.Absolute, out var root) && root.AbsolutePath.EndsWith('/')));
}
