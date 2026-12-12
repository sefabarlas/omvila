import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-08 KK1, KK9 ve dilim-10 Parça 3 (Sadakat, PanelGerekli):
// kural marka geneli, settings.manage; hedef stampTargetMin–Max arasında;
// açıkken hediye hizmet zorunlu; seçili hizmetlerde liste boş olamaz;
// tüm hizmetlerde liste boş gider; ilk kayıtta If-Match W/"0". Webde kalan
// işler (S-31) Menü › Salon paneli alt sayfasında; panel adresi açılır.
void main() {
  const path = '/api/v1/manage/brand/loyalty-program';

  Future<Harness> open(
    WidgetTester tester,
    String row, {
    Map<String, Object?>? program,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', path, program ?? loyaltyProgramJson())
        ..reply('GET', '/api/v1/manage/services', catalogServicesJson())
        ..reply(
          'GET',
          '/api/v1/manage/service-categories',
          categoriesJson(),
        ),
    );
    await tap(tester, find.text(row));
    return h;
  }

  Map<String, Object?> body(Harness h) =>
      h.api.to('PUT', path).single.body! as Map<String, Object?>;

  testWidgets('Personel rolünde satırlar yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Sadakat kartı'), findsNothing);
    expect(find.text('Salon paneli'), findsNothing);
  });

  testWidgets('kayıtlı kural; geçerlilik ve hedef değişir', (tester) async {
    final h = await open(tester, 'Sadakat kartı');
    h.api.reply('PUT', path, loyaltyProgramJson());
    expect(find.text('Fön'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '8');
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('3 randevu sonra Fön hediye'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Kuaför Defne sadakat kartı'), findsOneWidget);
    expect(find.text('5/8'), findsOneWidget);
    await tap(tester, find.text('Hediyenin geçerliliği'));
    await tester.tap(find.text('180 gün'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    final put = h.api.to('PUT', path).single;
    expect(put.header('If-Match'), 'W/"7"');
    expect(body(h), {
      'isEnabled': true,
      'stampTarget': 8,
      'rewardServiceId': fonServiceId,
      'eligibleScope': 'AllServices',
      'eligibleServiceIds': <Object?>[],
      'rewardValidityDays': 180,
    });
    expect(find.text('Değişiklikler kaydedildi'), findsOneWidget);
  });

  testWidgets('ilk kayıt: hediye hizmet ve seçili hizmet zorunlu', (
    tester,
  ) async {
    final h = await open(
      tester,
      'Sadakat kartı',
      program: loyaltyProgramJson(configured: false),
    );
    h.api.reply('PUT', path, loyaltyProgramJson());
    await tester.tap(find.text('Sadakat kartı').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Seçili hizmetler'));
    await tester.enterText(find.byType(TextField), '60');
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    expect(h.api.to('PUT', path), isEmpty);
    expect(
      find.text('Hedef 2 ile 50 randevu arasında olmalı.'),
      findsOneWidget,
    );
    expect(find.text('Hediye hizmeti seçin.'), findsOneWidget);
    expect(find.text('Damga veren en az bir hizmet seçin.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '6');
    await tap(tester, find.text('Hediye hizmet'));
    await tester.tap(find.text('Fön').last);
    await tester.pumpAndSettle();
    await tap(tester, find.text('Saç kesimi'));
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    expect(h.api.to('PUT', path).single.header('If-Match'), 'W/"0"');
    expect(body(h)['eligibleScope'], 'SelectedServices');
    expect(body(h)['eligibleServiceIds'], [kesimServiceId]);
    expect(body(h)['rewardValidityDays'], isNull);
  });

  testWidgets('400: sunucu alan hatası alanın altında', (tester) async {
    final h = await open(tester, 'Sadakat kartı');
    h.api.reply('PUT', path, {
      'code': 'validation_failed',
      'errors': {
        'rewardServiceId': ['inactive'],
      },
    }, status: 400);
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Hediye hizmeti seçin: markanın etkin hizmetlerinden biri olmalı.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Salon paneli: webde kalan işler, adres açılır', (tester) async {
    final h = await open(tester, 'Salon paneli');
    expect(find.text('Salon panelinden yapılır'), findsOneWidget);
    expect(find.text('Müşteri birleştirme'), findsOneWidget);
    expect(find.text('salon.omvila.com.tr'), findsOneWidget);
    await tester.tap(find.text('Paneli aç'));
    await tester.pumpAndSettle();
    expect(h.launcher.opened, [Uri.parse('https://salon.omvila.com.tr')]);
  });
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
