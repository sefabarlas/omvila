import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/app_update/app_update_controller.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/auth/data/auth_tokens.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/features/suspension/data/suspension_repository.dart';
import 'package:omvila_isletme/shared/external_launcher.dart';
import 'package:omvila_isletme/shared/key_value_store.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// API adresi: `--dart-define=API_URL=http://10.0.2.2:4010` (Prism mock).
const apiUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:4010',
);

/// Salon paneli adresi (PanelGerekli): `--dart-define=PANEL_URL=…`; test
/// ortamında `https://salon.test.omvila.com.tr`.
const panelUrl = String.fromEnvironment(
  'PANEL_URL',
  defaultValue: 'https://salon.omvila.com.tr',
);

/// OMVILA'nın aydınlatma metni (Kayıt, Ayarlar › Yasal; Apple 5.1.1(i),
/// R4): `--dart-define=PRIVACY_NOTICE_URL=…` (mobil yayında
/// `scripts/mobil-dart-define.sh`). Yoksa Kayıt'ta metin bağlantısız
/// yazılır, Ayarlar'daki satır gizlenir. Testler ezer.
final privacyNoticeUrlProvider = Provider<Uri?>((ref) {
  const url = String.fromEnvironment('PRIVACY_NOTICE_URL');
  return url.isEmpty ? null : Uri.parse(url);
});

/// Kayıt ekranındaki kullanım koşulları (tanıtım sitesinde yayımlanan metin):
/// `--dart-define=TERMS_OF_USE_URL=…`; yoksa metin bağlantısız yazılır.
final termsOfUseUrlProvider = Provider<Uri?>((ref) {
  const url = String.fromEnvironment('TERMS_OF_USE_URL');
  return url.isEmpty ? null : Uri.parse(url);
});

/// Mobil istemci: yenileme jetonu gövdede döner.
const clientType = 'mobile';

/// Yürürlükteki OMVILA aydınlatma metni sürümü (sureler-ve-ayarlar.md
/// PrivacyNoticeVersion); kayıtta gönderilir, sunucu yürürlüktekiyle
/// karşılaştırır. Metin değişince birlikte güncellenir;
/// `scripts/check_legal_versions.py` eşleşmeyi denetler (T-156).
const privacyNoticeVersion = '2026-12-19';

/// "Şimdi" yalnız buradan (AGENTS.md § 5).
final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Kalıcı küçük değerler.
final keyValueStoreProvider = Provider<KeyValueStore>(
  (ref) => const SecureKeyValueStore(),
);

/// Push katmanı; `main` FCM ile ezer (Firebase yoksa ve testte sahte).
final pushServiceProvider = Provider<PushService>((ref) => FakePushService());

/// tel: ve sms: bağlantıları (testte sahte).
final externalLauncherProvider = Provider<ExternalLauncher>(
  (ref) => const PlatformExternalLauncher(),
);

/// Testte sahte HTTP bağdaştırıcısı; üretimde null (Dio varsayılanı).
final httpAdapterProvider = Provider<HttpClientAdapter?>((ref) => null);

/// Sürüm başlıkları ve 426 (T-183): eski sürümde GuncellemeZorunlu açılır.
final appVersionInterceptorProvider = Provider<AppVersionInterceptor>(
  (ref) => AppVersionInterceptor(
    version: ref.watch(installedVersionProvider),
    platform: ref.watch(appPlatformProvider),
    onUpgradeRequired: (problem) =>
        ref.read(appUpdateProvider.notifier).requireUpdate(problem),
  ),
);

/// Kimliksiz istemci: yalnız jeton yenileme (oturumlu istemciyle döngü
/// kurmamak için ayrı).
final _refreshApiProvider = Provider<OmvilaApi>(
  (ref) => createOmvilaApi(
    createOmvilaDio(
      baseUrl: apiUrl,
      httpClientAdapter: ref.watch(httpAdapterProvider),
      appVersion: ref.watch(appVersionInterceptorProvider),
    ),
  ),
);

/// Jetonlar ve yenileme.
final authTokensProvider = Provider<AuthTokens>(
  (ref) => AuthTokens(
    store: ref.watch(keyValueStoreProvider),
    refresher: (refreshToken) async {
      final response = await ref
          .read(_refreshApiProvider)
          .getManageAuthApi()
          .manageRefreshToken(
            xClientType: clientType,
            refreshRequest: RefreshRequest(refreshToken: refreshToken),
            extra: {skipAuthExtra: true},
          );
      return response.data!;
    },
  ),
);

/// Üretilmiş istemci (elle `http` çağrısı yok).
final apiProvider = Provider<OmvilaApi>((ref) {
  final dio = createOmvilaDio(
    baseUrl: apiUrl,
    session: ref.watch(authTokensProvider),
    httpClientAdapter: ref.watch(httpAdapterProvider),
    appVersion: ref.watch(appVersionInterceptorProvider),
  );
  dio.interceptors.add(
    BrandSuspendedInterceptor(
      onSuspended: () =>
          unawaited(ref.read(authControllerProvider.notifier).brandSuspended()),
    ),
  );
  return createOmvilaApi(dio);
});
