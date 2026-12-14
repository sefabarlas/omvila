import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

// packages/ui-web/src/channels/channels.test.ts ile aynı örnekler.
void main() {
  final whatsApp = MessageChannels(whatsAppEnabled: true, smsEnabled: false);
  final both = MessageChannels(whatsAppEnabled: true, smsEnabled: true);
  final sms = MessageChannels(whatsAppEnabled: false, smsEnabled: true);

  test('kanal adları', () {
    expect(whatsApp.via, "WhatsApp'tan");
    expect(both.via, "WhatsApp'tan, ulaşmazsa SMS ile");
    expect(sms.via, 'SMS ile');
    expect(whatsApp.alsoVia, "WhatsApp'tan da");
    expect(both.alsoVia, "WhatsApp'tan, ulaşmazsa SMS ile de");
    expect(sms.alsoVia, 'SMS ile de');
    expect(both.names, 'WhatsApp veya SMS');
    expect(resolveChannels(null), sms);
  });

  test('kod metni kanalı sunucudan alır; söylenmediyse anmaz', () {
    OtpChallengeResponse challenge([MessageChannel? channel, bool? fallback]) =>
        OtpChallengeResponse(
          otpId: 'otp',
          expiresInSeconds: 180,
          resendAfterSeconds: 60,
          phoneMasked: '0532 *** ** 05',
          channel: channel,
          smsFallback: fallback,
        );
    expect(
      codeSentText(challenge(MessageChannel.whatsApp, false)),
      "0532 *** ** 05 numarasına WhatsApp'tan 6 haneli kod gönderdik.",
    );
    expect(
      codeSentText(challenge(MessageChannel.whatsApp, true)),
      "0532 *** ** 05 numarasına WhatsApp'tan, ulaşmazsa SMS ile 6 haneli "
      'kod gönderdik.',
    );
    expect(
      codeSentText(challenge(MessageChannel.sms)),
      '0532 *** ** 05 numarasına SMS ile 6 haneli kod gönderdik.',
    );
    expect(
      codeSentText(challenge()),
      '0532 *** ** 05 numarasına 6 haneli kod gönderdik.',
    );
  });
}
