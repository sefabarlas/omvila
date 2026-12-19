namespace Omvila.Modules.Customers.Contracts;

/// <summary>Sözleşme MessageChannel: randevu mesajlarının ve doğrulama kodunun kanalı (K3).</summary>
public enum MessageChannel
{
    /// <summary>WhatsApp (ulaşmazsa SMS).</summary>
    WhatsApp,

    /// <summary>Yalnız SMS.</summary>
    Sms,
}
