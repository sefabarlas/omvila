import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/ui.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/open_tab.dart';
import '../../helpers/screen_fixtures.dart';
import '../today_screen_test.dart' show tapCentered;
import 'branch_selection_test.dart' show twoBranchSessionJson;

// Kural: #492 (SubeSec, SubeEkle, SubeEkleSinir). Birden çok şubede Bugün
// başlığındaki şube adı şube seçimini açar; seçim cihaza yazılır ve Bugün
// seçili şubeyle okunur. Tek şubede başlık düz yazı. "Şube ekle" yalnız
// settings.manage ile; saatler ve fiyatlar seçili şubeden kopyalanır veya
// sonra girilir; plan sınırında (403 planLimit) şerit çıkar, buton pasifleşir;
// eklenen şube seçilir.
void main() {
  const kadikoy = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01';
  const nisantasi = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a02';
  const branchesPath = '/api/v1/manage/branches';
  const todayPath = '/api/v1/manage/today';

  Map<String, Object?> nisantasiJson() => {
    ...branchJson(name: 'Nişantaşı', phone: '+902123304040'),
    'id': nisantasi,
    'slug': 'nisantasi',
    'addressLine': 'Teşvikiye Cad. 18',
    'district': 'Şişli',
  };

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(LabeledField, label),
    matching: find.byType(TextField),
  );

  Future<Harness> openToday(
    WidgetTester tester,
    Map<String, Object?> session,
  ) async {
    final h = Harness()..signIn(session: session);
    h.api
      ..reply('GET', todayPath, todayJson())
      ..reply('GET', branchesPath, {
        'items': [branchJson(), nisantasiJson()],
      });
    await h.pumpApp(tester);
    return h;
  }

  Future<Harness> openBranchNew(
    WidgetTester tester, {
    Map<String, Object?> session = ownerSessionJson,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', '/api/v1/manage/brand', brandJson())
        ..reply('GET', '$branchesPath/$kadikoy', branchJson()),
    );
    await tapCentered(tester, find.text('İşletme bilgileri'));
    await tester.pumpAndSettle();
    final size = tester.view.physicalSize;
    tester.view.physicalSize = Size(size.width, size.height * 1.4);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
    await tapCentered(tester, find.text('Şube ekle'));
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> fill(WidgetTester tester) async {
    await tester.enterText(field('Şube adı'), 'Nişantaşı');
    await tester.enterText(field('Adres'), 'Teşvikiye Cad. 18');
    await tester.enterText(field('İlçe'), 'Şişli');
    await tester.enterText(field('İl'), 'İstanbul');
    await tester.enterText(field('Şube telefonu'), '212 330 40 40');
    await tester.pumpAndSettle();
  }

  testWidgets('tek şubede başlık düz yazı, seçim açılmaz', (tester) async {
    await openToday(tester, ownerSessionJson);

    await tester.tap(find.textContaining('· Kadıköy'));
    await tester.pumpAndSettle();

    expect(
      find.text('Takvim, kasa, stok ve raporlar seçtiğiniz şubeyi gösterir.'),
      findsNothing,
    );
  });

  testWidgets('iki şubede seçim cihaza yazılır, Bugün seçili şubeyle okunur', (
    tester,
  ) async {
    final h = await openToday(tester, twoBranchSessionJson);
    expect(
      h.api.to('GET', todayPath).last.options.queryParameters['branchId'],
      kadikoy,
    );

    await tester.tap(find.textContaining('· Kadıköy'));
    await tester.pumpAndSettle();
    expect(find.text('Moda Cad. 42, Kadıköy'), findsOneWidget);
    expect(find.text('Teşvikiye Cad. 18, Şişli'), findsOneWidget);
    expect(find.text('Şube ekle'), findsOneWidget);

    await tester.tap(find.text('Nişantaşı'));
    await tester.pumpAndSettle();

    expect(h.store.values['branch.selected'], nisantasi);
    expect(
      h.api.to('GET', todayPath).last.options.queryParameters['branchId'],
      nisantasi,
    );
  });

  testWidgets('settings.manage yoksa seçimde Şube ekle yok', (tester) async {
    await openToday(tester, {
      ...twoBranchSessionJson,
      'permissions': [
        for (final p in ownerSessionJson['permissions']! as List<String>)
          if (p != 'settings.manage') p,
      ],
    });

    await tester.tap(find.textContaining('· Kadıköy'));
    await tester.pumpAndSettle();

    expect(find.text('Nişantaşı'), findsOneWidget);
    expect(find.text('Şube ekle'), findsNothing);
  });

  testWidgets('Şube ekle: gövde, kopyalama seçimi, yeni şube seçilir', (
    tester,
  ) async {
    final h = await openBranchNew(tester);
    expect(find.text('Kadıköy saatleriyle aynı'), findsOneWidget);
    expect(find.text("Kadıköy'den kopyala"), findsOneWidget);

    h.api.on('POST', branchesPath, (_) {
      // Oturum yenilenince yeni şube kapsamda.
      h.api.reply('GET', '/api/v1/manage/session', twoBranchSessionJson);
      return FakeResponse(201, nisantasiJson());
    });
    await fill(tester);
    await tapCentered(tester, find.text('Sonra gireceğim'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Şubeyi ekle'));
    await tester.pumpAndSettle();

    final post = h.api.to('POST', branchesPath).single;
    expect(post.header('Idempotency-Key'), isNotEmpty);
    expect(post.body, {
      'name': 'Nişantaşı',
      'addressLine': 'Teşvikiye Cad. 18',
      'district': 'Şişli',
      'city': 'İstanbul',
      'phone': '+902123304040',
      'copyWorkingHoursFromBranchId': null,
      'copyServicePricesFromBranchId': kadikoy,
    });
    expect(h.store.values['branch.selected'], nisantasi);
    expect(find.text('Nişantaşı şubesi eklendi'), findsOneWidget);
  });

  testWidgets('Şube ekle: eksik alanlar gönderilmez', (tester) async {
    final h = await openBranchNew(tester);

    await tester.tap(find.text('Şubeyi ekle'));
    await tester.pumpAndSettle();

    expect(find.text('Şube adı en az 2 harf olmalı.'), findsOneWidget);
    expect(find.text('Adresi girin.'), findsOneWidget);
    expect(h.api.to('POST', branchesPath), isEmpty);
  });

  testWidgets('plan sınırı: şerit çıkar, buton pasifleşir', (tester) async {
    final h = await openBranchNew(tester);
    h.api.reply('POST', branchesPath, {
      'code': 'forbidden',
      'meta': {
        'planLimit': {'branches': 1},
      },
    }, status: 403);
    await fill(tester);

    await tester.tap(find.text('Şubeyi ekle'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining(
        'Planınızın şube sınırına ulaştınız.',
        findRichText: true,
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Şubeyi ekle'));
    await tester.pumpAndSettle();
    expect(h.api.to('POST', branchesPath), hasLength(1));
    expect(h.store.values['branch.selected'], isNull);
  });
}
