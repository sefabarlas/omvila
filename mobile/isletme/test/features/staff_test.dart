import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (Personel, PersonelBos, PersonelEkle, PersonelHizmetAyar,
// PersonelPrim), roller-yetkiler.md: Menü › Personel yalnız staff.manage ile;
// liste ilk şubenin etkin personeli; "Bu hafta" bu haftanın (Pazartesi –
// bugün) tamamlanan randevuları commission.view, doluluk report.view ile
// okunur, okunamayan değer yazılmaz (sahte sayı yok). Yalnız sahip varsa
// ekip daveti. Personel ekle Idempotency-Key ile; saatler şubeden kopyalanır,
// davet SMS'i yalnız telefon girilmişse.
void main() {
  const staffPath = '/api/v1/manage/staff';
  const commissionsPath = '/api/v1/manage/reports/commissions';
  const overviewPath = '/api/v1/manage/overview';

  Future<Harness> open(
    WidgetTester tester, {
    bool onlyOwner = false,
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
        ..reply('GET', staffPath, teamJson(onlyOwner: onlyOwner))
        ..reply('GET', commissionsPath, teamCommissionJson())
        ..reply('GET', overviewPath, teamOverviewJson())
        ..reply('GET', '/api/v1/manage/services', catalogServicesJson())
        ..reply('GET', '/api/v1/manage/service-categories', categoriesJson()),
    );
    await tester.scrollUntilVisible(
      find.text('Personel'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Personel'));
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

  testWidgets('dolu: rol, unvan, haftalık sayılar ve online rozeti', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('4 kişi · Kadıköy'), findsOneWidget);
    expect(find.text('Berber · Personel'), findsOneWidget);
    expect(find.text('Renk uzmanı · Şube yöneticisi'), findsOneWidget);
    expect(find.text('Bu hafta 31 randevu · doluluk %72'), findsOneWidget);
    // Can'ın prim satırı yok: yalnız doluluk.
    expect(find.text('Doluluk %30'), findsOneWidget);
    expect(find.text('Online kapalı'), findsOneWidget);
    expect(find.text('Online açık'), findsNWidgets(3));
    final query = h.api.to('GET', commissionsPath).single.options;
    expect(query.queryParameters['from'], '2026-11-23');
    expect(query.queryParameters['to'], '2026-11-25');
    expect(
      h.api.to('GET', staffPath).single.options.queryParameters['branchId'],
      '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01',
    );
  });

  testWidgets('rapor izni yoksa sayı yazılmaz', (tester) async {
    final permissions = [
      for (final p in ownerSessionJson['permissions']! as List<Object?>)
        if (p != 'commission.view' && p != 'report.view') p,
    ];
    final h = await open(
      tester,
      session: {...ownerSessionJson, 'permissions': permissions},
    );
    expect(find.text('Berber · Personel'), findsOneWidget);
    expect(find.textContaining('Bu hafta'), findsNothing);
    expect(find.textContaining('oluluk'), findsNothing);
    expect(h.api.to('GET', commissionsPath), isEmpty);
    expect(h.api.to('GET', overviewPath), isEmpty);
  });

  testWidgets('yalnız sahip: ekip daveti, rapor istenmez', (tester) async {
    final h = await open(tester, onlyOwner: true);
    expect(find.text('1 kişi · Kadıköy'), findsOneWidget);
    expect(find.text('İşletme sahibi'), findsOneWidget);
    expect(find.text('Ekibinizi ekleyin'), findsOneWidget);
    // Kurulumu bitmiş işletmede "Tek başıma çalışıyorum" yok.
    expect(find.text('Tek başıma çalışıyorum'), findsNothing);
    expect(h.api.to('GET', commissionsPath), isEmpty);
    await tap(tester, find.text('Personel ekle'));
    expect(find.text('Personeli ekle'), findsOneWidget);
  });

  testWidgets('Menü › Personel staff.manage ister', (tester) async {
    final permissions = [
      for (final p in ownerSessionJson['permissions']! as List<Object?>)
        if (p != 'staff.manage') p,
    ];
    await openTab(
      tester,
      'Menü',
      session: {...ownerSessionJson, 'permissions': permissions},
      setup: (api) => api.reply('GET', '/api/v1/manage/me/commission-summary', {
        'code': 'not_found',
      }, status: 404),
    );
    expect(find.text('Ekip, roller ve izinler'), findsNothing);
    expect(find.text('Hizmetler'), findsOneWidget);
  });

  group('Personel ekle', () {
    Future<Harness> openForm(
      WidgetTester tester, {
      Map<String, Object?>? session,
    }) async {
      final h = await open(tester, session: session);
      await tester.tap(find.widgetWithText(FilledButton, 'Personel'));
      await tester.pumpAndSettle();
      return h;
    }

    Finder field(String label) => find.descendant(
      of: find
          .ancestor(of: find.text(label), matching: find.byType(Column))
          .first,
      matching: find.byType(TextField),
    );

    testWidgets('gövde: hizmete özel ayar, prim, rol, renk', (tester) async {
      final h = await openForm(tester, session: smsOn(ownerSessionJson));
      h.api.on(
        'POST',
        staffPath,
        (r) =>
            FakeResponse(201, {...staffDetailJson(), 'fullName': 'Deniz Kara'}),
      );
      await tester.enterText(field('Ad soyad'), 'Deniz Kara');
      await tester.enterText(field('Cep telefonu'), '538 274 19 05');
      await tester.enterText(field('Unvan'), 'Renk uzmanı');
      await tap(tester, find.text('Şube yöneticisi'));
      expect(
        find.textContaining('şubenin takvimini, müşterilerini'),
        findsOneWidget,
      );
      await tap(tester, find.bySemanticsLabel('Renk 3'));
      await tap(tester, find.bySemanticsLabel('Fön'));
      // Satır kişiye özel ayarı açar; kaydedince hizmet de seçilir.
      await tap(tester, find.text('Balyaj'));
      expect(find.text('Balyaj · Deniz Kara'), findsOneWidget);
      await tester.enterText(field('Bu kişide süre'), '210');
      await tester.enterText(field('Ek ücret'), '300');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('3 sa 30 dk (özel)'), findsOneWidget);
      expect(find.text('+300 ₺'), findsOneWidget);
      await tap(tester, find.text('Hizmet primi'));
      final sheet = find.descendant(
        of: find.byType(BottomSheet),
        matching: find.byType(TextField),
      );
      await tester.enterText(sheet.at(0), '22');
      await tester.enterText(sheet.at(1), '12,5');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('%22'), findsOneWidget);
      await tap(tester, find.text('Online randevuya açık'));
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();

      final request = h.api.to('POST', staffPath).single;
      expect(request.header('Idempotency-Key'), isNotEmpty);
      final body = request.body! as Map<String, Object?>;
      expect(body['fullName'], 'Deniz Kara');
      expect(body['phone'], '+905382741905');
      expect(body['title'], 'Renk uzmanı');
      expect(body['role'], 'BranchManager');
      expect(body['calendarColor'], '#9C8566');
      expect(body['branchIds'], ['0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01']);
      expect(body['copyBranchWorkingHours'], isTrue);
      expect(body['serviceCommissionPercent'], 22);
      expect(body['saleCommissionPercent'], 12.5);
      expect(body['isBookableOnline'], isFalse);
      expect(body['sendInvite'], isTrue);
      final services = body['services']! as List<Object?>;
      expect(services, hasLength(2));
      final byId = {
        for (final m in services.cast<Map<String, Object?>>())
          m['serviceId']: m,
      };
      expect(byId[_serviceId(2)]!['durationOverrideMinutes'], isNull);
      expect(byId[_serviceId(2)]!['surcharge'], isNull);
      expect(byId[_serviceId(4)]!['durationOverrideMinutes'], 210);
      expect(byId[_serviceId(4)]!['surcharge'], {
        'amountMinor': 30000,
        'currency': 'TRY',
      });
      expect(find.text('Deniz Kara eklendi'), findsOneWidget);
    });

    testWidgets('telefonsuz davet gitmez; kullanılmayan ilk renk', (
      tester,
    ) async {
      final h = await openForm(tester);
      h.api.reply('POST', staffPath, staffDetailJson(), status: 201);
      await tester.enterText(field('Ad soyad'), 'Deniz Kara');
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();
      final body =
          h.api.to('POST', staffPath).single.body! as Map<String, Object?>;
      expect(body.containsKey('phone'), isFalse);
      expect(body['sendInvite'], isFalse);
      // #14857A, #D85E40, #9C8566, #2F6BB8 kullanılıyor.
      expect(body['calendarColor'], '#2E7D32');
      expect(body['services'], isEmpty);
    });

    // Kural: T-176 (8): davet yalnız SMS ile gider; kapalıyken sorulmaz.
    testWidgets('SMS kapalıyken davet anahtarı yok, davet istenmez', (
      tester,
    ) async {
      final h = await openForm(tester);
      h.api.reply('POST', staffPath, staffDetailJson(), status: 201);
      expect(
        find.text("Davet SMS'i gönder", skipOffstage: false),
        findsNothing,
      );
      await tester.enterText(field('Ad soyad'), 'Deniz Kara');
      await tester.enterText(field('Cep telefonu'), '5382741905');
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();
      final body =
          h.api.to('POST', staffPath).single.body! as Map<String, Object?>;
      expect(body['phone'], '+905382741905');
      expect(body['sendInvite'], isFalse);
    });

    testWidgets('doğrulama: ad ve telefon; istek gitmez', (tester) async {
      final h = await openForm(tester);
      await tester.enterText(field('Cep telefonu'), '123');
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Ad soyadı girin.'), findsOneWidget);
      expect(
        find.text('Cep telefonu 10 haneli olmalı: 0538 274 19 05'),
        findsOneWidget,
      );
      expect(h.api.to('POST', staffPath), isEmpty);
    });

    testWidgets('hizmet ayarında geçersiz süre ve özel ayarı kaldırma', (
      tester,
    ) async {
      await openForm(tester);
      await tap(tester, find.text('Balyaj'));
      await tester.enterText(field('Bu kişide süre'), '2');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('Süre 5 ile 720 dakika arasında olmalı.'),
        findsOneWidget,
      );
      await tester.enterText(field('Bu kişide süre'), '200');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('3 sa 20 dk (özel)'), findsOneWidget);
      await tap(tester, find.text('Balyaj'));
      await tester.tap(find.text('Özel ayarı kaldır'));
      await tester.pumpAndSettle();
      expect(find.textContaining('(özel)'), findsNothing);
    });

    testWidgets('telefon kayıtlı ve plan sınırı', (tester) async {
      final h = await openForm(tester);
      h.api.reply('POST', staffPath, {
        'code': 'phone_already_exists',
      }, status: 409);
      await tester.enterText(field('Ad soyad'), 'Deniz Kara');
      await tester.enterText(field('Cep telefonu'), '538 274 19 05');
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Bu numara zaten kayıtlı.'), findsOneWidget);

      h.api.reply('POST', staffPath, {
        'code': 'plan_limit_exceeded',
        'meta': {'planLimit': 6},
      }, status: 403);
      await tester.enterText(field('Cep telefonu'), '538 274 19 06');
      await tester.tap(find.text('Personeli ekle'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Markanın personel veya şube sayısı bu planın sınırını aşıyor.',
        ),
        findsOneWidget,
      );
      expect(find.text('Personeli ekle'), findsOneWidget);
    });
  });
}

String _serviceId(int n) => '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f810$n';
