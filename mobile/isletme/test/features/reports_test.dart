import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;

// Kural: dilim-06 KK6 ve dilim-10 Parça 3 (Raporlar, RaporlarBos): yalnız
// report.view; Gün / Hafta / Ay şubenin yerel takviminde bugünde biter;
// prim tablosu commission.view ile; boş hâlde kartlar "—" ve açıklama.
void main() {
  const overviewPath = '/api/v1/manage/reports/overview';
  const commissionsPath = '/api/v1/manage/reports/commissions';

  Future<Harness> open(WidgetTester tester, {bool empty = false}) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', overviewPath, reportOverviewJson(empty: empty))
        ..reply('GET', commissionsPath, commissionReportJson()),
    );
    await tap(tester, find.text('Raporlar ve prim'));
    return h;
  }

  testWidgets('Personel rolünde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Raporlar ve prim'), findsNothing);
  });

  testWidgets('hafta: kartlar, kapalı gün, prim; Ay aralığı değiştirir', (
    tester,
  ) async {
    final h = await open(tester);
    final query = h.api.to('GET', overviewPath).single.options.queryParameters;
    expect(query['from'], '2026-11-23');
    expect(query['to'], '2026-11-25');
    expect(find.text('Kadıköy · 23–25 Kasım'), findsOneWidget);
    expect(find.text('61.200 ₺'), findsOneWidget);
    expect(find.text('118 randevu · +%9'), findsOneWidget);
    expect(find.text('%4 · 2.150 ₺ kayıp'), findsOneWidget);
    expect(find.text('%46'), findsOneWidget);
    expect(find.text('Pzt kapalı'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('9.341 ₺'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('38 randevu · 24.300 ₺ · %24'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Ay'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Ay'));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', overviewPath).last.options.queryParameters['from'],
      '2026-11-01',
    );
  });

  testWidgets('boş: kartlar "—", açıklama', (tester) async {
    await open(tester, empty: true);
    expect(find.text('Rapor için henüz veri yok'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(4));
  });
}
