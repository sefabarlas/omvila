import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_musteri/app/router.dart';
import 'package:omvila_musteri/features/notifications/data/firebase_push_service.dart';
import 'package:omvila_musteri/features/notifications/data/push_service.dart';

import '../helpers/booking_fixtures.dart';
import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/harness.dart';

// Kural: T-134 (6), sözleşme meRegisterDevice — FCM verisinden hedef
// (referenceType "Appointment" → RandevuDetay); Firebase açılamazsa jetonsuz
// push; jeton oturum ve izin varken açılışta ve yenilenince kaydedilir.
void main() {
  const token = 'fcm-token-0123456789abcdef';
  const appointmentId = '01936f0e-1d2c-7c4b-9a51-6f2b8c1d3e4f';

  group('pushTargetFromData', () {
    test('randevu bildirimi randevu detayını açar', () {
      final target = pushTargetFromData({
        'eventCode': 'appointment.reminder',
        'notificationId': '01936f0e-0000-7000-8000-000000000001',
        'referenceType': 'Appointment',
        'referenceId': appointmentId,
      });
      expect((target! as AppointmentTarget).appointmentId, appointmentId);
    });

    test('bekleme teklifi ve kayıtsız bildirim yalnız uygulamayı açar', () {
      expect(
        pushTargetFromData({
          'referenceType': 'WaitlistOffer',
          'referenceId': appointmentId,
        }),
        isNull,
      );
      expect(pushTargetFromData({'eventCode': 'x'}), isNull);
    });
  });

  group('createPushService', () {
    test('Firebase açılamazsa jetonsuz sahte push', () async {
      final push = await createPushService(
        initializeFirebase: () async =>
            throw FirebaseException(plugin: 'core', code: 'not-initialized'),
      );
      expect(push, isA<FakePushService>());
      expect(await push.token(), isNull);
    });

    test('Firebase açılırsa FCM katmanı', () async {
      final firebase = FakePush(pushToken: token);
      final push = await createPushService(
        initializeFirebase: () async {},
        firebase: () => firebase,
      );
      expect(push, same(firebase));
    });
  });

  Future<(TestDeps, ProviderContainer)> start(
    WidgetTester tester, {
    PushPermission permission = PushPermission.granted,
    bool signedIn = true,
  }) async {
    usePhone(tester);
    final deps = TestDeps(
      store: signedIn ? signedInStore() : null,
      push: FakePush(pushToken: token)..current = permission,
      appointments: FakeAppointmentsRepository(home: doluHome, detail: detay()),
    );
    final container = deps.container();
    addTearDown(container.dispose);
    await tester.pumpWidget(routedApp(container));
    await tester.pumpAndSettle();
    return (deps, container);
  }

  testWidgets('açılışta jeton kaydedilir, yenilenince yeniden', (tester) async {
    final (deps, _) = await start(tester);
    expect(deps.device.tokens, [token]);

    deps.push.refreshes.add('fcm-token-refreshed-0123456789');
    await tester.pumpAndSettle();
    expect(deps.device.tokens, [token, 'fcm-token-refreshed-0123456789']);
  });

  testWidgets('izin yoksa kayıt yapılmaz', (tester) async {
    final (denied, _) = await start(tester, permission: PushPermission.denied);
    expect(denied.device.tokens, isEmpty);
  });

  testWidgets('oturum yoksa kayıt yapılmaz', (tester) async {
    final (deps, _) = await start(tester, signedIn: false);
    expect(deps.device.tokens, isEmpty);
  });

  group('saklanan izin yanıtı', () {
    Future<String> path(
      WidgetTester tester, {
      required PushPermission permission,
      bool supported = true,
      bool skipped = false,
    }) async {
      usePhone(tester);
      final deps = TestDeps(
        store: signedInStore(skipped: skipped),
        push: FakePush(pushToken: token, supported: supported)
          ..current = permission,
        appointments: FakeAppointmentsRepository(
          home: doluHome,
          detail: detay(),
        ),
      );
      final container = deps.container();
      addTearDown(container.dispose);
      await tester.pumpWidget(routedApp(container));
      await tester.pumpAndSettle();
      return container.read(routerProvider).state.uri.path;
    }

    testWidgets('sistem izni hiç istenmediyse izin ekranı yeniden açılır', (
      tester,
    ) async {
      expect(
        await path(tester, permission: PushPermission.notDetermined),
        Routes.bildirimIzni,
      );
    });

    testWidgets('izin verildiyse veya reddedildiyse yeniden sorulmaz', (
      tester,
    ) async {
      expect(
        await path(tester, permission: PushPermission.granted),
        Routes.randevularim,
      );
      expect(
        await path(tester, permission: PushPermission.denied),
        Routes.randevularim,
      );
    });

    testWidgets('"Şimdi değil" denmişse ekran değil şerit kalır', (
      tester,
    ) async {
      expect(
        await path(
          tester,
          permission: PushPermission.notDetermined,
          skipped: true,
        ),
        Routes.randevularim,
      );
    });

    testWidgets('push altyapısı yoksa yeniden sorulmaz', (tester) async {
      expect(
        await path(
          tester,
          permission: PushPermission.notDetermined,
          supported: false,
        ),
        Routes.randevularim,
      );
    });
  });

  testWidgets('bildirime dokununca randevu detayı açılır', (tester) async {
    final (deps, container) = await start(tester);
    deps.push.opened.add(const AppointmentTarget(appointmentId));
    await tester.pumpAndSettle();
    expect(
      container.read(routerProvider).state.uri.path,
      Routes.randevu(appointmentId),
    );
  });
}
