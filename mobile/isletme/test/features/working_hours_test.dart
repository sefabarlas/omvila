import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (CalismaSaatleri, OzelGunEkle), dilim-02 KK5–6, T-163:
// haftalık saatler If-Match ile tek istekte kaydedilir (kapalı gün listeye
// girmez); hatalı gün kaydı durdurur; gece yarısını aşan aralık "ertesi gün"
// notuyla gösterilir; özel gün kapalı (tek veya çok günlü) ya da özel saat
// olarak eklenir; çok günlü özel gün bütün günleriyle kaldırılır.
void main() {
  const branch = '/api/v1/manage/branches/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01';
  const hoursPath = '$branch/working-hours';
  const overridesPath = '$branch/overrides';

  Future<Harness> open(WidgetTester tester) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', branch, branchJson())
        ..reply('GET', hoursPath, weeklyHoursJson())
        ..reply('GET', overridesPath, overridesJson()),
    );
    await tapCentered(tester, find.text('Çalışma saatleri'));
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
  }

  Future<void> reveal(WidgetTester tester, Finder finder) =>
      tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find.byType(Scrollable).first,
      );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tapCentered(tester, finder);
    await tester.pumpAndSettle();
  }

  Finder daySwitch(String day) => find.descendant(
    of: find.bySemanticsLabel('$day açık'),
    matching: find.byType(Switch),
  );

  testWidgets('dolu: günler, aralıklar, ertesi gün, özel günler', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('Kadıköy · İstanbul (UTC+3)'), findsOneWidget);
    expect(find.text('10:00 – 13:00'), findsOneWidget);
    expect(find.text('14:00 – 20:00'), findsOneWidget);
    expect(find.text('ertesi gün 02:00'), findsOneWidget);
    expect(find.text('Kapalı'), findsNWidgets(2));
    await reveal(tester, find.text('1 Ocak · Yılbaşı'));
    expect(find.text('31 Aralık · Erken kapanış'), findsOneWidget);
    expect(find.text('Özel saat 10:00–16:00 · Tek gün'), findsOneWidget);
    expect(find.text('1 Ocak · Yılbaşı'), findsOneWidget);
    expect(find.text('Kapalı · Tek gün'), findsOneWidget);
    // Özel günler şubenin bugününden itibaren istenir.
    expect(
      h.api.to('GET', overridesPath).single.options.queryParameters['from'],
      '2026-11-25',
    );
  });

  testWidgets('gün aç, aralık ekle; If-Match ile kaydeder', (tester) async {
    final h = await open(tester);
    h.api.reply('PUT', hoursPath, weeklyHoursJson(version: '8'));
    await tap(tester, daySwitch('Pazartesi'));
    // Pazartesi önce açık gün yok: sonraki açık günün (Salı) saatleri gelir.
    expect(find.text('10:00 – 13:00'), findsNWidgets(2));
    h.pickers.times.addAll(['21:00', '23:00']);
    await tap(tester, find.text('Aralık').first);
    expect(h.pickers.timeTitles, ['Pazartesi başlangıç', 'Pazartesi bitiş']);
    await save(tester);
    final request = h.api.to('PUT', hoursPath).single;
    expect(request.header('If-Match'), '7');
    final days = (request.body! as Map<String, Object?>)['days']! as List;
    expect(days.length, 6);
    expect(days.first, {
      'dayOfWeek': 1,
      'intervals': [
        {'start': '10:00', 'end': '13:00'},
        {'start': '14:00', 'end': '20:00'},
        {'start': '21:00', 'end': '23:00'},
      ],
    });
    expect(find.text('Kaydedildi'), findsOneWidget);
  });

  testWidgets('aralığı kaldır ve gün kapat', (tester) async {
    final h = await open(tester);
    h.api.reply('PUT', hoursPath, weeklyHoursJson(version: '8'));
    await tapCentered(tester, find.text('14:00 – 20:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aralığı kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('14:00 – 20:00'), findsNothing);
    await tap(tester, daySwitch('Cumartesi'));
    await save(tester);
    final days =
        (h.api.to('PUT', hoursPath).single.body!
                as Map<String, Object?>)['days']!
            as List;
    expect(days.map((d) => (d as Map)['dayOfWeek']), [2, 3, 4, 5]);
  });

  testWidgets('örtüşen aralık kaydı durdurur', (tester) async {
    final h = await open(tester);
    h.pickers.times.addAll(['12:00', '15:00']);
    await tapCentered(tester, find.text('10:00 – 13:00'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saati değiştir'));
    await tester.pumpAndSettle();
    await save(tester);
    expect(find.text('Aralıklar örtüşmemeli.'), findsOneWidget);
    expect(h.api.to('PUT', hoursPath), isEmpty);
  });

  testWidgets('412: mesaj ve güncel saatler okunur', (tester) async {
    final h = await open(tester);
    h.api.reply('PUT', hoursPath, {'code': 'precondition_failed'}, status: 412);
    await save(tester);
    expect(find.textContaining('başka bir oturumda'), findsOneWidget);
    expect(h.api.to('GET', hoursPath).length, 2);
  });

  testWidgets('özel gün ekle: çok günlü kapalı', (tester) async {
    final h = await open(tester);
    h.api.reply('POST', overridesPath, {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7003',
      'date': '2027-03-30',
      'kind': 'Closure',
      'isClosed': true,
      'note': 'Bayram',
    }, status: 201);
    await reveal(tester, find.text('Özel gün ekle'));
    await tap(tester, find.text('Özel gün ekle'));
    expect(find.text('Özel günü ekle'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Bayram');
    h.pickers.dates.addAll(['2027-03-30', '2027-04-01']);
    await tester.tap(find.bySemanticsLabel('Başlangıç').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Bitiş').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Özel günü ekle'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', overridesPath).single.body, {
      'fromDate': '2027-03-30',
      'toDate': '2027-04-01',
      'kind': 'Closure',
      'isClosed': true,
      'intervals': <Object?>[],
      'note': 'Bayram',
    });
    expect(find.text('Özel gün eklendi'), findsOneWidget);
    expect(h.api.to('GET', overridesPath).length, 2);
  });

  testWidgets('özel gün ekle: özel saat; saat yoksa durur', (tester) async {
    final h = await open(tester);
    h.api.reply('POST', overridesPath, {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7004',
      'date': '2026-11-25',
      'kind': 'ShortDay',
      'isClosed': false,
    }, status: 201);
    await reveal(tester, find.text('Özel gün ekle'));
    await tap(tester, find.text('Özel gün ekle'));
    await tester.tap(find.text('Özel saat'));
    await tester.pumpAndSettle();
    expect(find.text('Bitiş'), findsNothing);
    await tester.tap(find.text('Özel günü ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Başlangıç ve bitiş saatini girin.'), findsOneWidget);
    h.pickers.times.addAll(['10:00', '16:00']);
    await tester.tap(find.bySemanticsLabel('Açılış').last);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Kapanış').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Özel günü ekle'));
    await tester.pumpAndSettle();
    final body =
        h.api.to('POST', overridesPath).single.body! as Map<String, Object?>;
    expect(body['kind'], 'ShortDay');
    expect(body['fromDate'], '2026-11-25');
    expect(body.containsKey('toDate'), isFalse);
    expect(body['intervals'], [
      {'start': '10:00', 'end': '16:00'},
    ]);
  });

  testWidgets('özel günü kaldır', (tester) async {
    final h = await open(tester);
    h.api.reply(
      'DELETE',
      '$overridesPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7002',
      null,
      status: 204,
    );
    await reveal(tester, find.text('1 Ocak · Yılbaşı'));
    await tap(tester, find.byTooltip('1 Ocak özel gününü kaldır'));
    expect(
      h.api.to('DELETE', '$overridesPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f7002'),
      hasLength(1),
    );
    expect(find.text('Özel gün kaldırıldı'), findsOneWidget);
  });
}
