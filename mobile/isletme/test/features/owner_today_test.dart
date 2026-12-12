import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/open_tab.dart';
import '../helpers/owner_fixtures.dart';

// Kural: dilim-10 Parça 3 (MainSahip): report.view ile Bugün'de sahip
// bentosu (ciro, onay, sıra, doluluk) ve "Dikkat isteyenler" (kapora
// bekleyen talep, gelmedi, tekrar zamanı); onay sayısı kapora
// bekleyenleri saymaz; Personel rolünde Genel bakış istenmez.
void main() {
  const overviewPath = '/api/v1/manage/overview';

  void owner(FakeApi api) => api
    ..reply('GET', overviewPath, ownerOverviewJson())
    ..reply('GET', '/api/v1/manage/approval-queue', approvalQueueJson())
    ..reply('GET', '/api/v1/manage/customers/rebook-due', rebookDueJson());

  testWidgets('sahip: bento ve dikkat isteyenler', (tester) async {
    await openTab(tester, 'Bugün', setup: owner);
    expect(find.text('9.840 ₺'), findsOneWidget);
    expect(find.text('16 randevu'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('ilki 1 sa 35 dk içinde iptal olur'), findsOneWidget);
    expect(find.text('~35 dk bekleme'), findsOneWidget);
    expect(find.text('%74'), findsOneWidget);
    expect(find.text('geçen hafta %68'), findsOneWidget);

    expect(find.text('Dikkat isteyenler'), findsOneWidget);
    expect(find.text('Gizem Arslan kapora bekliyor'), findsOneWidget);
    expect(
      find.text('14:30 · havale işaretlenmedi · 1 sa 20 dk kaldı'),
      findsOneWidget,
    );
    expect(find.text('Ece Koç gelmedi olarak işaretlendi'), findsOneWidget);
    expect(
      find.text('12:30 randevusu · 15 dk içinde check-in yapılmadı'),
      findsOneWidget,
    );
    expect(find.text('6 müşterinin tekrar zamanı geldi'), findsOneWidget);
    expect(
      find.text('Burcu Aydın, Seda Yıldız ve 4 kişi daha'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(
      find.text('6 müşterinin tekrar zamanı geldi'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('6 müşterinin tekrar zamanı geldi'));
    await tester.pumpAndSettle();
    expect(find.text('Burcu Aydın'), findsWidgets);
  });

  testWidgets('Personel: Genel bakış istenmez, personel bentosu', (
    tester,
  ) async {
    final h = await openTab(
      tester,
      'Bugün',
      session: staffSessionJson,
      setup: owner,
    );
    expect(h.api.to('GET', overviewPath), isEmpty);
    expect(find.text('Dikkat isteyenler'), findsNothing);
  });
}
