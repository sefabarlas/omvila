import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/owner/data/billing_repository.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;

// Kural: dilim-10 Parça 3 (Kontor, KontorAl, KontorAlHavale, GonderenAdi,
// HavaleBildir), dilim-06: kontör yalnız havaleyle (K1), OMVILA ödeme
// almaz; paket seçilince havale bilgisi gösterilir (kayıt oluşmaz),
// bildirim purpose = Credits ve paketle gider (Idempotency-Key). Tanımsız
// fiyat ve hesap "Belirlenmedi" (S-14). Gönderen adı operatör biçimine
// çevrilir (3–11, büyük Latin harf ve rakam).
void main() {
  const smsPath = '/api/v1/manage/brand/sms';
  const packagesPath = '/api/v1/manage/credit-packages';
  const purchasePath = '/api/v1/manage/credits/purchase';
  const noticePath = '/api/v1/manage/subscription/payment-notices';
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
        ..reply('GET', packagesPath, creditPackagesJson())
        ..reply('POST', purchasePath, creditInstructionsJson())
        ..reply('POST', noticePath, paymentNoticeJson(), status: 201)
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

  testWidgets('bakiye, gönderen adı; kontör al → havale → bildir', (
    tester,
  ) async {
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

    await tester.tap(find.text('Kontör al'));
    await tester.pumpAndSettle();
    expect(find.text('Belirlenmedi'), findsNWidgets(3));
    await tester.tap(find.text('Orta'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Havale bilgisini göster'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', purchasePath).single.body, {
      'creditPackageId': ortaPackageId,
    });
    expect(find.text('5.000 kontör · havale ile'), findsOneWidget);
    expect(find.text('KNT-KD-1125'), findsOneWidget);
    expect(find.text('Belirlenmedi'), findsNWidgets(3));

    await tester.tap(find.text('Havaleyi bildir'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Defne Kaya');
    await tester.tap(find.text('Bildir'));
    await tester.pumpAndSettle();
    final post = h.api.to('POST', noticePath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    final body = post.body! as String;
    expect(body, contains('Credits'));
    expect(body, contains(ortaPackageId));
    expect(body, contains('Defne Kaya'));
    expect(
      find.text('Havale bildirildi. Ekibimiz eşleştirince haber verir.'),
      findsOneWidget,
    );
    // İki alt sayfa da kapandı; kontör ekranı açık.
    expect(find.text('Havale bilgisini göster'), findsNothing);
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
