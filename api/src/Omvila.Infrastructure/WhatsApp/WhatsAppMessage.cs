namespace Omvila.Infrastructure.WhatsApp;

/// <summary>Meta onaylı şablonla gidecek mesaj; serbest metin gönderilemez (ürün kuralı 3).</summary>
/// <param name="PhoneE164">Alıcı, E.164.</param>
/// <param name="TemplateName">Onaylı şablonun adı (bildirimler.md § WhatsApp şablonları).</param>
/// <param name="Parameters">Gövde değişkenleri, sırayla <c>{{1}}</c>, <c>{{2}}</c>…</param>
/// <param name="Body">Değişkenleri doldurulmuş metin: sağlayıcıya gitmez, sahte sağlayıcı günlüğü ve bildirim kaydı içindir.</param>
/// <param name="IsOneTimeCode">Doğrulama kodu: Authentication şablonu, öncelikli kuyruk (ayrı uç).</param>
public sealed record WhatsAppMessage(
    string PhoneE164, string TemplateName, IReadOnlyList<string> Parameters, string Body, bool IsOneTimeCode = false);
