import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

import '../helpers/fakes.dart';
import '../helpers/fixtures.dart';
import '../helpers/harness.dart';

// Kural: T-182 (GuncellemeZorunlu, MainGuncellemeVar; api-kurallari.md §
// Mobil sürüm denetimi). En düşüğün altı tam ekran, önerilenin altı
// Randevularım'da kapatılabilir şerit; denetim yapılamazsa engel yok.
void main() {
  const storeUrl = 'https://apps.apple.com/tr/search?term=OMVILA';

  AppVersionPolicy policy(String min, String rec) => AppVersionPolicy(
    app: MobileApp.customer,
    platform: DevicePlatform.iOS,
    minimumVersion: min,
    recommendedVersion: rec,
    storeUrl: storeUrl,
  );

  Future<(TestDeps, ProviderContainer)> start(
    WidgetTester tester,
    AppVersionPolicy? rule,
  ) async {
    usePhone(tester);
    final deps =
        TestDeps(
            store: signedInStore(),
            appointments: FakeAppointmentsRepository(home: doluHome),
          )
          ..appPlatform = DevicePlatform.iOS
          ..appVersionPolicy = rule;
    final container = deps.container();
    addTearDown(container.dispose);
    await tester.pumpWidget(routedApp(container));
    await tester.pumpAndSettle();
    return (deps, container);
  }

  testWidgets('en düşüğün altı: tam ekran ve mağaza', (tester) async {
    final (deps, _) = await start(tester, policy('1.1.0', '1.1.0'));

    expect(find.text('Uygulamayı güncelleyin'), findsOneWidget);
    expect(find.text('Salon panelini aç'), findsNothing);
    expect(
      find.text('Yüklü sürüm 1.0.0 · Gereken en az 1.1.0'),
      findsOneWidget,
    );
    await tester.tap(find.text("App Store'da güncelle"));
    expect(deps.external.urls.single.toString(), storeUrl);
  });

  testWidgets('önerilenin altı: şerit, kapatınca bu sürümde gizli', (
    tester,
  ) async {
    final (deps, _) = await start(tester, policy('1.0.0', '1.2.0'));

    expect(
      find.textContaining('Mağazadan güncelleyebilirsiniz.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Şeridi kapat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Mağazadan'), findsNothing);
    expect(await deps.store.read('app_update_dismissed_version'), '1.2.0');
  });

  testWidgets('kural okunamazsa engel yok', (tester) async {
    await start(tester, null);

    expect(find.text('Uygulamayı güncelleyin'), findsNothing);
    expect(find.text('Randevularım'), findsWidgets);
  });

  testWidgets('426 app_update_required tam ekranı açar', (tester) async {
    final (_, container) = await start(tester, null);

    container.read(appVersionInterceptorProvider).onUpgradeRequired!(
      const ApiProblem(
        status: 426,
        code: 'app_update_required',
        meta: {'minimumVersion': '1.3.0', 'storeUrl': storeUrl},
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Yüklü sürüm 1.0.0 · Gereken en az 1.3.0'),
      findsOneWidget,
    );
  });

  test('istek başlıkları', () {
    final deps = TestDeps()..appPlatform = DevicePlatform.android;
    final container = deps.container();
    addTearDown(container.dispose);
    final interceptor = container.read(appVersionInterceptorProvider);
    expect(interceptor.version, '1.0.0');
    expect(interceptor.platform, DevicePlatform.android);
  });
}
