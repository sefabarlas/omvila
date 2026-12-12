import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/reviews/data/review_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/appointment_fixtures.dart';
import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/review_fixtures.dart';
import 'today_screen_test.dart' show tapCentered;

// Kural: dilim-05 (değerlendirmeler), dilim-10 (Degerlendirmeler,
// DegerlendirmeYanit): review.view ile Menü satırı, review.reply ile
// "Yanıtla"; süzgeç sunucuya gider; yaş ve meta panelle aynı; yanıt
// 2–1000 karakter, müşteriye bildirim gitmez.
void main() {
  const listPath = '/api/v1/manage/reviews';

  Map<String, Object?> without(String permission) => {
    ...ownerSessionJson,
    'permissions': [
      for (final p in ownerSessionJson['permissions']! as List<Object?>)
        if (p != permission) p,
    ],
  };

  Future<Harness> open(
    WidgetTester tester, {
    Map<String, Object?>? page,
    Map<String, Object?>? session,
    void Function(FakeApi api)? setup,
  }) async {
    final h = await openTab(
      tester,
      'Menü',
      session: session,
      setup: (api) {
        api
          ..reply('GET', '/api/v1/manage/me/commission-summary', {
            'code': 'not_found',
          }, status: 404)
          ..reply('GET', listPath, page ?? reviewPageJson());
        setup?.call(api);
      },
    );
    await tester.scrollUntilVisible(
      find.text('Değerlendirmeler'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tapCentered(tester, find.text('Değerlendirmeler'));
    await tester.pumpAndSettle();
    return h;
  }

  test('puan ve yaş', () {
    expect(formatRating(4.84), '4,8');
    expect(formatRating(null), '—');
    final created = DateTime.utc(2026, 11, 22, 10);
    expect(reviewAge(created, '2026-11-22', 'Europe/Istanbul'), 'bugün');
    expect(reviewAge(created, '2026-11-25', 'Europe/Istanbul'), '3 gün önce');
    expect(reviewAge(created, '2026-12-06', 'Europe/Istanbul'), '2 hafta önce');
    expect(reviewAge(created, '2027-01-20', 'Europe/Istanbul'), '22 Kasım');
  });

  testWidgets('personelde satır yok', (tester) async {
    await openTab(tester, 'Menü', session: staffSessionJson);
    expect(find.text('Değerlendirmeler'), findsNothing);
  });

  testWidgets('liste: özet, kartlar, süzgeç sunucuya gider', (tester) async {
    final h = await open(tester);
    final first = h.api.to('GET', listPath).single.options.queryParameters;
    expect(first['branchId'], branchId);
    expect(first['filter'], 'AwaitingReply');
    expect(find.text('Kadıköy · 214 değerlendirme'), findsOneWidget);
    expect(find.text('4,8'), findsOneWidget);
    expect(find.text('Kaş ve kirpik · Zeynep · 3 gün önce'), findsOneWidget);
    expect(find.text('Keratin · Can · dün'), findsOneWidget);
    expect(find.text('Yorum yazılmadı, yalnızca puan.'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Semantics && w.properties.label == '5 üzerinden 3 yıldız',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Tümü'));
    await tester.pumpAndSettle();
    expect(
      h.api.to('GET', listPath).last.options.queryParameters['filter'],
      'All',
    );
  });

  testWidgets('yanıtlanmış kartta yanıt bloğu, Yanıtla yok', (tester) async {
    await open(
      tester,
      page: reviewPageJson(
        items: [
          reviewJson(
            reply: {
              'text': 'Teşekkür ederiz, tekrar bekleriz.',
              'repliedUtc': '2026-11-23T08:00:00Z',
              'repliedByName': 'Defne Kaya',
            },
          ),
        ],
      ),
    );
    expect(find.text('Yanıtınız · Defne Kaya'), findsOneWidget);
    expect(find.text('Yanıtla'), findsNothing);
  });

  testWidgets('review.reply yoksa Yanıtla yok', (tester) async {
    await open(tester, session: without('review.reply'));
    expect(find.text('Yanıtla'), findsNothing);
  });

  testWidgets('boş: Henüz değerlendirme yok', (tester) async {
    await open(tester, page: reviewPageJson(items: const [], total: 0));
    expect(find.text('Henüz değerlendirme yok'), findsOneWidget);
  });

  testWidgets('Yanıtla: metin gönderilir, liste tazelenir', (tester) async {
    final h = await open(
      tester,
      setup: (api) =>
          api.reply('POST', '$listPath/$eceReviewId/reply', reviewJson()),
    );
    await tester.tap(find.text('Yanıtla').first);
    await tester.pumpAndSettle();
    final send = find.widgetWithText(OmvilaButon, 'Yanıtı gönder');
    expect(tester.widget<OmvilaButon>(send).onPressed, isNull);
    await tester.enterText(
      find.byType(TextField),
      '  Beklettiğimiz için özür dileriz.  ',
    );
    await tester.pump();
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(h.api.to('POST', '$listPath/$eceReviewId/reply').single.body, {
      'text': 'Beklettiğimiz için özür dileriz.',
    });
    expect(find.text('Yanıtınız yayımlandı.'), findsOneWidget);
    expect(h.api.to('GET', listPath), hasLength(2));
  });
}
