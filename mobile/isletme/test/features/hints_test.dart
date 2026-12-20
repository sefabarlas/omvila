import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: sözleşme manageMarkHintSeen ve ManageSession.user.seenHints (T-184;
// TakvimIpucu): ipucu görülmediyse gösterilir; ✕ hemen gizler ve sunucuya
// yazar; yazılamasa da bu oturumda gizli kalır; görüldüyse hiç gösterilmez.
void main() {
  const calendarPath = '/api/v1/manage/calendar';
  const hintPath = '/api/v1/manage/me/hints/CalendarSwipe';
  const hintTitle = 'Günler arasında geçin.';

  Future<Harness> openCalendar(
    WidgetTester tester, {
    required Map<String, Object?> session,
  }) async {
    final h = Harness()..signIn(session: session, showHints: true);
    h.api
      ..reply('GET', '/api/v1/manage/today', todayJson())
      ..reply('GET', calendarPath, calendarJson());
    await h.pumpApp(tester);
    await tester.tap(find.bySemanticsLabel('Takvim'));
    await tester.pumpAndSettle();
    return h;
  }

  Map<String, Object?> withSeen(List<String> hints) => {
    ...ownerSessionJson,
    'user': {
      ...(ownerSessionJson['user']! as Map<String, Object?>),
      'seenHints': hints,
    },
  };

  testWidgets('görülmediyse gösterilir, ✕ gizler ve sunucuya yazar', (
    tester,
  ) async {
    final h = await openCalendar(tester, session: ownerSessionJson);

    expect(find.textContaining(hintTitle), findsOneWidget);
    expect(
      find.textContaining('Takvimi sola kaydırınca sonraki güne'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('İpucunu kapat'));
    await tester.pumpAndSettle();

    expect(find.textContaining(hintTitle), findsNothing);
    expect(h.api.to('PUT', hintPath), hasLength(1));
  });

  testWidgets('sunucu yazamazsa da bu oturumda gizli kalır', (tester) async {
    final h = await openCalendar(tester, session: ownerSessionJson);
    h.api.reply('PUT', hintPath, const {'code': 'try_again'}, status: 503);

    await tester.tap(find.byTooltip('İpucunu kapat'));
    await tester.pumpAndSettle();

    expect(find.textContaining(hintTitle), findsNothing);
    expect(find.text(errorMessage('try_again')), findsNothing);
  });

  testWidgets('görüldüyse gösterilmez, diğerleri etkilenmez', (tester) async {
    final h = await openCalendar(
      tester,
      session: withSeen(['CalendarSwipe', 'Waitlist']),
    );

    expect(find.textContaining(hintTitle), findsNothing);
    expect(find.byTooltip('İpucunu kapat'), findsNothing);
    expect(h.api.to('PUT', hintPath), isEmpty);
  });
}
