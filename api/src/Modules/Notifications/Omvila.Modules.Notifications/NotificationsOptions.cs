namespace Omvila.Modules.Notifications;

/// <summary>appsettings "Notifications" bölümü (gönderim işinin teknik ayarları).</summary>
public sealed class NotificationsOptions
{
    public const string Section = "Notifications";

    public int DispatchIntervalSeconds { get; set; }

    public int BatchSize { get; set; }

    /// <summary>Toplam gönderim denemesi; bu sayıdaki başarısızlıkta mesaj Failed olur (dilim-03 kriter 10: 5).</summary>
    public int MaxAttempts { get; set; }

    /// <summary>İlk tekrar denemesinin gecikmesi; her başarısızlıkta iki katına çıkar.</summary>
    public int RetryBaseDelaySeconds { get; set; }

    /// <summary>Geri çekilme gecikmesinin üst sınırı.</summary>
    public int RetryMaxDelaySeconds { get; set; }

    /// <summary>Haftalık özet adaylarını tarama aralığı (QueueWeeklySummaries; T-146).</summary>
    public int QueueWeeklySummariesIntervalMinutes { get; set; }

    /// <summary>WhatsApp teslim durumunu sorgulama aralığı (PollWhatsAppDeliveries; T-176).</summary>
    public int WhatsAppStatusIntervalSeconds { get; set; }

    /// <summary>
    /// Sorguyla raporlanan SMS'in (Mutlucell) teslim durumunu sorgulama aralığı (PollSmsDeliveries; T-03). Mutlucell bekleyen mesaj
    /// varken en fazla 15 dakikada bir sorgu ister; daha kısası hesabı kilitletebilir.
    /// </summary>
    public int SmsStatusIntervalSeconds { get; set; }

    internal bool IsValid() =>
        DispatchIntervalSeconds > 0 && BatchSize > 0 && MaxAttempts > 0 && QueueWeeklySummariesIntervalMinutes > 0
        && WhatsAppStatusIntervalSeconds > 0 && SmsStatusIntervalSeconds > 0
        && RetryBaseDelaySeconds > 0 && RetryMaxDelaySeconds >= RetryBaseDelaySeconds;
}
