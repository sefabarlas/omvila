/// Mesajın hangi kanaldan gittiğini anan metinler (acik-sorular.md T-176 (8));
/// `packages/ui-web/src/channels` ile aynı kurallar. Düğme ve başlıklar kanal
/// anmaz, kanal yalnız açıklama satırındadır.
library;

import 'package:omvila_api/omvila_api.dart';

/// Kanal bilgisi yoksa (eski sunucu) yalnız SMS varsayılır.
MessageChannels resolveChannels(MessageChannels? channels) =>
    channels ?? MessageChannels(whatsAppEnabled: false, smsEnabled: true);

/// Kanal adlarının cümle içindeki hâlleri.
extension MessageChannelTexts on MessageChannels {
  /// "WhatsApp'tan", "WhatsApp'tan, ulaşmazsa SMS ile", "SMS ile".
  String get via => switch ((whatsAppEnabled, smsEnabled)) {
    (false, _) => 'SMS ile',
    (true, true) => "WhatsApp'tan, ulaşmazsa SMS ile",
    (true, false) => "WhatsApp'tan",
  };

  /// "WhatsApp'tan da", "SMS ile de".
  String get alsoVia => '$via ${whatsAppEnabled && !smsEnabled ? 'da' : 'de'}';

  /// "WhatsApp", "WhatsApp veya SMS", "SMS".
  String get names => switch ((whatsAppEnabled, smsEnabled)) {
    (false, _) => 'SMS',
    (true, true) => 'WhatsApp veya SMS',
    (true, false) => 'WhatsApp',
  };
}

/// "0532 *** ** 05 numarasına WhatsApp'tan 6 haneli kod gönderdik."; sunucu
/// kanalı söylemediyse kanal anılmaz.
String codeSentText(OtpChallengeResponse challenge) {
  final channel = challenge.channel;
  final via = channel == null
      ? ''
      : '${_codeChannels(channel, fallback: challenge.smsFallback).via} ';
  return '${challenge.phoneMasked} numarasına ${via}6 haneli kod gönderdik.';
}

MessageChannels _codeChannels(MessageChannel channel, {bool? fallback}) =>
    MessageChannels(
      whatsAppEnabled: channel == MessageChannel.whatsApp,
      smsEnabled: channel == MessageChannel.sms || (fallback ?? false),
    );
