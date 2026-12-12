import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';
import '../helpers/screen_fixtures.dart';

// Kural: dilim-10 KK2 (marka Onboarding iken Bugün'de kurulum kartı; adımlar
// manageGetOnboarding'den, tamamlanma kuralları Dilim 1'deki gibi; "Sonra
// yaparım" kartı bu cihazda erteler), roller-yetkiler.md (kurulum yalnız
// settings.manage izniyle).
void main() {
  const onboardingPath = '/api/v1/manage/onboarding';
  const todayPath = '/api/v1/manage/today';

  Map<String, Object?> onboardingSession({String status = 'Onboarding'}) => {
    ...ownerSessionJson,
    'brand': {
      ...ownerSessionJson['brand']! as Map<String, Object?>,
      'status': status,
    },
    'subscription': {'status': 'Trialing', 'trialEndsOn': '2026-12-09'},
  };

  Map<String, Object?> checklist({int done = 1}) => {
    'completedCount': done,
    'totalCount': 5,
    'steps': [
      for (final (i, key) in const [
        'BusinessCreated',
        'WorkingHours',
        'Services',
        'Staff',
        'ShareBookingLink',
      ].indexed)
        {'key': key, 'done': i < done},
    ],
  };

  Harness open({Map<String, Object?>? session, int done = 1}) {
    final h = Harness()..signIn(session: session ?? onboardingSession());
    h.api
      ..reply('GET', onboardingPath, checklist(done: done))
      ..reply('GET', '/api/v1/manage/brand', brandJson())
      ..reply('GET', '/api/v1/manage/brand/booking-page', bookingPageJson)
      ..reply('GET', todayPath, todayJson());
    return h;
  }

  testWidgets('kurulumdaki işletmede Bugün kurulum kartını gösterir', (
    tester,
  ) async {
    final h = open();
    await h.pumpApp(tester);

    expect(find.text('Hoş geldiniz'), findsOneWidget);
    expect(find.text('Kuaför Defne · deneme 14 gün'), findsOneWidget);
    expect(find.text('İLK RANDEVUNUZA 4 ADIM'), findsOneWidget);
    expect(find.text('1 / 5'), findsOneWidget);
    expect(find.text('Çalışma saatlerinizi girin'), findsOneWidget);
    expect(find.text('Kadıköy · 2 dk'), findsOneWidget);
    expect(find.text('Kuaför için hazır liste önerdik · 5 dk'), findsOneWidget);
    expect(find.text('Ekibinizi ekleyin'), findsOneWidget);
    expect(find.text('omvila.com/kuafor-defne'), findsOneWidget);
    expect(find.text('Derya Şahin'), findsNothing);
    expect(h.api.to('GET', todayPath), isEmpty);
  });

  testWidgets('"Sonra yaparım" kartı erteler, Bugün açılır', (tester) async {
    final h = open();
    await h.pumpApp(tester);
    await tester.ensureVisible(find.text('Sonra yaparım'));
    await tester.tap(find.text('Sonra yaparım'));
    await tester.pumpAndSettle();

    expect(find.text('Hoş geldiniz'), findsNothing);
    expect(find.text('Derya Şahin'), findsOneWidget);
    expect(
      h.store.values['kurulum.ertelendi.0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f0002'],
      '1',
    );
  });

  testWidgets('ertelenmişse kart çıkmaz', (tester) async {
    final h = open();
    h.store.values['kurulum.ertelendi.0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f0002'] =
        '1';
    await h.pumpApp(tester);
    expect(find.text('Hoş geldiniz'), findsNothing);
    expect(find.text('Derya Şahin'), findsOneWidget);
  });

  testWidgets('bütün adımlar bittiyse kart çıkmaz', (tester) async {
    final h = open(done: 5);
    await h.pumpApp(tester);
    expect(find.text('Hoş geldiniz'), findsNothing);
    expect(find.text('Derya Şahin'), findsOneWidget);
  });

  testWidgets('etkin işletmede kurulum okunmaz', (tester) async {
    final h = open(session: ownerSessionJson);
    await h.pumpApp(tester);
    expect(find.text('Hoş geldiniz'), findsNothing);
    expect(h.api.to('GET', onboardingPath), isEmpty);
  });

  testWidgets('personel kurulum kartını görmez', (tester) async {
    final h = open(
      session: {...staffSessionJson, 'brand': onboardingSession()['brand']},
    );
    await h.pumpApp(tester);
    expect(find.text('Hoş geldiniz'), findsNothing);
    expect(h.api.to('GET', onboardingPath), isEmpty);
  });

  testWidgets('çalışma saatleri adımı Çalışma saatleri ekranını açar', (
    tester,
  ) async {
    const branch =
        '/api/v1/manage/branches/0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01';
    final h = open();
    h.api
      ..reply('GET', branch, branchJson())
      ..reply('GET', '$branch/working-hours', weeklyHoursJson())
      ..reply('GET', '$branch/overrides', {'items': <Object?>[]});
    await h.pumpApp(tester);
    await tester.tap(find.text('Çalışma saatlerinizi girin'));
    await tester.pumpAndSettle();
    expect(find.text('Kadıköy · İstanbul (UTC+3)'), findsOneWidget);
  });

  testWidgets('hizmetler adımı boş Hizmetler ekranını açar', (tester) async {
    final h = open(done: 2);
    h.api
      ..reply('GET', '/api/v1/manage/services', {'items': <Object?>[]})
      ..reply('GET', '/api/v1/manage/service-categories', {
        'items': <Object?>[],
      });
    await h.pumpApp(tester);
    await tester.tap(find.text('Kuaför için hazır liste önerdik · 5 dk'));
    await tester.pumpAndSettle();
    expect(find.text('Henüz hizmet yok'), findsOneWidget);
  });

  testWidgets('ekip adımı Personel ekranını açar; tek başıma çalışıyorum', (
    tester,
  ) async {
    final h = open(done: 3);
    h.api
      ..reply('GET', '/api/v1/manage/staff', teamJson(onlyOwner: true))
      ..reply('POST', '/api/v1/manage/onboarding/events', null, status: 204);
    await h.pumpApp(tester);
    await tester.tap(find.text('Her personel kendi telefonuyla girer'));
    await tester.pumpAndSettle();
    expect(find.text('1 kişi · Kadıköy'), findsOneWidget);
    await tester.tap(find.text('Tek başıma çalışıyorum'));
    await tester.pumpAndSettle();
    final event = h.api.to('POST', '/api/v1/manage/onboarding/events').single;
    expect(event.body, {'event': 'SoloConfirmed'});
    expect(find.text('Kurulumda ekip adımı tamamlandı'), findsOneWidget);
  });
}
