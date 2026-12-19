namespace Omvila.Infrastructure.WhatsApp;

/// <summary>
/// Sözleşme MessageChannels, bir markaya bağlı yanıtlarda (ManageSession, PublicBrand, PublicAppointment): platformun açık kanalları
/// ve markanın "Müşteri mesajlarını WhatsApp ile gönder" anahtarı (H-07 K3). <see cref="MessageChannels.ForBrand"/> ile oluşur.
/// </summary>
/// <param name="WhatsAppEnabled">Markanın müşteri mesajları WhatsApp'tan gider.</param>
/// <param name="SmsEnabled">SMS gönderimi açık.</param>
public sealed record BrandMessageChannels(bool WhatsAppEnabled, bool SmsEnabled);
