// Zorunlu ve önerilen güncelleme (T-183): kural açılışta ve uygulama öne
// gelince okunur, `426 app_update_required` yanıtı ekranı hemen açar.
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/shared/key_value_store.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Yüklü sürüm (`APP_VERSION`); testler ezer.
final installedVersionProvider = Provider<String>((_) => installedAppVersion);

/// `X-App-Platform`; iOS ve Android dışında null (başlık ve denetim yok).
final appPlatformProvider = Provider<DevicePlatform?>(
  (_) => devicePlatformOf(defaultTargetPlatform),
);

/// Kuralı okur (üretilmiş istemci); platform yoksa null. Testler ezer.
final appVersionPolicyFetcherProvider =
    Provider<Future<AppVersionPolicy?> Function()>((ref) {
      final platform = ref.watch(appPlatformProvider);
      return () async {
        if (platform == null) {
          return null;
        }

        final response = await ref
            .read(omvilaApiProvider)
            .getPublicAppApi()
            .publicGetAppVersionPolicy(
              app: MobileApp.customer,
              platform: platform,
            );
        return response.data;
      };
    });

/// Sürüm durumu.
final appUpdateProvider = NotifierProvider<AppUpdateController, AppUpdateState>(
  AppUpdateController.new,
);

/// [AppUpdateGate]'i Riverpod'a bağlar.
class AppUpdateController extends Notifier<AppUpdateState> {
  late AppUpdateGate _gate;

  @override
  AppUpdateState build() {
    _gate = AppUpdateGate(
      installed: ref.watch(installedVersionProvider),
      fetch: ref.watch(appVersionPolicyFetcherProvider),
      dismissed: _DismissedStore(ref.watch(keyValueStoreProvider)),
    )..addListener(() => state = _gate.state);
    ref.onDispose(_gate.dispose);
    return _gate.state;
  }

  /// Kuralı okur; başarısızsa durum değişmez.
  Future<void> check() => _gate.check();

  /// 426 yanıtı.
  void requireUpdate(ApiProblem problem) => _gate.requireUpdate(problem);

  /// Şeridi bu sürüm için kapatır.
  Future<void> dismissBanner() => _gate.dismissBanner();
}

class _DismissedStore implements DismissedUpdateStore {
  const new(this.store);

  final KeyValueStore store;

  static const _key = 'app_update_dismissed_version';

  @override
  Future<String?> read() => store.read(_key);

  @override
  Future<void> write(String version) => store.write(_key, version);
}
