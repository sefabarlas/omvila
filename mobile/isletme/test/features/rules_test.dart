import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/presentation/deposit_account_screen.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (RandevuKurallari, KaporaIban), sureler-ve-ayarlar.md,
// roller-yetkiler.md: Randevu kuralları settings.manage, Kapora ve IBAN
// settings.payment ile; ekranda olmayan ayarlar mevcut değeriyle geri
// gider (salt okunur depositAvailable gitmez); kayıtlı IBAN maskeli
// durursa gönderilmez; ilk kayıtta IBAN zorunlu ve If-Match W/"0"; IBAN
// TR biçimi ve mod-97 ile denetlenir. OMVILA ödeme almaz.
void main() {
  const settingsPath = '/api/v1/manage/brand/settings';
  const accountPath = '/api/v1/manage/brand/bank-account';

  Future<Harness> open(
    WidgetTester tester,
    String row, {
    Map<String, Object?>? account,
    Map<String, Object?>? session,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', settingsPath, brandSettingsJson())
        ..reply('GET', accountPath, account ?? bankAccountJson()),
    );
    await tester.scrollUntilVisible(
      find.text(row),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text(row));
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, finder);
    await tester.pumpAndSettle();
  }

  Map<String, Object?> putBody(Harness h, String path) =>
      h.api.to('PUT', path).single.body! as Map<String, Object?>;

  testWidgets('Personel rolünde Menü’de satırlar yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Randevu kuralları'), findsNothing);
    expect(find.text('Kapora ve IBAN'), findsNothing);
  });

  group('Randevu kuralları', () {
    testWidgets('değerler; onay kapalıyken yanıt süresi gizli', (tester) async {
      await open(tester, 'Randevu kuralları');
      expect(find.text('Bütün şubeler için ortak.'), findsOneWidget);
      expect(find.text('1 saat'), findsOneWidget);
      expect(find.text('2 saat önce'), findsNWidgets(2));
      expect(find.text('15 dakika'), findsOneWidget);
      await tester.tap(find.text('Randevular onayımla kesinleşsin'));
      await tester.pumpAndSettle();
      expect(find.text('Yanıt süresi'), findsNothing);
      await tester.tap(find.text('Müşteri personel seçebilsin'));
      await tester.pumpAndSettle();
      expect(find.text('"Fark etmez" seçeneği'), findsNothing);
    });

    testWidgets('seçimle kaydeder; diğer alanlar mevcut değeriyle', (
      tester,
    ) async {
      final h = await open(tester, 'Randevu kuralları');
      h.api.reply('PUT', settingsPath, brandSettingsJson());
      await tap(tester, find.text('Ücretsiz iptal'));
      await tester.tap(find.text('24 saat önce'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Yanıt süresi'));
      await tester.tap(find.text('2 saat'));
      await tester.pumpAndSettle();
      await tap(tester, find.text('Telefonu personelden gizle'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', settingsPath).single;
      expect(put.header('If-Match'), 'v1');
      final body = putBody(h, settingsPath);
      expect(body['cancellationCutoffHours'], 24);
      expect(body['approvalTimeoutMinutes'], 120);
      expect(body['maskCustomerPhoneFromStaff'], isFalse);
      expect(body['rescheduleCutoffHours'], 2);
      expect(body['maxAdvanceDays'], 60);
      expect(body['reminderOffsetsMinutes'], [1440, 120]);
      expect(body['depositPolicy'], 'RiskyCustomersOnly');
      expect(body.containsKey('depositAvailable'), isFalse);
      expect(find.text('Kaydedildi'), findsOneWidget);
    });

    testWidgets('412: güncel kayıt yeniden okunur', (tester) async {
      final h = await open(tester, 'Randevu kuralları');
      h.api.reply('PUT', settingsPath, {
        'code': 'precondition_failed',
      }, status: 412);
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('Kayıt başka bir oturumda değişti. Tekrar deneyin.'),
        findsOneWidget,
      );
      expect(h.api.to('GET', settingsPath), hasLength(2));
    });
  });

  group('Kapora ve IBAN', () {
    testWidgets('kayıtlı IBAN maskeli; değişmezse gönderilmez; kurallar', (
      tester,
    ) async {
      final h = await open(tester, 'Kapora ve IBAN');
      h.api
        ..reply('PUT', accountPath, bankAccountJson())
        ..reply('PUT', settingsPath, brandSettingsJson());
      expect(find.text('TR29 •••• 6789 01'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('OMV-7K2X'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('TR29 … 6789 01'), findsOneWidget);
      expect(find.text('Riskli müşteride'), findsOneWidget);
      expect(find.text('2 kez'), findsOneWidget);
      await tester.enterText(find.byType(TextField).at(3), 'ab');
      await tester.pump();
      expect(find.text('AB-7K2X'), findsOneWidget);
      expect(find.text('AB-7K2X gibi'), findsOneWidget);
      await tap(tester, find.text('Kapora istenecek durumlar'));
      await tester.tap(find.text('Her zaman'));
      await tester.pumpAndSettle();
      expect(find.text('Riskli müşteri'), findsNothing);
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      final account = h.api.to('PUT', accountPath).single;
      expect(account.header('If-Match'), 'W/"5521"');
      expect(putBody(h, accountPath), {
        'accountHolderName': 'Defne Kaya',
        'bankName': 'Ziraat Bankası',
        'transferCodePrefix': 'AB',
        'transferWindowMinutes': 120,
      });
      expect(putBody(h, settingsPath)['depositPolicy'], 'Always');
      expect(find.text('Kapora hesabı kaydedildi'), findsOneWidget);
    });

    testWidgets('ilk kayıt: IBAN zorunlu, denetim, W/"0"', (tester) async {
      final h = await open(
        tester,
        'Kapora ve IBAN',
        account: bankAccountJson(configured: false),
      );
      h.api.reply('PUT', accountPath, bankAccountJson());
      final fields = find.byType(TextField);
      await tester.enterText(fields.at(0), 'Defne Kaya');
      await tester.enterText(fields.at(1), 'Ziraat Bankası');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('IBAN girin: TR ile başlayan 26 karakter.'),
        findsOneWidget,
      );
      await tester.enterText(fields.at(2), 'TR12 0006 4000 0011 2345 6789 01');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('IBAN’ı kontrol edin: TR ile başlayan 26 karakter olmalı.'),
        findsOneWidget,
      );
      expect(h.api.to('PUT', accountPath), isEmpty);
      await tester.enterText(fields.at(2), 'tr29 0006 4000 0011 2345 6789 01');
      await tester.pump();
      await tester.scrollUntilVisible(
        find.text('TR29 … 6789 01'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tap(tester, find.text('2 saat'));
      await tester.tap(find.text('4 saat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(h.api.to('PUT', accountPath).single.header('If-Match'), 'W/"0"');
      final body = putBody(h, accountPath);
      expect(body['iban'], 'TR290006400000112345678901');
      expect(body['transferWindowMinutes'], 240);
      expect(h.api.to('PUT', settingsPath), isEmpty);
    });

    testWidgets(
      'yapıştırılan IBAN temizlenir; maskeli değer dokununca boşalır',
      (tester) async {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async => switch (call.method) {
            // Banka uygulamasından kopyalanmış gibi: önek, bölünmez boşluk,
            // görünmez yön işareti.
            'Clipboard.getData' => {
              'text': 'IBAN: TR29\u00a00006 4000 0011 2345 6789 01\u200e',
            },
            'Clipboard.hasStrings' => {'value': true},
            _ => null,
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        final h = await open(tester, 'Kapora ve IBAN');
        h.api.reply('PUT', accountPath, bankAccountJson());
        final field = find.byType(TextField).at(2);
        TextEditingController controller() =>
            tester.widget<TextField>(field).controller!;

        await tester.tap(field);
        await tester.pumpAndSettle();
        expect(controller().text, isEmpty);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        expect(controller().text, 'TR29 •••• 6789 01');

        await tester.tap(field);
        await tester.pumpAndSettle();
        final editable = find.descendant(
          of: field,
          matching: find.byType(EditableText),
        );
        await tester
            .state<EditableTextState>(editable)
            .pasteText(SelectionChangedCause.toolbar);
        await tester.pumpAndSettle();
        expect(controller().text, 'TR29 0006 4000 0011 2345 6789 01');

        await tester.tap(find.text('Kaydet'));
        await tester.pumpAndSettle();
        expect(putBody(h, accountPath)['iban'], 'TR290006400000112345678901');
      },
    );

    test('IBAN biçimleyici: gruplar, imleç, boşluğu silme', () {
      final f = IbanInputFormatter();
      TextEditingValue edit(String old, int oldAt, String text, int at) =>
          f.formatEditUpdate(
            TextEditingValue(
              text: old,
              selection: TextSelection.collapsed(offset: oldAt),
            ),
            TextEditingValue(
              text: text,
              selection: TextSelection.collapsed(offset: at),
            ),
          );

      final typed = edit('TR29', 4, 'TR290', 5);
      expect(typed.text, 'TR29 0');
      expect(typed.selection.baseOffset, 6);
      final lower = edit('', 0, 'tr29 0006 4000 0011 2345 6789 01 99', 35);
      expect(lower.text, 'TR29 0006 4000 0011 2345 6789 01');
      // "TR29 |0006": boşluğu silen geri tuşu önceki rakamı siler.
      final back = edit('TR29 0006', 5, 'TR290006', 4);
      expect(back.text, 'TR20 006');
      expect(back.selection.baseOffset, 3);
      // Ortadaki ekleme imleci yerinde tutar.
      final mid = edit('TR29 0006', 2, 'TR129 0006', 3);
      expect(mid.text, 'TR12 9000 6');
      expect(mid.selection.baseOffset, 3);
    });

    testWidgets('sunucu IBAN hatası alanın altında', (tester) async {
      final h = await open(tester, 'Kapora ve IBAN');
      h.api.reply('PUT', accountPath, {
        'code': 'validation_failed',
        'errors': {
          'iban': ['invalid_format'],
        },
      }, status: 400);
      await tester.enterText(
        find.byType(TextField).at(2),
        'TR29 0006 4000 0011 2345 6789 01',
      );
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('IBAN’ı kontrol edin: TR ile başlayan 26 karakter olmalı.'),
        findsOneWidget,
      );
    });
  });
}
