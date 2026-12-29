import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (HizmetEkle, HizmetEkleAsama, HizmetEkleKapora,
// AsamaEkle), ServiceWrite: yeni hizmet Idempotency-Key ile, düzenleme
// If-Match ile gider; aşama varsa süre aşama toplamıdır; kapora yalnız aktif
// IBAN varken seçilir; şubeye özel fiyatı olan hizmette genel fiyat
// değişmez, fiyat şubeye yazılır (manageSetBranchServicePrice); aynı ad 409.
void main() {
  const servicesPath = '/api/v1/manage/services';
  const kesim = '$servicesPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8101';
  const keratin = '$servicesPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8105';

  Map<String, Object?> listed(int n) =>
      (catalogServicesJson()['items']! as List)[n] as Map<String, Object?>;

  Future<Harness> open(
    WidgetTester tester, {
    bool depositAvailable = true,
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
        ..reply('GET', '/api/v1/manage/service-categories', categoriesJson())
        ..reply('GET', '/api/v1/manage/staff', staffJson())
        ..reply(
          'GET',
          '/api/v1/manage/brand/settings',
          brandSettingsJson(depositAvailable: depositAvailable),
        )
        ..reply('GET', '/api/v1/manage/brand/bank-account', {
          'configured': true,
          'isActive': true,
          'transferCodePrefix': 'OMV',
          'transferWindowMinutes': 120,
          'version': 'v1',
        }),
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

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(LabeledField, label),
    matching: find.byType(TextField),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, finder);
    await tester.pumpAndSettle();
  }

  Future<void> submit(WidgetTester tester, String label) async {
    await tester.tap(find.widgetWithText(OmvilaButon, label));
    await tester.pumpAndSettle();
  }

  testWidgets('yeni hizmet: aşama, kapora ve personel ile', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Hizmet'));
    await tester.pumpAndSettle();
    expect(find.text('Hizmet ekle'), findsOneWidget);
    expect(find.text('Kadıköy şubesi'), findsOneWidget);
    await tester.enterText(field('Hizmet adı'), 'Balyaj');
    await tester.tap(find.text('Renk'));
    await tester.enterText(field('Fiyat'), '2.800');
    await tester.tap(find.text('En az'));
    await tester.pumpAndSettle();
    expect(find.text('En az: sayfada "2.800 ₺\'den" yazar.'), findsOne);
    await tap(tester, find.text('Can Yücel'));

    for (final (name, minutes, idle) in const [
      ('Uygulama', '45', false),
      ('Bekleme', '40', true),
    ]) {
      await tap(tester, find.text('Aşama ekle'));
      await tester.enterText(field('Aşama adı'), name);
      await tester.enterText(field('Süre').last, minutes);
      if (idle) {
        await tester.tap(find.text('Personel boşta'));
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('Aşamayı ekle'));
      await tester.pumpAndSettle();
    }

    expect(
      find.text('Aşamalar toplamı 1 sa 25 dk. Süre bu toplamla aynı olmalı.'),
      findsOneWidget,
    );
    // Klavye dışarı basınca kapandığı için sayfa eski alana geri kaymaz.
    await tester.scrollUntilVisible(
      field('Süre'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(tester.widget<TextField>(field('Süre')).controller!.text, '85');

    await tap(tester, find.text('IBAN tanımlı · havale süresi 2 saat'));
    await tester.tap(find.text('Her zaman iste'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Yüzde'));
    await tester.enterText(field('Kapora oranı'), '30');
    await tester.pumpAndSettle();

    h.api.reply('POST', servicesPath, listed(3), status: 201);
    await submit(tester, 'Hizmeti ekle');
    final request = h.api.to('POST', servicesPath).single;
    expect(request.header('Idempotency-Key'), isNotEmpty);
    final body = request.body! as Map<String, Object?>;
    expect(body['name'], 'Balyaj');
    expect(body['categoryId'], '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8002');
    expect(body['durationMinutes'], 85);
    expect(body['price'], {'amountMinor': 280000, 'currency': 'TRY'});
    expect(body['priceDisplay'], 'StartingFrom');
    expect(body['deposit'], {'mode': 'Always', 'percent': 30});
    expect(body['staffIds'], [defneId, zeynepId]);
    expect(body['stages'], [
      {'name': 'Uygulama', 'durationMinutes': 45, 'staffBusy': true},
      {'name': 'Bekleme', 'durationMinutes': 40, 'staffBusy': false},
    ]);
    expect(find.text('Hizmet eklendi'), findsOneWidget);
  });

  testWidgets('boş form gönderilmez; aşama kaldırılır', (tester) async {
    final h = await open(tester, services: {'items': <Object?>[]});
    await tester.tap(find.text('Kendim ekleyeyim'));
    await tester.pumpAndSettle();
    await submit(tester, 'Hizmeti ekle');
    expect(find.text('Hizmet adını girin.'), findsOneWidget);
    expect(find.text('Süre 5 ile 720 dakika arasında olmalı.'), findsOneWidget);
    expect(find.text('Fiyatı girin: 450 veya 85,50 gibi.'), findsOneWidget);
    expect(h.api.to('POST', servicesPath), isEmpty);

    await tap(tester, find.text('Aşama ekle'));
    await tester.tap(find.text('Aşamayı ekle'));
    await tester.pumpAndSettle();
    expect(find.text('Aşama adını girin.'), findsOneWidget);
    await tester.enterText(field('Aşama adı'), 'Uygulama');
    await tester.enterText(field('Süre').last, '45');
    await tester.tap(find.text('Aşamayı ekle'));
    await tester.pumpAndSettle();
    await tap(tester, find.text('Uygulama'));
    await tester.tap(find.text('Aşamayı kaldır'));
    await tester.pumpAndSettle();
    expect(find.text('Uygulama'), findsNothing);
  });

  testWidgets('düzenleme: If-Match, formda olmayan alanlar korunur', (
    tester,
  ) async {
    final h = await open(tester);
    h.api.reply('GET', kesim, {
      ...listed(0),
      'bufferAfterMinutes': 10,
      'requiresApproval': false,
      'version': 'v7',
    });
    await tester.tap(find.text('Saç kesimi'));
    await tester.pumpAndSettle();
    expect(find.text('Hizmeti düzenle'), findsOneWidget);
    expect(tester.widget<TextField>(field('Fiyat')).controller!.text, '450');
    await tester.enterText(field('Fiyat'), '500');
    h.api.reply('PUT', kesim, listed(0));
    await submit(tester, 'Kaydet');
    final request = h.api.to('PUT', kesim).single;
    expect(request.header('If-Match'), 'v7');
    final body = request.body! as Map<String, Object?>;
    expect(body['price'], {'amountMinor': 50000, 'currency': 'TRY'});
    expect(body['bufferAfterMinutes'], 10);
    expect(body['requiresApproval'], false);
    expect(find.text('Hizmet kaydedildi'), findsOneWidget);
  });

  testWidgets('şube fiyatlı hizmet: fiyat şubeye yazılır', (tester) async {
    final services = catalogServicesJson();
    (services['items']! as List)[4] = {...listed(4), 'isBranchPrice': true};
    final h = await open(tester, services: services);
    h.api
      ..reply('GET', keratin, {
        ...listed(4),
        'price': {'amountMinor': 200000, 'currency': 'TRY'},
      })
      ..reply('PUT', keratin, listed(4))
      ..reply('PUT', '$keratin/branch-prices/$branchId', {
        'price': {'amountMinor': 260000, 'currency': 'TRY'},
        'isAvailable': true,
      });
    await tap(tester, find.text('Keratin'));
    await tester.enterText(field('Fiyat'), '2.600');
    await submit(tester, 'Kaydet');
    final body = h.api.to('PUT', keratin).single.body! as Map<String, Object?>;
    expect(body['price'], {'amountMinor': 200000, 'currency': 'TRY'});
    expect(h.api.to('PUT', '$keratin/branch-prices/$branchId').single.body, {
      'price': {'amountMinor': 260000, 'currency': 'TRY'},
      'isAvailable': true,
      'durationOverrideMinutes': null,
    });
  });

  testWidgets('IBAN yoksa kapora seçilemez', (tester) async {
    await open(tester, depositAvailable: false);
    await tester.tap(find.text('Hizmet'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text("IBAN yok · Menü › Kapora ve IBAN'dan ekleyin"),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byTooltip('Kapora'), findsNothing);
  });

  testWidgets('aynı ad 409', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Hizmet'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Hizmet adı'), 'Fön');
    await tester.enterText(field('Süre'), '30');
    await tester.enterText(field('Fiyat'), '190');
    h.api.reply('POST', servicesPath, {'code': 'conflict'}, status: 409);
    await submit(tester, 'Hizmeti ekle');
    expect(find.text('Bu adda bir hizmet zaten var.'), findsOneWidget);
  });

  // Kural: alan-modeli.md § Service "Pasifleştirme" (B8, T-193).
  group('pasifleştir', () {
    Future<Harness> openKesim(WidgetTester tester) async {
      final h = await open(tester);
      h.api.reply('GET', kesim, listed(0));
      await tester.tap(find.text('Saç kesimi'));
      await tester.pumpAndSettle();
      return h;
    }

    testWidgets('onaydan sonra yalnız durum yazılır ve listeye döner', (
      tester,
    ) async {
      final h = await openKesim(tester);
      h.api.reply('PUT', kesim, {...listed(0), 'isActive': false});
      await tap(tester, find.text('Hizmeti pasifleştir'));
      expect(find.text('Saç kesimi pasifleştirilsin mi?'), findsOneWidget);
      await tester.tap(find.text('Vazgeç'));
      await tester.pumpAndSettle();
      expect(h.api.to('PUT', kesim), isEmpty);

      await tap(tester, find.text('Hizmeti pasifleştir'));
      h.api.reply('GET', servicesPath, {
        'items': [
          for (final (i, s)
              in (catalogServicesJson()['items']! as List).indexed)
            if (i == 0) {...listed(0), 'isActive': false} else s,
        ],
      });
      await tester.tap(find.text('Pasifleştir'));
      await tester.pumpAndSettle();
      final body = h.api.to('PUT', kesim).single.body! as Map<String, Object?>;
      expect(body['isActive'], false);
      expect(body['price'], listed(0)['price']);
      expect(find.text('Saç kesimi pasifleştirildi'), findsOneWidget);
      expect(find.text('Pasif · 1'), findsOneWidget);
      expect(find.text('5 hizmet · 3 kategori · Kadıköy fiyatları'), findsOne);
    });

    testWidgets('kullanımdaki hizmette nerede kullanıldığı yazar', (
      tester,
    ) async {
      final h = await openKesim(tester);
      h.api.reply('PUT', kesim, {
        'code': 'service_in_use',
        'meta': {
          'packageNames': ['Kesim paketi'],
          'remainingSessions': 7,
          'customerCount': 3,
          'isLoyaltyReward': false,
          'unusedRewardCount': 0,
        },
      }, status: 409);
      await tap(tester, find.text('Hizmeti pasifleştir'));
      await tester.tap(find.text('Pasifleştir'));
      await tester.pumpAndSettle();
      expect(find.text('Saç kesimi kullanımda'), findsOneWidget);
      expect(find.text('Kesim paketi'), findsOneWidget);
      expect(find.text('7 seans · 3 müşteri'), findsOneWidget);
      expect(find.text('Sadakat kartı hediyesi'), findsNothing);
      await tester.tap(find.text('Kapat'));
      await tester.pumpAndSettle();
      expect(find.text('Saç kesimi kullanımda'), findsNothing);
      expect(find.text('Hizmeti pasifleştir'), findsOneWidget);
    });

    testWidgets('yeni hizmette düğme yok', (tester) async {
      await open(tester);
      await tester.tap(find.text('Hizmet'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Online randevuya açık'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Hizmeti pasifleştir'), findsNothing);
    });
  });
}
