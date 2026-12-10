namespace Omvila.Infrastructure.Sms;

/// <param name="PhoneE164">Alıcı, E.164.</param>
/// <param name="Sender">Gönderen başlığı (OMVILA veya salonun onaylı başlığı).</param>
/// <param name="Body">Gönderilecek metin (bildirimler.md: ≤ 150 karakter = 1 kontör; sağlayıcı BTK "Bxxx" kodunu ekler).</param>
/// <param name="Unicode">
/// Metin GSM-7 Türkçe tabloya sığmıyor (UCS-2 gerekir). Kontör hesabıyla aynı karar (<c>SmsEncoding</c>); sağlayıcı kodlamayı buna göre seçer.
/// </param>
public sealed record SmsMessage(string PhoneE164, string Sender, string Body, bool Unicode = false);
