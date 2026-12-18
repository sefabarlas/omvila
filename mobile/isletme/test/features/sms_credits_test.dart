import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;
import 'subscription_test.dart' show expectPlainText, panelManaged;

// Kural: dilim-10 Parça 3 (Kontor, GonderenAdi). Mağaza R2 (17 Aralık 2026;
// Apple 3.1.1, Play ödeme politikası): uygulamada kontör alınmaz; "Kontör
// al", paket listesi ve havale bilgisi yok, yerine bağlantısız "Kontör ve
// abonelik salon panelinden yönetilir.". Gönderen adı operatör biçimine
// çevrilir (3–11, büyük Latin harf ve rakam).
void main() {
  const smsPath = '/api/v1/manage/brand/sms';
  const senderPath = '/api/v1/manage/brand/sms-sender';

  Future<Harness> open(WidgetTester tester) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', smsPath, smsOverviewJson())
        ..reply('POST', senderPath, smsOverviewJson()['sender'], status: 201),
    );
    await tap(tester, find.text('SMS ve kontör'));
    return h;
  }

  test('gönderen adı operatör biçimine çevrilir', () {
    expect(normalizeSenderName('Kuaför Çiğdem'), 'KUAFORCIGDEM');
    expect(normalizeSenderName('ışık-2'), 'ISIK2');
    expect(senderNamePattern.hasMatch('AB'), isFalse);
    expect(senderNamePattern.hasMatch('12345'), isFalse);
    expect(senderNamePattern.hasMatch('KUAFORALYA'), isTrue);
  });

  testWidgets('Personel rolünde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('SMS ve kontör'), findsNothing);
  });

  testWidgets('bakiye, gönderen adı; kontör al yok', (tester) async {
    final h = await open(tester);
    expect(find.text('1.240'), findsOneWidget);
    expect(find.text('bu tempoyla ~18 gün yeter'), findsOneWidget);
    expect(find.text('KUAFORALYA'), findsOneWidget);
    // Yalnız WhatsApp açık (T-176 (8)).
    expect(find.text('862'), findsOneWidget);
    expect(find.textContaining('WhatsApp mesajı · 1.904'), findsOneWidget);
    expect(find.text('SMS açılınca kullanılır'), findsOneWidget);
    expect(
      find.textContaining('Kontör biterse WhatsApp mesajı gönderilmez.'),
      findsOneWidget,
    );

    expectPlainText(tester, panelManaged);
    expect(find.text('Kontör al'), findsNothing);
    expect(
      find.textContaining(RegExp('havale', caseSensitive: false)),
      findsNothing,
    );
    expect(
      h.api.requests.where((r) => r.options.path.contains('credit')),
      isEmpty,
    );
    expect(h.launcher.opened, isEmpty);
  });

  testWidgets('gönderen adı başvurusu', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Adı değiştir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'kuaför defne');
    await tester.pump();
    expect(find.text('KUAFORDEFNE'), findsOneWidget);
    await tester.tap(find.text('Başvur'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', senderPath).single.body, {'name': 'KUAFORDEFNE'});
    expect(find.text('Başvurunuz alındı'), findsOneWidget);
  });
}
