import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';
import 'loyalty_test.dart' show tap;

// Kural: dilim-10 Parça 3 (PersonelYetkileri, BildirimAyarlariMarka),
// S-07, T-162: ek yetkiler settings.roles ile, iki anahtar birlikte gider;
// müşteri bildirimleri settings.manage ile, hatırlatmalar tam liste ve en
// fazla 3; şablonlar gönderilmez (metin panelde düzenlenir).
void main() {
  const permissionsPath = '/api/v1/manage/brand/staff-permissions';
  const notificationsPath = '/api/v1/manage/brand/notification-settings';

  Future<Harness> open(WidgetTester tester, String row) async {
    final h = await openTab(
      tester,
      'Menü',
      setup: (api) => api
        ..reply('GET', '/api/v1/manage/me/commission-summary', {
          'code': 'not_found',
        }, status: 404)
        ..reply('GET', permissionsPath, staffPermissionsJson())
        ..reply('GET', notificationsPath, notificationSettingsJson()),
    );
    await tap(tester, find.text(row));
    return h;
  }

  Map<String, Object?> body(Harness h, String path) =>
      h.api.to('PUT', path).single.body! as Map<String, Object?>;

  testWidgets('Personel rolünde satırlar yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Personel yetkileri'), findsNothing);
    expect(find.text('Müşteri bildirimleri'), findsNothing);
  });

  testWidgets('ek yetkiler: iki anahtar birlikte gider', (tester) async {
    final h = await open(tester, 'Personel yetkileri');
    h.api.reply('PUT', permissionsPath, staffPermissionsJson());
    await tester.tap(find.text('Personel kendi randevusunu iptal edebilir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    expect(h.api.to('PUT', permissionsPath).single.header('If-Match'), 'W/"3"');
    expect(body(h, permissionsPath), {
      'staffCanCancelOwnAppointments': true,
      'staffCanMarkDeposit': true,
    });
    expect(find.text('Değişiklikler kaydedildi'), findsOneWidget);
  });

  testWidgets('müşteri bildirimleri: hatırlatma ekle, kaldır, kaydet', (
    tester,
  ) async {
    final h = await open(tester, 'Müşteri bildirimleri');
    h.api.reply('PUT', notificationsPath, notificationSettingsJson());
    expect(find.text('1 gün önce'), findsOneWidget);
    // SMS kapalı: davet yalnız bildirimle gider (T-177 (b)).
    expect(
      find.text(
        'Randevu tamamlandığında OMVILA uygulaması olan müşteriye bildirim '
        'olarak gider.',
      ),
      findsOneWidget,
    );
    expect(find.text('Sizin metniniz'), findsOneWidget);
    expect(find.text('Sistem şablonu'), findsNWidgets(2));
    await tester.tap(find.byTooltip('2 saat önce hatırlatmasını kaldır'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3 gün önce'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ekle'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('30 dk önce'));
    await tester.pumpAndSettle();
    // En fazla 3 hatırlatma: "Ekle" kalmaz.
    expect(find.text('Ekle'), findsNothing);
    await tap(tester, find.text('Haftalık özet e-postası'));
    await tester.tap(find.text('Değişiklikleri kaydet'));
    await tester.pumpAndSettle();
    expect(
      h.api.to('PUT', notificationsPath).single.header('If-Match'),
      'W/"9"',
    );
    final sent = body(h, notificationsPath);
    expect((sent['reminderOffsetsMinutes']! as List).toSet(), {4320, 1440, 30});
    expect(sent['reviewInviteEnabled'], isTrue);
    expect(sent['weeklySummaryEmailEnabled'], isFalse);
    expect(sent.containsKey('templates'), isFalse);
  });
}
