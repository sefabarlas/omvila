namespace Omvila.Infrastructure.WhatsApp;

public enum WhatsAppSendStatus
{
    /// <summary>Sağlayıcı mesajı kuyruğa aldı; teslim edildiği anlamına gelmez.</summary>
    Accepted,

    /// <summary>Kanal kapalı (sağlayıcı seçilmemiş): sıradaki kanala geçilir.</summary>
    Disabled,

    /// <summary>Tekrar denemenin anlamı olmayan hata (geçersiz numara, şablon uyuşmazlığı).</summary>
    Rejected,

    /// <summary>Geçici hata (ağ, yetki, sağlayıcı arızası): geri çekilmeyle yeniden denenir.</summary>
    Failed,

    /// <summary>
    /// Sağlayıcının istek sınırı doldu (bütçe veya HTTP 429): mesaj gitmedi; deneme sayılmadan bir pencere sonra yeniden denenir.
    /// </summary>
    Throttled,
}
