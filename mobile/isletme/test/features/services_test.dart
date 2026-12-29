import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (Hizmetler, HizmetlerBos, HizmetSablon, KategoriEkle),
// dilim-01 KK8, S-24: liste ilk şubenin fiyatlarıyla (branchId); boşsa
// işletme türünün hazır listesi önerilir; hazır listede yalnız seçili ve
// fiyatı girilen hizmetler gider (fiyatı boş olan eklenmez), istek
// Idempotency-Key taşır; kategori adı tekilse 409. Menü › Hizmetler yalnız
// service.manage ile.
void main() {
  const servicesPath = '/api/v1/manage/services';
  const categoriesPath = '/api/v1/manage/service-categories';
  const templatesPath =
      '/api/v1/manage/industries/hair_salon/service-templates';
  const fromTemplatesPath = '/api/v1/manage/services/from-templates';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? services,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', servicesPath, services ?? catalogServicesJson())
        ..reply('GET', categoriesPath, categoriesJson())
        ..reply('GET', '/api/v1/manage/brand', brandJson())
        ..reply('GET', templatesPath, templatesJson()),
    );
    await tester.scrollUntilVisible(
      find.text('Hizmetler'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Hizmetler'));
    await tester.pumpAndSettle();
    return h;
  }

  Finder price(String name) => find.descendant(
    of: find.ancestor(of: find.text(name), matching: find.byType(Row)).first,
    matching: find.byType(TextField),
  );

  testWidgets('dolu: şube fiyatları, satır ayrıntısı, rozetler', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('6 hizmet · 3 kategori · Kadıköy fiyatları'), findsOne);
    expect(find.text('45 dk · 450\u00a0₺ · Saç'), findsOneWidget);
    expect(find.text("2 sa · 1.250\u00a0₺'den · Renk"), findsOneWidget);
    expect(find.text('Aşamalı'), findsOneWidget);
    expect(find.text('Kapora %30'), findsOneWidget);
    expect(find.text('Kapora 300\u00a0₺'), findsOneWidget);
    expect(find.text('3 sa · fiyat salonda · Saç'), findsOneWidget);
    expect(find.text('Online kapalı'), findsOneWidget);
    expect(
      h.api.to('GET', servicesPath).single.options.queryParameters['branchId'],
      '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
    );
  });

  testWidgets('kategori süzgeci', (tester) async {
    await open(tester);
    await tester.tap(find.text('Renk').first);
    await tester.pumpAndSettle();
    expect(find.text('Boya'), findsOneWidget);
    expect(find.text('Saç kesimi'), findsNothing);
    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();
    expect(find.text('Saç kesimi'), findsOneWidget);
  });

  testWidgets('kategori ekle; aynı ad 409', (tester) async {
    final h = await open(tester);
    h.api.reply('POST', categoriesPath, {'code': 'conflict'}, status: 409);
    await tester.scrollUntilVisible(
      find.text('Kategori ekle'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Kategori ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kategoriyi ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Kategori adını girin.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Saç');
    await tester.tap(find.text('Kategoriyi ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Bu adda bir kategori zaten var.'), findsOneWidget);
    h.api.reply('POST', categoriesPath, {
      'id': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8004',
      'name': 'Tırnak',
      'sortOrder': 3,
      'isActive': true,
      'serviceCount': 0,
    }, status: 201);
    await tester.enterText(find.byType(TextField), 'Tırnak');
    await tester.tap(find.text('Kategoriyi ekle'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', categoriesPath).last.body, {'name': 'Tırnak'});
    expect(find.text('Kategori eklendi'), findsOneWidget);
  });

  testWidgets('boş: hazır liste daveti; yalnız fiyatlı seçililer gider', (
    tester,
  ) async {
    final h = await open(tester, services: {'items': <Object?>[]});
    expect(find.text('Henüz hizmet yok'), findsOneWidget);
    expect(find.textContaining('Kuaför için hazır bir liste'), findsOne);
    await tester.tap(find.text('Hazır listeden seç'));
    await tester.pumpAndSettle();
    expect(find.text('Hazır liste'), findsOneWidget);
    expect(find.text('8 seçili · fiyatı girilen 0'), findsOneWidget);
    await tester.enterText(price('Saç kesimi'), '450');
    await tester.enterText(price('Fön'), '190');
    await tester.tap(find.bySemanticsLabel('Topuz'));
    await tester.pumpAndSettle();
    expect(find.text('7 seçili · fiyatı girilen 2'), findsOneWidget);
    h.api.reply('POST', fromTemplatesPath, catalogServicesJson(), status: 201);
    await tester.tap(find.text('2 hizmeti ekle'));
    await tester.pumpAndSettle();
    final request = h.api.to('POST', fromTemplatesPath).single;
    expect(request.header('Idempotency-Key'), isNotEmpty);
    expect(request.body, {
      'items': [
        {
          'templateId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8200',
          'price': {'amountMinor': 45000, 'currency': 'TRY'},
        },
        {
          'templateId': '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8201',
          'price': {'amountMinor': 19000, 'currency': 'TRY'},
        },
      ],
    });
    expect(find.text('6 hizmet eklendi'), findsOneWidget);
  });

  // iOS sayı klavyesinde "Bitti" tuşu yok: alanın dışına dokunmak klavyeyi
  // kapatır, alttaki buton yeniden görünür.
  testWidgets('hazır liste: dışarı dokununca klavye kapanır', (tester) async {
    await open(tester, services: {'items': <Object?>[]});
    await tester.tap(find.text('Hazır listeden seç'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(price('Saç kesimi'));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tap(find.text('Hazır liste'));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(
      FocusManager.instance.primaryFocus?.context?.widget,
      isNot(isA<EditableText>()),
    );
  });

  testWidgets('hazır liste: listeyi kaydırınca klavye kapanır', (tester) async {
    await open(tester, services: {'items': <Object?>[]});
    await tester.tap(find.text('Hazır listeden seç'));
    await tester.pumpAndSettle();
    await tester.showKeyboard(price('Saç kesimi'));
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.drag(find.byType(ListView).first, const Offset(0, -200));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('hazır liste: hatalı fiyat istek göndermez', (tester) async {
    final h = await open(tester, services: {'items': <Object?>[]});
    await tester.tap(find.text('Hazır listeden seç'));
    await tester.pumpAndSettle();
    await tester.enterText(price('Saç kesimi'), '450');
    await tester.enterText(price('Fön'), 'abc');
    await tester.tap(find.text('1 hizmeti ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Fiyatı kontrol edin.'), findsOneWidget);
    expect(h.api.to('POST', fromTemplatesPath), isEmpty);
  });

  testWidgets("service.manage yoksa Menü'de Hizmetler yok", (tester) async {
    await openTab(
      tester,
      'Menü',
      session: {
        ...ownerSessionJson,
        'permissions': [
          for (final p in ownerSessionJson['permissions']! as List<String>)
            if (p != 'service.manage') p,
        ],
      },
      setup: (api) => api.reply('GET', '/api/v1/manage/me/commission-summary', {
        'code': 'not_found',
      }, status: 404),
    );
    expect(find.text('Hizmetler'), findsNothing);
    expect(find.text('İşletme bilgileri'), findsOneWidget);
  });

  // Kural: alan-modeli.md § Service "Pasifleştirme" (B8, T-193).
  group('pasif hizmetler', () {
    final perma = inactiveServicesJson().first! as Map<String, Object?>;
    final permaPath = '$servicesPath/${perma['id']}';
    Map<String, Object?> withInactive() => {
      'items': [
        ...catalogServicesJson()['items']! as List,
        ...inactiveServicesJson(),
      ],
    };

    testWidgets('sayılara girmez, "Pasif" süzgecinde listelenir', (
      tester,
    ) async {
      final h = await open(tester, services: withInactive());
      expect(find.text('6 hizmet · 3 kategori · Kadıköy fiyatları'), findsOne);
      expect(find.text('Perma'), findsNothing);
      expect(
        h.api
            .to('GET', servicesPath)
            .single
            .options
            .queryParameters['includeInactive'],
        true,
      );
      await tester.tap(find.text('Pasif · 2'));
      await tester.pumpAndSettle();
      expect(find.text('2 sa · 1.400\u00a0₺ · Saç'), findsOneWidget);
      expect(find.text('Kaş laminasyonu'), findsOneWidget);
      expect(find.text('Saç kesimi'), findsNothing);
      await tester.tap(find.text('Tümü'));
      await tester.pumpAndSettle();
      expect(find.text('Perma'), findsNothing);
      expect(find.text('Saç kesimi'), findsOneWidget);
    });

    testWidgets('pasif hizmet yoksa süzgeç çıkmaz', (tester) async {
      await open(tester);
      expect(find.textContaining('Pasif'), findsNothing);
    });

    testWidgets('etkinleştir: yalnız durum yazılır', (tester) async {
      final h = await open(tester, services: withInactive());
      h.api
        ..reply('GET', permaPath, perma)
        ..reply('PUT', permaPath, {...perma, 'isActive': true});
      await tester.tap(find.text('Pasif · 2'));
      await tester.pumpAndSettle();
      h.api.reply('GET', servicesPath, catalogServicesJson());
      await tester.tap(find.text('Etkinleştir').first);
      await tester.pumpAndSettle();
      final put = h.api.to('PUT', permaPath).single;
      final body = put.body! as Map<String, Object?>;
      expect(body['isActive'], true);
      expect(body['price'], perma['price']);
      expect(body['staffIds'], perma['staffIds']);
      expect(put.options.headers['If-Match'], isNotNull);
      expect(find.text('Perma etkinleştirildi'), findsOneWidget);
      expect(find.text('Saç kesimi'), findsOneWidget);
    });

    testWidgets('etkinleştir: aynı adlı etkin hizmet varsa nedeni yazar', (
      tester,
    ) async {
      final h = await open(tester, services: withInactive());
      h.api
        ..reply('GET', permaPath, perma)
        ..reply('PUT', permaPath, {
          'code': 'validation_failed',
          'errors': {
            'name': ['already_exists'],
          },
        }, status: 400);
      await tester.tap(find.text('Pasif · 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Etkinleştir').first);
      await tester.pumpAndSettle();
      expect(find.text('Bu adda bir hizmet zaten var.'), findsOneWidget);
      expect(find.text('Perma'), findsOneWidget);
    });
  });
}
