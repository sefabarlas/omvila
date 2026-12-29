import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/presentation/business_info_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (IsletmeBilgileri): marka adı ve türü (manageUpdateBrand),
// ilk şubenin adı, adresi, ilçe, il ve telefonu (manageUpdateBranch); yalnız
// değişen kayıt If-Match ile gider, formda olmayan alanlar korunur; 412'de
// güncel kayıt okunur. Menü › Kurulum yalnız settings.manage ile görünür.
void main() {
  const brandPath = '/api/v1/manage/brand';
  const branchPath =
      '/api/v1/manage/branches/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01';

  Finder field(String label) => find.descendant(
    of: find.widgetWithText(LabeledField, label),
    matching: find.byType(TextField),
  );

  Future<Harness> open(WidgetTester tester) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', brandPath, brandJson())
        ..reply('GET', branchPath, branchJson()),
    );
    await tapCentered(tester, find.text('İşletme bilgileri'));
    await tester.pumpAndSettle();
    // Açıklama test yazı tipinde iki satır; son alan da ağaçta kalsın.
    final size = tester.view.physicalSize;
    tester.view.physicalSize = Size(size.width, size.height * 1.2);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.pumpAndSettle();
    return h;
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
  }

  test('telefon: ulusal gösterim ve giriş', () {
    expect(nationalPhone('+902164187705'), '216 418 77 05');
    expect(nationalPhone(null), '');
    expect(branchPhoneInput('216 418 77 05'), '+902164187705');
    expect(branchPhoneInput('0216 418 77 05'), '+902164187705');
    expect(branchPhoneInput(''), isNull);
    expect(branchPhoneInput('216 418'), '');
  });

  testWidgets('dolu: marka ve şube alanları', (tester) async {
    await open(tester);
    expect(
      find.text('Rezervasyon sayfanızda ve mesajlarda görünür.'),
      findsOne,
    );
    expect(
      tester.widget<TextField>(field('İşletme adı')).controller!.text,
      'Kuaför Defne',
    );
    expect(find.text('Kadıköy şubesi'), findsOneWidget);
    expect(
      tester.widget<TextField>(field('Adres')).controller!.text,
      'Moda Cad. 42',
    );
    expect(tester.widget<TextField>(field('İl')).controller!.text, 'İstanbul');
    expect(
      tester.widget<TextField>(field('Şube telefonu')).controller!.text,
      '216 418 77 05',
    );
    expect(
      tester.getSemantics(find.text('Kuaför')),
      isSemantics(isSelected: true, isButton: true),
    );
  });

  testWidgets('yalnız marka değişince yalnız marka gider, oturum yenilenir', (
    tester,
  ) async {
    final h = await open(tester);
    h.api.reply('PATCH', brandPath, {...brandJson(version: '4'), 'name': 'X'});
    await tester.enterText(field('İşletme adı'), 'Berber Defne');
    await tester.tap(find.text('Berber'));
    await save(tester);
    final request = h.api.to('PATCH', brandPath).single;
    expect(request.header('If-Match'), '3');
    final body = request.body! as Map<String, Object?>;
    expect(body['name'], 'Berber Defne');
    expect(body['industryCode'], 'barber');
    expect(h.api.to('PATCH', branchPath), isEmpty);
    expect(h.api.to('GET', '/api/v1/manage/session').length, greaterThan(1));
    expect(find.text('Kaydedildi'), findsOneWidget);
  });

  // Kural: dilim-14 kabul kriteri 1 (tür işletme bilgilerinden de değişir).
  testWidgets('yeni işletme türü seçilip kaydedilir', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', brandPath, brandJson(version: '4'));
    await tester.tap(find.text('Fotoğraf stüdyosu'));
    await save(tester);
    final request = h.api.to('PATCH', brandPath).single;
    final body = request.body! as Map<String, Object?>;
    expect(body['industryCode'], 'photography');
  });

  testWidgets('şube: adres, ilçe, telefon; diğer alanlar korunur', (
    tester,
  ) async {
    final h = await open(tester);
    h.api.reply('PATCH', branchPath, branchJson(version: '5'));
    await tester.enterText(field('Adres'), 'Bahariye Cad. 7');
    await tester.enterText(field('Şube telefonu'), '0216 555 11 22');
    await save(tester);
    final request = h.api.to('PATCH', branchPath).single;
    expect(request.header('If-Match'), '4');
    expect(request.body, containsPair('addressLine', 'Bahariye Cad. 7'));
    expect(request.body, containsPair('phone', '+902165551122'));
    expect(request.body, containsPair('postalCode', '34710'));
    expect(request.body, containsPair('slotIntervalMinutes', 15));
    expect(h.api.to('PATCH', brandPath), isEmpty);
  });

  // Kaydedilen kayıt formda kalır: önbellekteki eski kayıt formu eski
  // değerlerle ve eski sürümle yeniden doldurmaz (yoksa ikinci kayıt yanlış
  // 412 alır).
  testWidgets(
    'kaydetten sonra form kayıtlı değerlerde, ikinci kayıt yeni sürümle',
    (tester) async {
      final h = await open(tester);
      h.api.reply('PATCH', branchPath, {
        ...branchJson(version: '5'),
        'addressLine': 'Bahariye Cad. 7',
      });
      await tester.enterText(field('Adres'), 'Bahariye Cad. 7');
      await save(tester);
      expect(find.text('Kaydedildi'), findsOneWidget);
      expect(
        tester.widget<TextField>(field('Adres')).controller!.text,
        'Bahariye Cad. 7',
      );

      h.api.reply('PATCH', branchPath, {
        ...branchJson(version: '6'),
        'addressLine': 'Bahariye Cad. 7',
        'district': 'Moda',
      });
      await tester.enterText(field('İlçe'), 'Moda');
      await save(tester);
      final requests = h.api.to('PATCH', branchPath);
      expect(requests.length, 2);
      expect(requests.last.header('If-Match'), '5');
      expect(
        requests.last.body,
        containsPair('addressLine', 'Bahariye Cad. 7'),
      );
    },
  );

  testWidgets('doğrulama: boş alanlar ve eksik telefon istek göndermez', (
    tester,
  ) async {
    final h = await open(tester);
    await tester.enterText(field('İşletme adı'), 'K');
    await tester.enterText(field('İlçe'), '');
    await tester.enterText(field('Şube telefonu'), '216 41');
    await save(tester);
    expect(find.text('İşletme adı en az 2 harf olmalı.'), findsOneWidget);
    expect(find.text('İlçeyi girin.'), findsOneWidget);
    expect(find.text('Telefon numarasını kontrol edin.'), findsOneWidget);
    expect(h.api.to('PATCH', brandPath), isEmpty);
    expect(h.api.to('PATCH', branchPath), isEmpty);
  });

  testWidgets('412: mesaj, güncel kayıt yeniden okunur', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', branchPath, {
      'code': 'precondition_failed',
    }, status: 412);
    h.api.reply('GET', branchPath, {
      ...branchJson(version: '9'),
      'name': 'Moda şubesi',
    });
    await tester.enterText(field('Şube adı'), 'Moda');
    await save(tester);
    expect(find.textContaining('başka bir oturumda'), findsOneWidget);
    expect(h.api.to('GET', branchPath).length, 2);
    expect(
      tester.widget<TextField>(field('Şube adı')).controller!.text,
      'Moda şubesi',
    );
    h.api.reply('PATCH', branchPath, branchJson(version: '10'));
    await tester.enterText(field('Şube adı'), 'Moda');
    await save(tester);
    expect(h.api.to('PATCH', branchPath).last.header('If-Match'), '9');
  });

  testWidgets('settings.manage yoksa Kurulum görünmez', (tester) async {
    await openTab(
      tester,
      'Menü',
      session: staffSessionJson,
      setup: (api) => api.reply(
        'GET',
        '/api/v1/manage/me/commission-summary',
        commissionJson(),
      ),
    );
    expect(find.text('İşletme bilgileri'), findsNothing);
  });
}
