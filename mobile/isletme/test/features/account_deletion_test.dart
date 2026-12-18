import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import 'profile_test.dart' show reveal;
import 'today_screen_test.dart' show tapCentered;

// Kural: R1 (magaza-yayini.md § 8; T-179) — Menü › Hesabı sil. Personel
// (HesapSil → HesapSilKod → HesapSilindi): kod kendi numarasına gider
// (manageRequestAccountDeletionOtp), doğru kodla hesap silinir
// (manageDeleteAccount), jetonlar cihazdan silinir, "Kapat" girişe döner.
// Sahip: IsletmeKapat → kod → manageRequestBrandClosure → IsletmeKapatTalep;
// bekleyen talep varsa doğrudan IsletmeKapatTalep.
void main() {
  const otpPath = '/api/v1/manage/me/account/deletion/otp';
  const deletePath = '/api/v1/manage/me/account/deletion';
  const closurePath = '/api/v1/manage/brand/closure-request';
  const termsPath = '/api/v1/manage/brand/closure-terms';
  const pending = {
    'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4fb101',
    'status': 'Pending',
    'requestedUtc': '2026-11-25T08:20:00Z',
    'notifyEmail': 'info@kuafordefne.com',
    'archiveAfterDays': 30,
  };

  Future<Harness> openDeletion(
    WidgetTester tester, {
    Map<String, Object?>? session,
    void Function(FakeApi api)? setup,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) {
        api
          ..reply(
            'GET',
            '/api/v1/manage/me/commission-summary',
            null,
            status: 404,
          )
          ..reply('POST', otpPath, otpChallengeJson, status: 202);
        setup?.call(api);
      },
    );
    await reveal(tester, 'Hesabı sil');
    await tapCentered(tester, find.text('Hesabı sil'));
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> enterCode(WidgetTester tester, String code) async {
    await tester.enterText(find.byType(TextField).first, code);
    await tester.pumpAndSettle();
  }

  testWidgets('Personel: kodla hesabı siler, oturum cihazdan silinir', (
    tester,
  ) async {
    final h = await openDeletion(
      tester,
      session: staffSessionJson,
      setup: (api) =>
          api.reply('POST', deletePath, {'deletedUtc': '2026-11-25T09:12:00Z'}),
    );
    expect(find.text('Hesabınız silinsin mi?'), findsOneWidget);
    expect(find.text('Giriş hesabınız'), findsOneWidget);
    expect(find.text('Personel kaydı ve geçmiş işler'), findsOneWidget);

    await tester.tap(find.text('Kodla onayla ve sil'));
    await tester.pumpAndSettle();
    expect(find.text('Kodu girin'), findsOneWidget);
    expect(find.textContaining('hesabınız silinir'), findsOneWidget);

    await enterCode(tester, '482193');

    final sent = h.api.to('POST', deletePath).single.body! as Map;
    expect(sent, {'otpId': otpChallengeJson['otpId'], 'code': '482193'});
    expect(find.text('Hesabınız silindi'), findsOneWidget);
    expect(h.store.values['auth.refreshToken'], isNull);
    expect(h.api.to('GET', closurePath), isEmpty);

    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabınız silindi'), findsNothing);
  });

  testWidgets('Personel: hatalı kod hata gösterir, hesap kalır', (
    tester,
  ) async {
    final h = await openDeletion(
      tester,
      session: staffSessionJson,
      setup: (api) =>
          api.reply('POST', deletePath, {'code': 'otp_invalid'}, status: 422),
    );
    await tester.tap(find.text('Kodla onayla ve sil'));
    await tester.pumpAndSettle();
    await enterCode(tester, '000000');

    expect(find.text('Kodu girin'), findsOneWidget);
    expect(h.store.values['auth.refreshToken'], isNotNull);
  });

  testWidgets('Sahip: talep gönderir, IsletmeKapatTalep açılır', (
    tester,
  ) async {
    var requested = false;
    final h = await openDeletion(
      tester,
      setup: (api) => api
        ..on(
          'GET',
          closurePath,
          (_) => requested
              ? const FakeResponse(200, pending)
              : const FakeResponse(404, {'code': 'not_found'}),
        )
        ..on('POST', closurePath, (_) {
          requested = true;
          return const FakeResponse(201, pending);
        })
        ..reply('GET', termsPath, {'archiveAfterDays': 45}),
    );
    expect(find.text('İşletmeyi kapatma talebi'), findsOneWidget);
    // Süre ayardan (CancelledArchiveDays), kodda sabit yok.
    expect(find.text('Veriler 45 gün salt okunur kalır'), findsOneWidget);
    expect(
      find.text('Talep sonuçlanana kadar işletmeniz açık kalır.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Kodla onayla ve talep gönder'));
    await tester.pumpAndSettle();
    expect(find.text('Talebi gönder'), findsOneWidget);
    await enterCode(tester, '482193');

    expect(h.api.to('POST', closurePath), hasLength(1));
    expect(h.api.to('POST', deletePath), isEmpty);
    expect(find.text('Kapatma talebiniz alındı'), findsOneWidget);
    expect(find.text('İnceleniyor'), findsOneWidget);
    expect(find.text('info@kuafordefne.com'), findsOneWidget);
    expect(find.text('25 Kasım 2026, 11:20'), findsOneWidget);
    expect(h.store.values['auth.refreshToken'], isNotNull);
  });

  testWidgets('Sahip: süre okunamazsa süreyi yazmayan cümle', (tester) async {
    await openDeletion(
      tester,
      setup: (api) => api
        ..reply('GET', closurePath, {'code': 'not_found'}, status: 404)
        ..reply('GET', termsPath, {'code': 'internal'}, status: 500),
    );
    expect(find.text('İşletmeyi kapatma talebi'), findsOneWidget);
    expect(find.text('Veriler bir süre salt okunur kalır'), findsOneWidget);
    expect(find.textContaining('gün salt okunur'), findsNothing);
    expect(find.text('Kodla onayla ve talep gönder'), findsOneWidget);
  });

  testWidgets('Sahip: bekleyen talep varken doğrudan talep ekranı', (
    tester,
  ) async {
    await openDeletion(
      tester,
      setup: (api) => api.reply('GET', closurePath, pending),
    );
    expect(find.text('Kapatma talebiniz alındı'), findsOneWidget);
    expect(find.text('Kodla onayla ve talep gönder'), findsNothing);

    await tester.tap(find.text('Menüye dön'));
    await tester.pumpAndSettle();
    expect(find.text('Hesabı sil'), findsWidgets);
  });
}
