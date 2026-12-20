import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/screen_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-10 (PersonelDetay, PersonelRol, PersonelUnvan, PersonelPasif,
// IzinEkle, IzinEkleSaatli, PersonelSaatleri, PersonelHizmetler),
// roller-yetkiler.md, durum-makinesi.md: güncellemeler If-Match ile;
// sahibin rolü değişmez ve sahip pasifleştirilmez; izin randevuları iptal
// etmez, kaydetmeden önce kişinin açık randevuları sayılır (iptal sayılmaz,
// bir randevunun kalemleri tek sayılır, saatli izinde yalnız örtüşenler);
// kişinin saatleri If-Match ile saatlerin sürümünü taşır; hizmetler
// kaydedilirken hizmete özel prim korunur. #489 (PersonelBilgi, T-182):
// ad, telefon ve takvim rengi düzenlenir; telefon değişince uyarı çıkar,
// davet SMS'i yalnız SMS açıkken seçilir; sahibin telefonu değişmez; prim
// hizmet ve paket satışı için ayrı kaydedilir.
void main() {
  const staffPath = '/api/v1/manage/staff';
  final mertPath = '$staffPath/${teamIds.mert}';
  final timeOffPath = '$mertPath/time-off';

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? detail,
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
        ..reply('GET', staffPath, teamJson())
        ..reply(
          'GET',
          '/api/v1/manage/reports/commissions',
          teamCommissionJson(),
        )
        ..reply('GET', '/api/v1/manage/overview', teamOverviewJson())
        ..reply('GET', '/api/v1/manage/services', catalogServicesJson())
        ..reply('GET', '/api/v1/manage/service-categories', categoriesJson())
        ..reply('GET', mertPath, detail ?? mertDetailJson())
        ..reply('GET', timeOffPath, mertTimeOffJson())
        ..reply('GET', '/api/v1/manage/calendar', mertCalendarJson()),
    );
    await tester.scrollUntilVisible(
      find.text('Personel'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Personel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mert Demir'));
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

  Map<String, Object?> patchBody(Harness h) =>
      h.api.to('PATCH', mertPath).single.body! as Map<String, Object?>;

  testWidgets('detay: başlık, sayılar, saat özeti, izin, hizmetler', (
    tester,
  ) async {
    final h = await open(tester);
    expect(find.text('Berber · Personel · 0538 *** ** 05'), findsOneWidget);
    expect(find.bySemanticsLabel('Bu hafta 31'), findsOneWidget);
    expect(find.bySemanticsLabel('Doluluk %72'), findsOneWidget);
    expect(find.bySemanticsLabel('Prim %22'), findsOneWidget);
    expect(find.text('Salı–Perşembe'), findsOneWidget);
    expect(find.text('10:00–19:00'), findsOneWidget);
    expect(find.text('Cumartesi'), findsOneWidget);
    expect(find.text('24–26 Aralık'), findsOneWidget);
    expect(find.text('Yıllık izin · tüm gün'), findsOneWidget);
    expect(find.text('Saç kesimi'), findsOneWidget);
    expect(find.text('Fön'), findsOneWidget);
    expect(find.text('2 hizmet'), findsOneWidget);
    expect(
      h.api.to('GET', timeOffPath).single.options.queryParameters['from'],
      '2026-11-25',
    );
  });

  testWidgets('rol, unvan ve online If-Match ile', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', mertPath, mertDetailJson());
    await tap(tester, find.text('Rol'));
    await tester.tap(find.text('Şube yöneticisi'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(patchBody(h)['role'], 'BranchManager');
    // Unvan PATCH'te silinmesin diye mevcut değeriyle gider.
    expect(patchBody(h)['title'], 'Berber');
    expect(h.api.to('PATCH', mertPath).single.header('If-Match'), 'W/"s9"');
    expect(find.text('Rol kaydedildi'), findsOneWidget);

    h.api.requests.clear();
    await tap(tester, find.text('Unvan'));
    await tester.enterText(find.byType(TextField), 'Usta berber');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(patchBody(h)['title'], 'Usta berber');

    h.api.requests.clear();
    await tap(tester, find.text('Online randevuya açık'));
    expect(patchBody(h)['isBookableOnline'], isFalse);
  });

  testWidgets('pasifleştir: onaydan sonra listeye döner', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', mertPath, mertDetailJson());
    await tap(tester, find.text('Personeli pasifleştir'));
    expect(find.text('Mert Demir pasifleştirilsin mi?'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(h.api.to('PATCH', mertPath), isEmpty);
    await tap(tester, find.text('Personeli pasifleştir'));
    await tester.tap(find.text('Pasifleştir'));
    await tester.pumpAndSettle();
    expect(patchBody(h), {
      'displayName': null,
      'title': 'Berber',
      'bio': null,
      'isActive': false,
    });
    expect(find.text('Mert Demir pasifleştirildi'), findsOneWidget);
    expect(find.text('4 kişi · Kadıköy'), findsOneWidget);
  });

  testWidgets('sahip: rol satırı ve pasifleştirme yok', (tester) async {
    await open(tester, detail: mertDetailJson(role: 'Owner'));
    expect(find.text('Unvan'), findsOneWidget);
    expect(find.text('Rol'), findsNothing);
    expect(find.text('Personeli pasifleştir'), findsNothing);
  });

  group('kişi bilgileri', () {
    const phone = '+905382741905';

    Future<void> openInfo(WidgetTester tester) async {
      await tap(tester, find.text('Kişi bilgileri'));
      expect(find.text('Kişi bilgileri · Mert Demir'), findsOneWidget);
    }

    Finder field(String label) => find.descendant(
      of: find.ancestor(
        of: find.text(label),
        matching: find.byType(LabeledField),
      ),
      matching: find.byType(TextField),
    );

    testWidgets('telefon değişince uyarı ve davet; If-Match ile gövde', (
      tester,
    ) async {
      final h = await open(
        tester,
        detail: mertDetailJson(phone: phone),
        session: smsOn(ownerSessionJson),
      );
      expect(find.text('Berber · Personel · 0538 274 19 05'), findsOneWidget);
      h.api.reply('PATCH', mertPath, mertDetailJson(phone: phone));
      await openInfo(tester);
      expect(find.text('Telefon değişiyor'), findsNothing);
      await tester.enterText(field('Ad soyad'), 'Mert Demirci');
      await tester.enterText(field('Cep telefonu'), '0538 274 19 06');
      await tester.pumpAndSettle();
      expect(find.text('Telefon değişiyor'), findsOneWidget);
      expect(
        find.text(
          '0538 274 19 05 artık giriş yapamaz, açık oturumları kapanır. '
          'Mert Demir yeni numarayla giriş yaptığında hesabı açılır.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.bySemanticsLabel('Renk 3'));
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(patchBody(h), {
        'fullName': 'Mert Demirci',
        'calendarColor': omvilaPersonelRenkleri[2],
        'displayName': null,
        'title': 'Berber',
        'bio': null,
        'phone': '+905382741906',
        'sendInvite': true,
      });
      expect(h.api.to('PATCH', mertPath).single.header('If-Match'), 'W/"s9"');
      expect(
        find.text("Kişi bilgileri kaydedildi. Davet SMS'i sıraya alındı."),
        findsOneWidget,
      );
    });

    testWidgets('SMS kapalı: davet seçeneği yok; telefon aynıysa gitmez', (
      tester,
    ) async {
      final h = await open(tester, detail: mertDetailJson(phone: phone));
      h.api.reply('PATCH', mertPath, mertDetailJson(phone: phone));
      await openInfo(tester);
      await tester.enterText(field('Cep telefonu'), '0538 274 19 06');
      await tester.pumpAndSettle();
      expect(find.text('Telefon değişiyor'), findsOneWidget);
      expect(find.text("Davet SMS'i gönder"), findsNothing);
      await tester.enterText(field('Cep telefonu'), '0538 274 19 05');
      await tester.pumpAndSettle();
      expect(find.text('Telefon değişiyor'), findsNothing);
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(patchBody(h).containsKey('phone'), isFalse);
      expect(find.text('Kişi bilgileri kaydedildi'), findsOneWidget);
    });

    testWidgets('numara kayıtlı veya geçersiz: alanda hata, sayfa açık', (
      tester,
    ) async {
      final h = await open(tester, detail: mertDetailJson(phone: phone));
      h.api.reply('PATCH', mertPath, {
        'code': 'phone_already_exists',
      }, status: 409);
      await openInfo(tester);
      await tester.enterText(field('Cep telefonu'), '0212 123 45 67');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(
        find.text('Cep telefonu 10 haneli olmalı: 0538 274 19 05'),
        findsOneWidget,
      );
      expect(h.api.to('PATCH', mertPath), isEmpty);
      await tester.enterText(field('Cep telefonu'), '');
      await tester.pumpAndSettle();
      expect(find.text('Cep telefonunu girin.'), findsOneWidget);
      await tester.enterText(field('Cep telefonu'), '0532 418 77 05');
      await tester.tap(find.text('Kaydet'));
      await tester.pumpAndSettle();
      expect(find.text('Bu numara zaten kayıtlı.'), findsOneWidget);
      expect(find.text('Kişi bilgileri · Mert Demir'), findsOneWidget);
    });

    testWidgets('sahibin telefonu değişmez', (tester) async {
      await open(
        tester,
        detail: mertDetailJson(role: 'Owner', phone: phone),
      );
      await openInfo(tester);
      expect(tester.widget<TextField>(field('Cep telefonu')).enabled, isFalse);
      expect(
        find.text('İşletme sahibinin numarası buradan değişmez.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('prim: hizmet ve paket satışı ayrı kaydedilir', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', mertPath, mertDetailJson());
    expect(find.text('%22 · %10'), findsOneWidget);
    await tap(tester, find.text('%22 · %10'));
    expect(find.text('Prim · Mert Demir'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '25');
    await tester.enterText(find.byType(TextField).last, '12,5');
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    expect(patchBody(h)['serviceCommissionPercent'], 25);
    expect(patchBody(h)['saleCommissionPercent'], 12.5);
    expect(find.text('Prim kaydedildi'), findsOneWidget);
  });

  testWidgets('412: güncel kayıt yeniden okunur', (tester) async {
    final h = await open(tester);
    h.api.reply('PATCH', mertPath, {
      'code': 'precondition_failed',
    }, status: 412);
    await tap(tester, find.text('Online randevuya açık'));
    expect(
      find.text('Kayıt başka bir oturumda değişti. Tekrar deneyin.'),
      findsOneWidget,
    );
    expect(h.api.to('GET', mertPath), hasLength(2));
  });

  group('izin', () {
    testWidgets('tüm gün: uyarı iptali ve kalemleri saymaz; gövde', (
      tester,
    ) async {
      final h = await open(tester);
      h.api.reply('POST', timeOffPath, {
        'timeOff': (mertTimeOffJson()['items']! as List).first,
        'affectedAppointments': <Object?>[],
      }, status: 201);
      await tap(tester, find.text('İzin ekle'));
      expect(find.text('İzin ekle · Mert Demir'), findsOneWidget);
      expect(find.text("Bu aralıkta Mert'in 2 randevusu var"), findsOneWidget);
      final calendar = h.api.to('GET', '/api/v1/manage/calendar').last;
      expect(calendar.options.queryParameters['from'], '2026-11-25');
      h.pickers.dates.add('2026-11-27');
      await tester.tap(find.text('25 Kas 2026').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('İzni ekle'));
      await tester.pumpAndSettle();
      final body =
          h.api.to('POST', timeOffPath).single.body! as Map<String, Object?>;
      expect(body['type'], 'Leave');
      expect(body['isAllDay'], isTrue);
      expect(body['fromDate'], '2026-11-25');
      expect(body['toDate'], '2026-11-27');
      expect(find.text('İzin eklendi'), findsOneWidget);
    });

    testWidgets('saatli: yalnız örtüşen randevu; UTC aralığı', (tester) async {
      final h = await open(tester);
      h.api.reply('POST', timeOffPath, {
        'timeOff': (mertTimeOffJson()['items']! as List).first,
        'affectedAppointments': <Object?>[],
      }, status: 201);
      await tap(tester, find.text('İzin ekle'));
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byType(Switch),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('İzni ekle'));
      await tester.pumpAndSettle();
      expect(find.text('Başlangıç ve bitiş saatini girin.'), findsOneWidget);
      h.pickers.times.addAll(['13:00', '16:00']);
      await tester.tap(find.text('Seçin').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Seçin'));
      await tester.pumpAndSettle();
      expect(find.text("Bu aralıkta Mert'in 1 randevusu var"), findsOneWidget);
      await tester.tap(find.text('Eğitim'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('İzni ekle'));
      await tester.pumpAndSettle();
      final body =
          h.api.to('POST', timeOffPath).single.body! as Map<String, Object?>;
      expect(body['type'], 'Training');
      expect(body['isAllDay'], isFalse);
      expect(body['startUtc'], '2026-11-25T10:00:00.000Z');
      expect(body['endUtc'], '2026-11-25T13:00:00.000Z');
    });

    testWidgets('izni siler', (tester) async {
      final h = await open(tester);
      h.api.reply(
        'DELETE',
        '$timeOffPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5f01',
        null,
        status: 204,
      );
      await tap(tester, find.byTooltip('24–26 Aralık iznini sil'));
      expect(
        h.api.to('DELETE', '$timeOffPath/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5f01'),
        hasLength(1),
      );
      expect(find.text('İzin silindi'), findsOneWidget);
    });
  });

  testWidgets('saatler: işletme saatlerini kopyala, If-Match', (tester) async {
    final h = await open(tester);
    const hoursPath =
        '/api/v1/manage/branches/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01/'
        'working-hours';
    h.api
      ..reply('GET', hoursPath, weeklyHoursJson())
      ..reply(
        'PUT',
        '$mertPath/branches/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01/'
            'working-hours',
        weeklyHoursJson(),
      );
    await tap(tester, find.text('Saatleri düzenle'));
    expect(find.text('Mert Demir · Kadıköy'), findsOneWidget);
    await tester.tap(find.text('İşletme saatlerini kopyala'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    final put = h.api.requests.where((r) => r.options.method == 'PUT').single;
    expect(put.header('If-Match'), 'W/"h4"');
    final body = put.body! as Map<String, Object?>;
    expect(
      body['days'],
      (weeklyHoursJson()['days']! as List).map((d) {
        final day = d! as Map<String, Object?>;
        return {'dayOfWeek': day['dayOfWeek'], 'intervals': day['intervals']};
      }).toList(),
    );
    expect(find.text('Kaydedildi'), findsOneWidget);
  });

  testWidgets('hizmetler: seçim ve hizmete özel prim korunur', (tester) async {
    final h = await open(tester);
    h.api.reply('PUT', '$mertPath/services', mertDetailJson());
    await tap(tester, find.text('Hizmetleri düzenle'));
    expect(find.text('40 dk (özel)'), findsOneWidget);
    expect(find.text('+50 ₺'), findsOneWidget);
    expect(find.text('2 hizmet seçili'), findsOneWidget);
    await tap(tester, find.bySemanticsLabel('Boya'));
    expect(find.text('3 hizmet seçili'), findsOneWidget);
    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();
    final put = h.api.to('PUT', '$mertPath/services').single;
    expect(put.header('If-Match'), 'W/"s9"');
    final items = {
      for (final m
          in ((put.body! as Map<String, Object?>)['items']! as List)
              .cast<Map<String, Object?>>())
        m['serviceId']: m,
    };
    expect(items, hasLength(3));
    final fon = items['0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f8102']!;
    expect(fon['commissionPercentOverride'], 30);
    expect(fon['durationOverrideMinutes'], 40);
    expect(find.text('Hizmetler kaydedildi'), findsOneWidget);
  });
}
