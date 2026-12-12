import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart';
import 'package:omvila_isletme/features/today/presentation/today_screen.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: design/tasarim-sistemleri/mobil/README.md § Hareket ("Sekmeler arası
// geçişte hareket yoktur"). iOS'ta varsayılan sayfa geçişi sağdan kaydırır ve
// yeni sekme eskisinin üstüne biner; sekme sayfaları geçişsiz olmalı.
void main() {
  testWidgets('iOS: sekme değişince eski sekme hemen kalkar', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      final h = Harness()..signIn();
      h.api.reply('GET', '/api/v1/manage/today', todayJson());
      await h.pumpApp(tester);
      expect(find.byType(TodayScreen), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(RegExp(r'^Takvim(,|$)')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));

      expect(find.byType(TodayScreen), findsNothing);
      expect(find.byType(CalendarScreen), findsOneWidget);
      await tester.pumpAndSettle();
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
}
