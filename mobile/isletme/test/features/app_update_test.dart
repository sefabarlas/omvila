import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';

import '../helpers/fake_api.dart';
import '../helpers/fixtures.dart';

// Kural: T-182 (GuncellemeZorunlu, MainGuncellemeVar; api-kurallari.md §
// Mobil sürüm denetimi). En düşüğün altı tam ekran, önerilenin altı Bugün'de
// kapatılabilir şerit; denetim yapılamazsa engel yok.
void main() {
  const todayPath = '/api/v1/manage/today';
  const policyPath = '/api/v1/public/app-version-policies/Business/Android';
  const storeUrl =
      'https://play.google.com/store/apps/details?id=com.omvila.isletme';

  Map<String, Object?> policy(String min, String rec) => {
    'app': 'Business',
    'platform': 'Android',
    'minimumVersion': min,
    'recommendedVersion': rec,
    'storeUrl': storeUrl,
  };

  Harness android() => Harness()
    ..appPlatform = DevicePlatform.android
    ..installedVersion = '1.0.0'
    ..signIn();

  testWidgets('en düşüğün altı: tam ekran, mağaza ve salon paneli', (
    tester,
  ) async {
    final h = android();
    h.api
      ..reply('GET', policyPath, policy('1.1.0', '1.1.0'))
      ..reply('GET', todayPath, todayJson());
    await h.pumpApp(tester);

    expect(find.text('Uygulamayı güncelleyin'), findsOneWidget);
    expect(
      find.text('Yüklü sürüm 1.0.0 · Gereken en az 1.1.0'),
      findsOneWidget,
    );
    await tester.tap(find.text("Google Play'de güncelle"));
    await tester.tap(find.text('Salon panelini aç'));
    expect(h.launcher.opened.map((u) => u.host), [
      'play.google.com',
      'salon.omvila.com.tr',
    ]);
  });

  testWidgets('istekler sürüm başlıklarını taşır', (tester) async {
    final h = android();
    h.api
      ..reply('GET', policyPath, policy('1.0.0', '1.0.0'))
      ..reply('GET', todayPath, todayJson());
    await h.pumpApp(tester);

    final today = h.api.to('GET', todayPath).first.options.headers;
    expect(today['X-App-Version'], '1.0.0');
    expect(today['X-App-Platform'], 'Android');
    expect(find.text('Yeni sürüm hazır. '), findsNothing);
  });

  testWidgets('önerilenin altı: şerit, kapatınca bu sürümde gizli', (
    tester,
  ) async {
    final h = android();
    h.api
      ..reply('GET', policyPath, policy('1.0.0', '1.2.0'))
      ..reply('GET', todayPath, todayJson());
    await h.pumpApp(tester);

    expect(
      find.textContaining('Gün sonunda güncelleyebilirsiniz.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Güncelle'));
    expect(h.launcher.opened.single.toString(), storeUrl);

    await tester.tap(find.byTooltip('Şeridi kapat'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Gün sonunda'), findsNothing);
    expect(h.store.values['app_update_dismissed_version'], '1.2.0');
  });

  testWidgets('426 app_update_required tam ekranı açar', (tester) async {
    final h = android();
    h.api
      ..reply('GET', policyPath, null, status: 503)
      ..reply('GET', todayPath, {
        'code': 'app_update_required',
        'meta': {'minimumVersion': '1.3.0', 'storeUrl': storeUrl},
      }, status: 426);
    await h.pumpApp(tester);

    expect(
      find.text('Yüklü sürüm 1.0.0 · Gereken en az 1.3.0'),
      findsOneWidget,
    );
  });

  testWidgets('kural okunamazsa engel yok', (tester) async {
    final h = android();
    h.api
      ..reply('GET', policyPath, null, status: 503)
      ..reply('GET', todayPath, todayJson());
    await h.pumpApp(tester);

    expect(find.text('Uygulamayı güncelleyin'), findsNothing);
  });
}
