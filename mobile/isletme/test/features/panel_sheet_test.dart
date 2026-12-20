import 'package:flutter_test/flutter_test.dart';

import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import 'loyalty_test.dart' show tap;

// Kural: ManageSession.googleCalendarEnabled (K7, T-181): takvim sağlayıcısı
// kapalıyken (canlıda açılışta) "Salon panelinden yapılır" listesinde
// "Google Takvim bağlantısı" satırı yok; alan yoksa (eski sunucu) satır var.
void main() {
  Future<void> openPanelSheet(
    WidgetTester tester,
    Map<String, Object?> session,
  ) async {
    await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) => api.reply('GET', '/api/v1/manage/me/commission-summary', {
        'code': 'not_found',
      }, status: 404),
    );
    await tap(tester, find.text('Salon paneli'));
    expect(find.text('Salon panelinden yapılır'), findsOneWidget);
  }

  testWidgets('sağlayıcı kapalı: Google Takvim satırı yok', (tester) async {
    await openPanelSheet(tester, {
      ...ownerSessionJson,
      'googleCalendarEnabled': false,
    });
    expect(find.text('Google Takvim bağlantısı'), findsNothing);
    expect(find.text('Müşteri birleştirme'), findsOneWidget);
    // Şube ekleme uygulamada (#492).
    expect(find.text('Şube ekleme'), findsNothing);
  });

  testWidgets('sağlayıcı açık: satır var', (tester) async {
    await openPanelSheet(tester, {
      ...ownerSessionJson,
      'googleCalendarEnabled': true,
    });
    expect(find.text('Google Takvim bağlantısı'), findsOneWidget);
  });

  testWidgets('alan yoksa (eski sunucu) satır var', (tester) async {
    await openPanelSheet(tester, ownerSessionJson);
    expect(find.text('Google Takvim bağlantısı'), findsOneWidget);
  });
}
