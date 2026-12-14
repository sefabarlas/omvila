import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/features/profile/domain/kanal_metinleri.dart';

// Kural: T-176 (8); profil okunmadan kanal anılmaz.
void main() {
  test('mesaj yolu ve adı', () {
    expect(mesajYolu(null), 'mesajla');
    expect(mesajAdi(null), 'mesaj');
    final whatsApp = MessageChannels(whatsAppEnabled: true, smsEnabled: false);
    expect(mesajYolu(whatsApp), "WhatsApp'tan");
    expect(mesajAdi(whatsApp), 'WhatsApp mesajı');
    final both = MessageChannels(whatsAppEnabled: true, smsEnabled: true);
    expect(mesajYolu(both), "WhatsApp'tan, ulaşmazsa SMS ile");
    expect(mesajAdi(both), 'WhatsApp veya SMS mesajı');
    final sms = MessageChannels(whatsAppEnabled: false, smsEnabled: true);
    expect(mesajYolu(sms), 'SMS ile');
    expect(mesajAdi(sms), 'SMS');
  });
}
