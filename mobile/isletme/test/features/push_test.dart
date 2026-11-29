import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/features/push/data/firebase_push_service.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: T-134 (6), sözleşme manageRegisterDevice — FCM verisinden hedef
// (referenceType "Appointment" → randevu detayı); Firebase açılamazsa
// jetonsuz push; jeton oturum ve izin varken açılışta ve yenilenince
// kaydedilir.
void main() {
  const devicesPath = '/api/v1/manage/devices';
  const token = 'fcm-token-0123456789abcdef';
  const appointmentId = '01936f0e-1d2c-7c4b-9a51-6f2b8c1d3e4f';

  group('pushTargetFromData', () {
    test('randevu bildirimi randevu detayını açar', () {
      final target = pushTargetFromData({
        'eventCode': 'staff.approval_needed',
        'notificationId': '01936f0e-0000-7000-8000-000000000001',
        'referenceType': 'Appointment',
        'referenceId': appointmentId,
      });
      expect(target, isA<AppointmentTarget>());
      expect((target! as AppointmentTarget).appointmentId, appointmentId);
    });

    test(
      'kaydı olmayan veya başka türdeki bildirim yalnız uygulamayı açar',
      () {
        expect(pushTargetFromData({'eventCode': 'owner.credits_low'}), isNull);
        expect(
          pushTargetFromData({
            'referenceType': 'WalkInTicket',
            'referenceId': appointmentId,
          }),
          isNull,
        );
        expect(
          pushTargetFromData({
            'referenceType': 'Appointment',
            'referenceId': '',
          }),
          isNull,
        );
      },
    );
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
      final firebase = FakePushService(pushToken: token);
      final push = await createPushService(
        initializeFirebase: () async {},
        firebase: () => firebase,
      );
      expect(push, same(firebase));
    });
  });

  group('cihaz kaydı', () {
    Harness signedIn({PushPermission permission = PushPermission.granted}) {
      final h = Harness()
        ..push = FakePushService(initial: permission, pushToken: token)
        ..signIn();
      h.api
        ..reply('GET', '/api/v1/manage/today', todayJson())
        ..reply(
          'POST',
          devicesPath,
          {
            'deviceId': '01936f0e-0000-7000-8000-0000000000d1',
            'platform': 'Android',
            'lastSeenUtc': '2026-11-25T09:10:00Z',
          },
        );
      return h;
    }

    testWidgets('açılışta jeton kaydedilir, yenilenince yeniden', (
      tester,
    ) async {
      final h = signedIn();
      await h.pumpApp(tester);
      final first = h.api.to('POST', devicesPath).single.body! as Map;
      expect(first['pushToken'], token);
      expect(first['platform'], 'Android');
      expect(first['appVersion'], isNotEmpty);

      h.push.simulateTokenRefresh('fcm-token-refreshed-0123456789');
      await tester.pumpAndSettle();
      final requests = h.api.to('POST', devicesPath);
      expect(requests, hasLength(2));
      expect(
        (requests.last.body! as Map)['pushToken'],
        'fcm-token-refreshed-0123456789',
      );
    });

    testWidgets('izin yoksa kayıt yapılmaz', (tester) async {
      final h = signedIn(permission: PushPermission.denied);
      await h.pumpApp(tester);
      expect(h.api.to('POST', devicesPath), isEmpty);
    });

    testWidgets('oturum yoksa kayıt yapılmaz', (tester) async {
      final h = Harness()
        ..push = FakePushService(
          initial: PushPermission.granted,
          pushToken: token,
        );
      await h.pumpApp(tester);
      expect(find.text('Kod gönder'), findsOneWidget);
      expect(h.api.to('POST', devicesPath), isEmpty);
    });

    testWidgets('kayıt hatası uygulamayı durdurmaz', (tester) async {
      final h = signedIn();
      h.api.reply('POST', devicesPath, {'code': 'try_again'}, status: 500);
      await h.pumpApp(tester);
      expect(h.api.to('POST', devicesPath), hasLength(1));
      expect(find.text('Gün akışı'), findsOneWidget);
    });
  });
}
