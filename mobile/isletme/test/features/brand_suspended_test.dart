import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: dilim-13 "Hesabınız askıda" (HesapAskida, HesapAskidaPersonel), KK3
// (sahip dışa aktarır ve kapatma talebi gönderir, personel dışa aktaramaz),
// KK11 (yeniden açılınca yeni giriş istenmez).
void main() {
  const note =
      'Kaporası alınan randevuların verilmediğine dair şikâyetler '
      'aldık.';
  const exportPath = '/api/v1/manage/brand/data-exports';
  final ownerSuspended = {
    ...ownerSessionJson,
    'suspension': {
      'suspendedUtc': '2026-11-20T11:10:00Z',
      'messageToBrand': note,
    },
  };
  final staffSuspended = {
    ...staffSessionJson,
    'suspension': {'suspendedUtc': '2026-11-20T11:10:00Z'},
  };

  Future<Harness> open(
    WidgetTester tester,
    Map<String, Object?> session,
  ) async {
    final h = Harness()..signIn(session: session);
    h.api.reply('GET', '/api/v1/manage/today', todayJson());
    await h.pumpApp(tester);
    return h;
  }

  testWidgets('Sahip: not ve tarih; OMVILA’ya yazar, dışa aktarır', (
    tester,
  ) async {
    final h = await open(tester, ownerSuspended);
    expect(find.text('Hesabınız askıda'), findsOneWidget);
    expect(find.text(note), findsOneWidget);
    expect(find.textContaining('20 Kasım 2026’dan beri'), findsOneWidget);
    expect(find.bySemanticsLabel('Menü'), findsNothing);

    await tester.tap(find.text('OMVILA’ya yaz'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened, [Uri.parse('mailto:info@omvila.com.tr')]);

    h.api.reply('POST', exportPath, {
      'exportId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fd001',
      'status': 'Queued',
      'requestedUtc': '2026-11-25T09:10:00Z',
      'emailMasked': 'de***@ornek.com',
    }, status: 202);
    await tester.tap(find.text('Verileri dışa aktar'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'defne@');
    await tester.tap(find.text('Dışa aktarma iste'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Geçerli bir e-posta'), findsOneWidget);
    expect(h.api.to('POST', exportPath), isEmpty);

    await tester.enterText(find.byType(TextField), 'defne@ornek.com');
    await tester.tap(find.text('Dışa aktarma iste'));
    await tester.pumpAndSettle();
    expect(find.text('Dışa aktarma isteğiniz alındı'), findsOneWidget);
    expect(h.api.to('POST', exportPath), hasLength(1));
  });

  testWidgets('Personel: not, tarih ve dışa aktarma yok; Yeniden dene', (
    tester,
  ) async {
    final h = await open(tester, staffSuspended);
    expect(find.text('İşletme hesabı askıda'), findsOneWidget);
    expect(find.textContaining('işletme sahibine danışın'), findsOneWidget);
    expect(find.text('OMVILA’nın notu'), findsNothing);
    expect(find.textContaining('2026'), findsNothing);
    expect(find.text('Verileri dışa aktar'), findsNothing);

    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.text('İşletme hesabı askıda'), findsOneWidget);

    h.api.reply('GET', '/api/v1/manage/session', staffSessionJson);
    await tester.tap(find.text('Yeniden dene'));
    await tester.pumpAndSettle();
    expect(find.text('İşletme hesabı askıda'), findsNothing);
    expect(find.bySemanticsLabel('Menü'), findsOneWidget);
  });

  testWidgets('Uygulama açıkken askıya alınır, öne gelince yeniden açılır', (
    tester,
  ) async {
    final h = await open(tester, ownerSessionJson);
    expect(find.bySemanticsLabel('Menü'), findsOneWidget);

    h.api
      ..reply('GET', '/api/v1/manage/session', ownerSuspended)
      ..reply('GET', '/api/v1/manage/customers', {
        'code': 'brand_suspended',
        'status': 403,
      }, status: 403);
    await tester.tap(find.bySemanticsLabel('Müşteriler'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabınız askıda'), findsOneWidget);

    h.api.reply('GET', '/api/v1/manage/session', ownerSessionJson);
    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Hesabınız askıda'), findsNothing);
    expect(find.bySemanticsLabel('Menü'), findsOneWidget);
  });

  testWidgets('Hesabı sil: sahipte kapatma talebi açılır; oturum kapanır', (
    tester,
  ) async {
    final h = await open(tester, ownerSuspended);
    h.api
      ..reply('GET', '/api/v1/manage/brand/closure-request', {
        'code': 'not_found',
      }, status: 404)
      ..reply('GET', '/api/v1/manage/brand/closure-terms', {
        'archiveAfterDays': 30,
      })
      ..reply('POST', '/api/v1/manage/auth/logout', null, status: 204);
    await tester.tap(find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    expect(find.text('İşletmeyi kapatma talebi'), findsOneWidget);

    await tester.tap(find.byTooltip('Geri'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Oturumu kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabınız askıda'), findsNothing);
    expect(h.store.values['auth.refreshToken'], isNull);
  });
}
