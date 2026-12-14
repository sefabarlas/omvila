import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/owner/presentation/sms_screen.dart';

import '../helpers/owner_fixtures.dart';

// Kural: T-176 (8): gönderilen sayısı, gönderen adı ve kontör uyarısı açık
// kanala göre yazılır (panelle aynı).
void main() {
  final whatsApp = MessageChannels(whatsAppEnabled: true, smsEnabled: false);
  final both = MessageChannels(whatsAppEnabled: true, smsEnabled: true);
  final sms = MessageChannels(whatsAppEnabled: false, smsEnabled: true);
  final overview = SmsOverview.fromJson(smsOverviewJson());

  test('bu ay gönderilen', () {
    expect(sentThisMonthText(overview, whatsApp), (862, 'WhatsApp mesajı'));
    expect(sentThisMonthText(overview, both), (0, 'SMS · 862 WhatsApp'));
    expect(sentThisMonthText(overview, sms), (0, 'SMS'));
  });

  test('kontör biterse', () {
    expect(
      creditsEndNote(whatsApp),
      'Kontör biterse WhatsApp mesajı gönderilmez.',
    );
    expect(
      creditsEndNote(both),
      'Kontör biterse WhatsApp mesajı ve SMS gönderilmez.',
    );
    expect(creditsEndNote(sms), 'Kontör biterse SMS gönderilmez.');
  });

  test('gönderen adı', () {
    expect(senderStatusLine(overview.sender), 'operatör onaylı');
    expect(
      senderStatusLine(overview.sender, smsEnabled: false),
      'SMS açılınca kullanılır',
    );
  });
}
