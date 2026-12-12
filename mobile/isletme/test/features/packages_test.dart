import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/package_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 (paketler), dilim-10 (Paketler, PaketlerBos,
// PaketOlustur): package.manage veya package.sell ile Menü satırı;
// oluşturma ve düzenleme yalnız package.manage; içerik 1–10 hizmet, seans
// 1–100; düzenleme If-Match ile; satış primi boşsa null.
void main() {
  const listPath = '/api/v1/manage/packages';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? list,
    Map<String, Object?>? session,
    void Function(FakeApi api)? setup,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) {
        api
          ..reply('GET', '/api/v1/manage/me/commission-summary', {
            'code': 'not_found',
          }, status: 404)
          ..reply('GET', listPath, list ?? packageListJson())
          ..reply('GET', '/api/v1/manage/services', servicesJson())
          ..reply('GET', '/api/v1/manage/service-categories', {
            'items': <Object?>[],
          });
        setup?.call(api);
      },
    );
    await tester.scrollUntilVisible(
      find.text('Paketler'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Paketler'));
    await tester.pumpAndSettle();
    return h;
  }

  test('geçerlilik', () {
    expect(validityLabel(90), '3 ay');
    expect(validityLabel(45), '45 gün');
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Paketler'), findsNothing);
  });

  testWidgets('liste: üst kartlar, tanımlar, satışta rozeti', (tester) async {
    final h = await open(tester);
    expect(
      h.api.to('GET', listPath).single.options.queryParameters['branchId'],
      branchId,
    );
    expect(find.text('3 paket tanımı · Kadıköy'), findsOneWidget);
    expect(find.text('kalan 182 seans'), findsOneWidget);
    expect(find.text('30 gün içinde bitiyor'), findsOneWidget);
    expect(find.text('5 seans · 3 ay · 18 aktif'), findsOneWidget);
    expect(find.text('Satışta'), findsNWidgets(2));
    expect(find.text('Satışta değil'), findsOneWidget);
  });

  testWidgets('boş: Paket oluştur', (tester) async {
    await open(tester, list: packageListJson(items: const []));
    expect(find.text('Henüz paket tanımı yok'), findsOneWidget);
  });
}
