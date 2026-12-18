import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/profile/data/profile_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 KK10, K2, mobile/isletme/AGENTS.md — Profil: yalnız kendi
// primi (manageGetMyCommissionSummary), ay adı yanıttan ("KASIM PRİMİM"),
// personel kaydı yoksa 404 → prim bölümü gizli, commission.view yoksa hiç
// istenmez; "Çıkış yap". BildirimAyar: anahtar değişince bütün tercihler
// If-Match ile kaydedilir; 412'de güncel tercihler okunur; sessiz saat
// aralığı salt okunur; kapatılamaz olaylar yalnız sahip/yöneticiye yazılır.
// Ayarlar: ayarlar ikonu açar; Tema Açık / Koyu / Sistem, kayıt yoksa Sistem,
// seçim anında uygulanır ve yalnız cihazda saklanır.
/// Menü uzun: satırı görünür kılar (ListView tembel kurar).
Future<void> reveal(WidgetTester tester, String text) =>
    tester.scrollUntilVisible(
      find.text(text),
      200,
      scrollable: find.byType(Scrollable).first,
    );

void main() {
  const commissionPath = '/api/v1/manage/me/commission-summary';
  const prefsPath = '/api/v1/manage/me/notification-preferences';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? session,
    FutureOr<FakeResponse> Function()? commission,
    bool settle = true,
  }) => openTab(
    tester,
    'Menü',
    session: session,
    settle: settle,
    setup: (api) => api
      ..on(
        'GET',
        commissionPath,
        (_) => commission == null
            ? FakeResponse(200, commissionJson())
            : commission(),
      )
      ..reply('GET', prefsPath, preferencesJson())
      ..reply('POST', '/api/v1/manage/auth/logout', null, status: 204),
  );

  Future<void> openCommission(WidgetTester tester) async {
    await tester.tap(find.text('KASIM PRİMİM'));
    await tester.pumpAndSettle();
  }

  testWidgets('Menü: başlık, prim kutuları, Kurulum ve Hesap', (tester) async {
    await open(tester);
    expect(find.text('Menü'), findsWidgets);
    expect(find.text('Defne Kaya'), findsOneWidget);
    expect(find.text('Kuaför Defne · İşletme sahibi'), findsOneWidget);
    expect(find.text('KASIM PRİMİM'), findsOneWidget);
    expect(find.text(formatMoney(684000)), findsOneWidget);
    expect(find.text('1–25 Kasım'), findsOneWidget);
    expect(find.text('RANDEVU'), findsOneWidget);
    expect(find.text('94'), findsOneWidget);
    expect(find.text('puan 4,9 · gelmedi %4'), findsOneWidget);
    for (final row in ['İşletme bilgileri', 'Bildirim ayarları', 'Ayarlar']) {
      await reveal(tester, row);
      expect(find.text(row), findsOneWidget);
    }
  });

  testWidgets('Primim hata: mesaj ve Tekrar dene', (tester) async {
    var fail = false;
    await open(
      tester,
      commission: () => fail
          ? const FakeResponse(500, {'code': 'try_again'})
          : FakeResponse(200, commissionJson()),
    );
    fail = true;
    await openCommission(tester);
    ProviderScope.containerOf(tester.element(find.text('Primim')))
        .invalidate(myCommissionProvider);
    await tester.pumpAndSettle();
    expect(find.text('Primim yüklenemedi'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Hizmet geliri ${formatMoney(2850000)}'), findsOneWidget);
  });

  testWidgets('Primim dolu: sayaçlar, hafta, son primler', (tester) async {
    await open(tester);
    await openCommission(tester);
    expect(find.text('KASIM PRİMİM'), findsOneWidget);
    expect(find.text('1–25 Kasım'), findsOneWidget);
    expect(find.text(formatMoney(684000)), findsOneWidget);
    expect(find.text('Hizmet geliri ${formatMoney(2850000)}'), findsOneWidget);
    expect(find.text('94'), findsOneWidget);
    expect(find.text('4,9'), findsOneWidget);
    expect(find.text('%4'), findsOneWidget);
    expect(find.text('Çar en yoğun'), findsOneWidget);
    // "Bu hafta" Pazartesi–Pazar sabit yedi sütun; gelecek günler boş.
    for (final day in ['Pzt', 'Sal', 'Per', 'Cum', 'Cmt', 'Paz']) {
      expect(find.text(day), findsOneWidget);
    }
    expect(find.bySemanticsLabel(RegExp('^Pazar ')), findsNothing);
    expect(find.text('Ayşe Yılmaz'), findsOneWidget);
    expect(find.text('Bugün 09:30 · Saç kesimi'), findsOneWidget);
    expect(find.text('+${formatMoney(9000)}'), findsOneWidget);
    expect(find.text('Dün 17:00 · Keratin'), findsOneWidget);
    expect(find.text('Derya Şahin'), findsNothing);
    await tapCentered(tester, find.text('Tümü'));
    await tester.pumpAndSettle();
    expect(find.text('Derya Şahin'), findsOneWidget);
    expect(
      find.textContaining('Selin Öztürk randevusu bitince eklenecek.'),
      findsOneWidget,
    );
  });

  testWidgets('prim yüklenemezse kutular gizli, menü çalışır', (tester) async {
    await open(
      tester,
      commission: () => const FakeResponse(500, {'code': 'try_again'}),
    );
    expect(find.text('KASIM PRİMİM'), findsNothing);
    expect(find.text('İşletme bilgileri'), findsOneWidget);
  });

  testWidgets('personel kaydı yoksa (404) prim bölümü gizli', (tester) async {
    await open(
      tester,
      commission: () => const FakeResponse(404, {'code': 'not_found'}),
    );
    expect(find.text('KASIM PRİMİM'), findsNothing);
    expect(find.text('Primim yüklenemedi'), findsNothing);
    await reveal(tester, 'Çıkış yap');
    expect(find.text('Çıkış yap'), findsOneWidget);
  });

  testWidgets('commission.view yoksa prim istenmez', (tester) async {
    final h = await open(
      tester,
      session: {
        ...ownerSessionJson,
        'permissions': [
          for (final p in ownerSessionJson['permissions']! as List<String>)
            if (p != 'commission.view') p,
        ],
      },
    );
    expect(h.api.to('GET', commissionPath), isEmpty);
    await reveal(tester, 'Çıkış yap');
    expect(find.text('Çıkış yap'), findsOneWidget);
  });

  testWidgets('personel: yalnız kendi primi, rol adı', (tester) async {
    final h = await open(tester, session: staffSessionJson);
    expect(find.text('Kuaför Defne · Personel'), findsOneWidget);
    expect(find.text('KASIM PRİMİM'), findsOneWidget);
    // Personel: Kurulum ve Hesap yok; yalnız bildirim ayarları ve tema.
    expect(find.text('Kurulum'), findsNothing);
    expect(find.text('Hesap'), findsNothing);
    expect(find.text('İşletme bilgileri'), findsNothing);
    expect(find.text('Bildirim ayarları'), findsOneWidget);
    expect(find.text('Tema'), findsOneWidget);
    final request = h.api.to('GET', commissionPath).single;
    // Kendi özeti: kimlik veya personel parametresi gönderilmez.
    expect(request.options.queryParameters, isEmpty);
  });

  testWidgets('Çıkış yap: girişe döner, push jetonu cihazda silinir', (
    tester,
  ) async {
    final h = await open(tester);
    await tester.scrollUntilVisible(
      find.text('Çıkış yap'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Çıkış yap'));
    await tester.pumpAndSettle();
    expect(find.text('Kod gönder'), findsOneWidget);
    expect(h.push.deletedTokens, 1);
  });

  group('Ayarlar', () {
    ThemeMode themeMode(WidgetTester tester) =>
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode!;

    testWidgets('kayıt yoksa Sistem; Koyu seçilince uygulanır ve saklanır', (
      tester,
    ) async {
      final h = await open(tester);
      expect(themeMode(tester), ThemeMode.system);
      await reveal(tester, 'Ayarlar');
      await tapCentered(tester, find.text('Ayarlar'));
      await tester.pumpAndSettle();
      expect(find.text('Bildirim ayarları'), findsOneWidget);
      expect(find.text(OmvilaTemaTercihi.aciklama), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Sistem')),
        isSemantics(isSelected: true, isButton: true),
      );
      await tester.tap(find.text('Koyu'));
      await tester.pumpAndSettle();
      expect(themeMode(tester), ThemeMode.dark);
      expect(h.store.values['tema'], 'koyu');
      expect(
        Theme.of(tester.element(find.text('Ayarlar').first)).brightness,
        Brightness.dark,
      );
    });

    // R4 (magaza-yayini.md § 8, Apple 5.1.1(i)): Yasal › Aydınlatma metni
    // PRIVACY_NOTICE_URL adresini dış tarayıcıda açar; adres yoksa satır
    // ve bölüm gizlenir (müşteri uygulamasıyla aynı boş değer davranışı).
    Future<Harness> openSettings(WidgetTester tester, Uri? privacyUrl) async {
      final h = Harness()
        ..signIn()
        ..privacyNoticeUrl = privacyUrl;
      h.api.reply('GET', '/api/v1/manage/today', todayJson());
      await h.pumpApp(tester);
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Menü(,|$)')));
      await tester.pumpAndSettle();
      await reveal(tester, 'Ayarlar');
      await tapCentered(tester, find.text('Ayarlar'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('Aydınlatma metni dış tarayıcıda açılır', (tester) async {
      final url = Uri.parse('https://omvila.com.tr/yasal/kvkk/');
      final h = await openSettings(tester, url);
      await reveal(tester, 'Aydınlatma metni');
      expect(find.text('Yasal'), findsOneWidget);
      expect(find.text('Kişisel verilerin nasıl işlendiği'), findsOneWidget);
      await tapCentered(tester, find.text('Aydınlatma metni'));
      await tester.pumpAndSettle();
      expect(h.launcher.opened, [url]);
    });

    testWidgets('adres yoksa Aydınlatma metni gizlenir', (tester) async {
      await openSettings(tester, null);
      expect(find.text(OmvilaTemaTercihi.aciklama), findsOneWidget);
      expect(find.text('Yasal'), findsNothing);
      expect(find.text('Aydınlatma metni'), findsNothing);
    });

    testWidgets('kayıtlı tercihle açılır', (tester) async {
      final h = Harness()..signIn();
      h.store.values['tema'] = 'acik';
      h.api.reply('GET', '/api/v1/manage/today', todayJson());
      await h.pumpApp(tester);
      expect(themeMode(tester), ThemeMode.light);
    });
  });

  group('Bildirim ayarları', () {
    Future<Harness> openSettings(
      WidgetTester tester, {
      Map<String, Object?>? session,
      FutureOr<FakeResponse> Function()? prefs,
    }) async {
      final h = await open(tester, session: session);
      if (prefs != null) {
        h.api.on('GET', prefsPath, (_) => prefs());
      }

      await reveal(tester, 'Ayarlar');

      await tester.scrollUntilVisible(
        find.text('Ayarlar'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tapCentered(tester, find.text('Ayarlar'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bildirim ayarları'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('dolu: anahtarlar, saatler, kapatılamaz olaylar', (
      tester,
    ) async {
      await openSettings(tester);
      expect(
        find.text(
          'Yalnızca sizin telefonunuza gelenler. Müşteri mesajları işletme '
          'ayarlarındadır.',
        ),
        findsOneWidget,
      );
      expect(find.byType(Switch), findsNWidgets(7));
      // BildirimAyar: kapalı anahtarda da büyük başparmak (tasarımdaki
      // iOS benzeri anahtar; Material 3'ün küçük kapalı başparmağı yok).
      for (final tile in tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      )) {
        expect(tile.thumbIcon?.resolve({}), isNotNull);
      }
      expect(find.text('Her akşam 20:00'), findsOneWidget);
      expect(find.text('22:00–08:00 arası bildirim gelmez'), findsOneWidget);
      expect(find.textContaining('kapatılamaz'), findsOneWidget);
    });

    testWidgets('anahtar: hepsini If-Match ile kaydeder', (tester) async {
      final h = await openSettings(tester);
      h.api.reply('PUT', prefsPath, {
        ...preferencesJson(version: 'W/"413"'),
        'customerCheckedIn': true,
      });
      await tester.tap(find.text('Müşteri geldi'));
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', prefsPath).single;
      expect(put.header('If-Match'), 'W/"412"');
      final body = put.body! as Map<String, Object?>;
      expect(body['customerCheckedIn'], true);
      expect(body['newOnlineAppointment'], true);
      expect(body['dailySummary'], false);
    });

    testWidgets('412: güncel tercihler yeniden okunur', (tester) async {
      final h = await openSettings(tester);
      h.api.reply('PUT', prefsPath, {
        'code': 'precondition_failed',
      }, status: 412);
      final before = h.api.to('GET', prefsPath).length;
      await tester.tap(find.text('Yeni değerlendirme'));
      await tester.pumpAndSettle();
      expect(find.text(errorMessage('precondition_failed')), findsOneWidget);
      expect(h.api.to('GET', prefsPath).length, before + 1);
    });

    testWidgets('hata ve Tekrar dene', (tester) async {
      var fail = true;
      await openSettings(
        tester,
        prefs: () => fail
            ? const FakeResponse(500, {'code': 'try_again'})
            : FakeResponse(200, preferencesJson()),
      );
      expect(find.text('Bildirim ayarları yüklenemedi'), findsOneWidget);
      fail = false;
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.byType(Switch), findsNWidgets(7));
      // BildirimAyar: kapalı anahtarda da büyük başparmak (tasarımdaki
      // iOS benzeri anahtar; Material 3'ün küçük kapalı başparmağı yok).
      for (final tile in tester.widgetList<SwitchListTile>(
        find.byType(SwitchListTile),
      )) {
        expect(tile.thumbIcon?.resolve({}), isNotNull);
      }
    });

    testWidgets('personel: kapatılamaz olay notu yok', (tester) async {
      await openSettings(tester, session: staffSessionJson);
      expect(find.textContaining('kapatılamaz'), findsNothing);
    });
  });
}
