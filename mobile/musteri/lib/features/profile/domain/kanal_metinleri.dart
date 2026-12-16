import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

// Kanal adı geçen metinler (acik-sorular.md T-176 (8)). Profil henüz
// okunmadıysa kanal anılmaz, "mesaj" denir.

/// "WhatsApp'tan", "SMS ile"; bilinmiyorsa "mesajla".
String mesajYolu(MessageChannels? kanallar) => kanallar?.via ?? 'mesajla';

/// "size WhatsApp mesajı gelir", "size SMS gelir".
String mesajAdi(MessageChannels? kanallar) => switch (kanallar) {
  null => 'mesaj',
  MessageChannels(whatsAppEnabled: false) => 'SMS',
  _ => '${kanallar.names} mesajı',
};
