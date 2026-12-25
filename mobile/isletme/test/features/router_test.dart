import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/router.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';

import '../helpers/fixtures.dart';

// Kural: ürün kuralı 7 (giriş yalnız telefon + SMS), kodlama-flutter.md §
// Bildirimler (izin önce kendi ekranımızla), roller-yetkiler.md § Menü
// görünürlüğü ve teslim-notlari.md § Rol farkı (personel: Takvimim,
// Müşteriler, Kapıda sıra, Primim).
void main() {
  const asked = AsyncData(
    PushPromptState(
      asked: true,
      bannerDismissed: false,
      permission: PushPermission.granted,
    ),
  );
  const notAsked = AsyncData(
    PushPromptState(
      asked: false,
      bannerDismissed: false,
      permission: PushPermission.notDetermined,
    ),
  );
  final owner = AsyncData(session(ownerSessionJson));
  final staff = AsyncData(session(staffSessionJson));

  test('oturum okunurken açılış', () {
    expect(
      redirectFor(
        location: Routes.today,
        auth: const AsyncLoading(),
        prompt: asked,
      ),
      Routes.splash,
    );
    expect(
      redirectFor(
        location: Routes.splash,
        auth: AsyncError(Exception(), StackTrace.empty),
        prompt: asked,
      ),
      isNull,
    );
  });

  test('marka askıda: yalnız askı ve hesap silme açılır (dilim-13)', () {
    final suspended = AsyncData(
      session({
        ...ownerSessionJson,
        'suspension': {'suspendedUtc': '2026-11-20T11:10:00Z'},
      }),
    );
    String? go(String location, AsyncValue<ManageSession?> auth) =>
        redirectFor(location: location, auth: auth, prompt: asked);
    for (final location in [
      Routes.splash,
      Routes.loginCode,
      Routes.today,
      Routes.reports,
      Routes.appointment('1'),
    ]) {
      expect(go(location, suspended), Routes.suspended);
    }

    expect(go(Routes.suspended, suspended), isNull);
    expect(go(Routes.accountDeletion, suspended), isNull);
    expect(go(Routes.accountDeletionCode, suspended), isNull);
    expect(go(Routes.suspended, owner), Routes.today);
  });

  test('açılış hareketi bitmeden açılışta kalınır', () {
    expect(
      redirectFor(
        location: Routes.splash,
        auth: owner,
        prompt: asked,
        splashIntroDone: false,
      ),
      isNull,
    );
    expect(
      redirectFor(location: Routes.splash, auth: owner, prompt: asked),
      Routes.today,
    );
  });

  test('HesapSilindi oturum silinirken ve sonra açık kalır (R1)', () {
    for (final auth in [owner, const AsyncData<ManageSession?>(null)]) {
      expect(
        redirectFor(location: Routes.accountDeleted, auth: auth, prompt: asked),
        isNull,
      );
    }
  });

  test('oturum yoksa giriş; kod adımı serbest', () {
    expect(
      redirectFor(
        location: Routes.today,
        auth: const AsyncData(null),
        prompt: asked,
      ),
      Routes.login,
    );
    expect(
      redirectFor(
        location: Routes.loginCode,
        auth: const AsyncData(null),
        prompt: asked,
      ),
      isNull,
    );
  });

  test('girişten sonra izin ekranı bir kez, sonra Bugün', () {
    expect(
      redirectFor(location: Routes.loginCode, auth: owner, prompt: notAsked),
      Routes.notificationPermission,
    );
    expect(
      redirectFor(location: Routes.splash, auth: owner, prompt: asked),
      Routes.today,
    );
    expect(
      redirectFor(location: Routes.today, auth: owner, prompt: asked),
      isNull,
    );
  });

  test('yetkisiz sekme Bugün’e döner; derin bağlantı serbest', () {
    expect(
      redirectFor(location: Routes.notifications, auth: staff, prompt: asked),
      Routes.today,
    );
    expect(
      redirectFor(location: Routes.walkIns, auth: owner, prompt: asked),
      isNull,
    );
    expect(
      redirectFor(
        location: Routes.appointment(pendingId),
        auth: staff,
        prompt: asked,
      ),
      isNull,
    );
  });

  test('sekmeler rol ve izne göre', () {
    expect(tabsFor(session(ownerSessionJson)).map((t) => t.label), [
      'Bugün',
      'Takvim',
      'Müşteriler',
      'Bildirimler',
      'Menü',
    ]);
    expect(tabsFor(session(staffSessionJson)).map((t) => t.label), [
      'Bugün',
      'Takvimim',
      'Müşteriler',
      'Kapıda sıra',
      'Menü',
    ]);
  });

  test('yeni randevu yalnız appointment.create izniyle', () {
    final readOnlyStaff = AsyncData(
      session({
        ...staffSessionJson,
        'permissions': ['calendar.view', 'customer.view'],
      }),
    );
    expect(
      redirectFor(
        location: Routes.newAppointment,
        auth: readOnlyStaff,
        prompt: asked,
      ),
      Routes.today,
    );
    expect(
      redirectFor(location: Routes.newAppointment, auth: owner, prompt: asked),
      isNull,
    );
    expect(
      redirectFor(
        location: Routes.reschedule(pendingId),
        auth: staff,
        prompt: asked,
      ),
      isNull,
    );
  });
}
