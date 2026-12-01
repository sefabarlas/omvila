namespace Omvila.Infrastructure.Email;

/// <summary>Özet kutusunun tonu (tasarım bildirim-dagitim/Eposta*): olumlu durum ve randevu koyu yeşil, para, kontör ve uyarı açık sarı.</summary>
public enum EmailTone
{
    Marka,
    Uyari,

    /// <summary>İptal gibi nötr durum (durum-iptal-zemin / durum-iptal-metin); kırmızı kullanılmaz.</summary>
    Notr,
}
