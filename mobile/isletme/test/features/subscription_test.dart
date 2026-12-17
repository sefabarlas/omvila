import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/owner/data/subscription_repository.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;

/// Mağaza R2 bilgi metni (bağlantısız düz metin).
const panelManaged = 'Kontör ve abonelik salon panelinden yönetilir.';

/// Metin bir dokunma hedefinin içinde değil (bağlantı veya buton yok).
void expectPlainText(WidgetTester tester, String text) {
  final f = find.text(text);
  expect(f, findsOneWidget);
  for (final type in [InkWell, GestureDetector, ButtonStyleButton]) {
    expect(find.ancestor(of: f, matching: find.byType(type)), findsNothing);
  }
}

// Kural: dilim-06 ve dilim-10 Parça 3 (Abonelik): yalnız subscription.manage
// (Owner); faturalar bilgi amaçlı, PDF paylaşılır. Mağaza R2 (17 Aralık
// 2026; Apple 3.1.1, Play ödeme politikası): uygulamada satın alma yok;
// havale bilgisi, "Havaleyi bildir" ve ödemeye çağıran şerit metni yok,
// yerine bağlantısız "Kontör ve abonelik salon panelinden yönetilir.".
void main() {
  const subPath = '/api/v1/manage/subscription';
  const invoicesPath = '/api/v1/manage/subscription/invoices';

  Future<Harness> open(WidgetTester tester, {bool pending = false}) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', subPath, subscriptionJson(pending: pending))
        ..reply('GET', invoicesPath, invoicesJson())
        ..reply('GET', '$invoicesPath/$invoiceId/pdf', '%PDF-1.4'),
    );
    await tap(tester, find.text('Abonelik ve fatura'));
    return h;
  }

  void expectNoPurchase() {
    expect(find.text('Havaleyi bildir'), findsNothing);
    expect(find.text('Havale / EFT ile öde'), findsNothing);
    expect(find.text('ABN-KD-1125'), findsNothing);
    expect(find.text('TR33 0006 1005 1978 6457 8413 26'), findsNothing);
    expect(find.text('Eşleştirme bekliyor'), findsNothing);
    expect(
      find.textContaining(RegExp('havale', caseSensitive: false)),
      findsNothing,
    );
  }

  testWidgets('Personel rolünde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Abonelik ve fatura'), findsNothing);
  });

  testWidgets('Menü satırında havale yazmaz', (tester) async {
    await openTab(
      tester,
      'Menü',
      setup: (api) => api.reply('GET', '/api/v1/manage/me/commission-summary', {
        'code': 'not_found',
      }, status: 404),
    );
    await tester.scrollUntilVisible(
      find.text('Plan ve faturalar'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Plan ve faturalar'), findsOneWidget);
    expect(find.textContaining('havale'), findsNothing);
  });

  testWidgets('deneme şeridi, kartlar, fatura PDF; satın alma yok', (
    tester,
  ) async {
    final h = await open(tester);
    expect(
      find.textContaining('Deneme sürenizin bitmesine 9 gün var.'),
      findsOneWidget,
    );
    expect(find.text('aylık · deneme'), findsOneWidget);
    expect(find.text('1 dahil + 1 ek'), findsOneWidget);
    expect(find.text('OMV-2026-000184'), findsOneWidget);
    expect(find.text('Ödendi'), findsOneWidget);
    await tester.tap(find.byTooltip('OMV-2026-000184 PDF paylaş'));
    await tester.pumpAndSettle();
    expect(h.sharedFiles.single, (
      fileName: 'OMV-2026-000184.pdf',
      mimeType: 'application/pdf',
    ));

    await tester.scrollUntilVisible(
      find.text(panelManaged),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expectPlainText(tester, panelManaged);
    expectNoPurchase();
    expect(h.launcher.opened, isEmpty);
  });

  testWidgets('bekleyen havale bildirimi de gösterilmez', (tester) async {
    await open(tester, pending: true);
    await tester.scrollUntilVisible(
      find.text(panelManaged),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expectNoPurchase();
  });

  group('şerit metninde ödeme çağrısı yok', () {
    SubscriptionDetail detail(Map<String, Object?> patch) =>
        SubscriptionDetail.fromJson({...subscriptionJson(), ...patch});
    const today = '2026-11-25';
    final payCall = RegExp('havale|ödeyin|ödemezseniz', caseSensitive: false);

    test('deneme', () {
      final s = subscriptionStrip(detail({}), today)!;
      expect(s.title, 'Deneme sürenizin bitmesine 9 gün var.');
      expect('${s.title} ${s.body ?? ''}', isNot(contains(payCall)));
    });

    for (final (readOnlyOn, body) in [
      (
        '2026-11-30',
        '5 gün sonra salon salt okunur olur ve online randevu kapanır.',
      ),
      ('2026-11-25', 'Bugün salon salt okunur olur ve online randevu kapanır.'),
      (null, 'Salon yakında salt okunur olur ve online randevu kapanır.'),
    ]) {
      test('ödeme gecikti ($readOnlyOn)', () {
        final s = subscriptionStrip(
          detail({
            'status': 'PastDue',
            'pastDueSince': '2026-11-23',
            'readOnlyOn': readOnlyOn,
          }),
          today,
        )!;
        expect(s.title, 'Abonelik ödemesi alınamadı.');
        expect(s.body, body);
        expect(s.warn, isTrue);
        expect('${s.title} ${s.body}', isNot(contains(payCall)));
      });
    }

    test('salt okunur', () {
      final s = subscriptionStrip(detail({'status': 'ReadOnly'}), today)!;
      expect('${s.title} ${s.body}', isNot(contains(payCall)));
    });
  });
}
