import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/features/customers/data/rebook_repository.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';

// Kural: dilim-07 ve dilim-10 (MusterilerTekrar, MusterilerTekrarBos):
// "Tekrar zamanı" çipi customer.phone.view ile; satırda son ziyaret,
// olağan aralık, gecikme; "Ara" telefonu açar, "Arandı" işaretler ve liste
// tazelenir. OMVILA mesaj göndermez.
const rebookPath = '/api/v1/manage/customers/rebook-due';

Map<String, Object?> rebookRowJson({
  String id = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c01',
  String name = 'Burcu Aydın',
  int interval = 42,
  int overdue = 42,
}) => {
  'id': id,
  'fullName': name,
  'phone': '+905321234567',
  'visitCount': 7,
  'lastVisitOn': '2026-09-02',
  'usualIntervalDays': interval,
  'overdueDays': overdue,
  'lastServiceNames': ['Dip boya'],
  'lastStaffNames': ['Can Yücel'],
};

Map<String, Object?> rebookJson([List<Map<String, Object?>>? items]) {
  final rows = items ?? [rebookRowJson()];
  return {'items': rows, 'nextCursor': null, 'total': rows.length};
}

void main() {
  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? session,
    Map<String, Object?>? rebook,
  }) async {
    final h = await openTab(
      tester,
      'Müşteriler',
      session: session,
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/customers', customerListJson())
        ..reply('GET', rebookPath, rebook ?? rebookJson())
        ..reply(
          'POST',
          '/api/v1/manage/customers/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c01/rebook-call',
          null,
          status: 204,
        ),
    );
    return h;
  }

  test('etiketler', () {
    expect(usualIntervalLabel(42), '6 haftada bir');
    expect(usualIntervalLabel(10), '10 günde bir');
    expect(overdueLabel(4), '4 gün gecikti');
    expect(overdueLabel(21), '3 hafta gecikti');
  });

  testWidgets('personelde Tekrar zamanı çipi yok', (tester) async {
    await open(tester, session: staffSessionJson);
    expect(find.text('Tekrar zamanı'), findsNothing);
  });

  testWidgets('liste, Ara ve Arandı', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Tekrar zamanı'));
    await tester.pumpAndSettle();
    expect(find.text('Burcu Aydın'), findsOneWidget);
    expect(find.text('2 Eylül · Dip boya · Can'), findsOneWidget);
    expect(find.text('6 haftada bir'), findsOneWidget);
    expect(find.text('6 hafta gecikti'), findsOneWidget);

    await tester.tap(find.text('Ara'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened.single, Uri(scheme: 'tel', path: '+905321234567'));

    h.api.reply('GET', rebookPath, rebookJson(const []));
    await tester.tap(find.text('Arandı'));
    await tester.pumpAndSettle();
    expect(
      h.api
          .to(
            'POST',
            '/api/v1/manage/customers/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5c01/rebook-call',
          )
          .length,
      1,
    );
    expect(find.text('Burcu Aydın arandı olarak işaretlendi.'), findsOneWidget);
    expect(find.text('Aranacak müşteri yok'), findsOneWidget);
  });

  testWidgets('başka çip Tekrar zamanını kapatır', (tester) async {
    await open(tester);
    await tester.tap(find.text('Tekrar zamanı'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Düzenli'));
    await tester.pumpAndSettle();
    expect(find.text('6 hafta gecikti'), findsNothing);
  });
}
