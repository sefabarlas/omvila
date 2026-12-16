namespace Omvila.Infrastructure.WhatsApp;

public enum WhatsAppDeliveryStatus
{
    /// <summary>Kuyrukta veya gönderildi, alıcıya henüz ulaşmadı (ör. telefon kapalı).</summary>
    Pending,

    /// <summary>Teslim edildi (okundu dahil).</summary>
    Delivered,

    /// <summary>Teslim edilemedi (ör. numarada WhatsApp yok); sağlayıcı krediyi iade eder.</summary>
    Failed,
}
