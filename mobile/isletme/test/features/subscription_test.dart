import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;

// Kural: dilim-06 ve dilim-10 Parça 3 (Abonelik, HavaleBildir): yalnız
// subscription.manage (Owner); OMVILA ödeme almaz, abonelik havaleyle;
// tanımsız fiyat "Belirlenmedi" (S-14); faturalar bilgi amaçlı, PDF
// paylaşılır; bildirim purpose = Subscription ve Idempotency-Key ile;
// bekleyen bildirim varsa yeni bildirim butonu yok.
void main() {
  const subPath = '/api/v1/manage/subscription';
  const invoicesPath = '/api/v1/manage/subscription/invoices';
  const noticePath = '/api/v1/manage/subscription/payment-notices';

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
        ..reply('GET', '$invoicesPath/$invoiceId/pdf', '%PDF-1.4')
        ..reply(
          'POST',
          noticePath,
          paymentNoticeJson(purpose: 'Subscription'),
          status: 201,
        ),
    );
    await tap(tester, find.text('Abonelik ve fatura'));
    return h;
  }

  testWidgets('Personel rolünde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Abonelik ve fatura'), findsNothing);
  });

  testWidgets('deneme şeridi, kartlar, fatura PDF, havaleyi bildir', (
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
      find.text('ABN-KD-1125'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('TR33 0006 1005 1978 6457 8413 26'), findsOneWidget);
    expect(find.text('Belirlenmedi'), findsOneWidget);

    await tester.tap(find.text('Havaleyi bildir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bildir'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', noticePath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    expect(post.body! as String, contains('Subscription'));
    expect(h.api.to('GET', subPath), hasLength(2));
  });

  testWidgets('bekleyen bildirim: eşleştirme bekliyor, buton yok', (
    tester,
  ) async {
    await open(tester, pending: true);
    await tester.scrollUntilVisible(
      find.text('Eşleştirme bekliyor'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.textContaining('25 Kasım tarihinde'), findsOneWidget);
    expect(find.text('Havaleyi bildir'), findsNothing);
  });
}
