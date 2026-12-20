// Zorunlu ve önerilen uygulama güncellemesi (T-182; api-kurallari.md § Mobil
// sürüm denetimi). Sunucu uygulama ve platform başına en düşük ve önerilen
// sürümü verir (publicGetAppVersionPolicy); en düşüğün altı tam ekran
// GuncellemeZorunlu, önerilenin altı kapatılabilir şerit. Denetim
// yapılamazsa (bağlantı yok, sunucu hatası) uygulama engellenmez.
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/api/api_problem.dart';

/// Yüklü sürüm: `--dart-define=APP_VERSION=1.2.0`
/// (`scripts/mobil-dart-define.sh`); verilmezse geliştirme derlemesi 0.1.0.
const installedAppVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '0.1.0',
);

/// `MAJOR.MINOR.PATCH`, her parça 0–9999; sunucudaki `AppVersion` ile aynı
/// kural. Karşılaştırma sayısaldır (1.10.0 > 1.9.0).
@immutable
final class AppVersionNumber implements Comparable<AppVersionNumber> {
  /// Parçalardan.
  const new(this.major, this.minor, this.patch);

  /// Ana sürüm.
  final int major;

  /// Ara sürüm.
  final int minor;

  /// Yama.
  final int patch;

  static final _pattern = RegExp(
    r'^(0|[1-9]\d{0,3})\.(0|[1-9]\d{0,3})\.(0|[1-9]\d{0,3})$',
  );

  /// Biçimsizse null. Yüklü sürümdeki `+yapı` eki atılır.
  static AppVersionNumber? tryParse(String? text) {
    if (text == null) {
      return null;
    }

    final plus = text.indexOf('+');
    final match = _pattern.firstMatch(
      plus < 0 ? text : text.substring(0, plus),
    );
    if (match == null) {
      return null;
    }

    return AppVersionNumber(
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
  }

  @override
  int compareTo(AppVersionNumber other) => major != other.major
      ? major.compareTo(other.major)
      : minor != other.minor
      ? minor.compareTo(other.minor)
      : patch.compareTo(other.patch);

  /// Daha eski mi.
  bool operator <(AppVersionNumber other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) =>
      other is AppVersionNumber && compareTo(other) == 0;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}

/// Güncelleme gereği.
enum UpdateNeed {
  /// Güncel veya bilinmiyor.
  none,

  /// Önerilenin altı: şerit.
  recommended,

  /// En düşüğün altı: tam ekran.
  required,
}

/// Yüklü sürümün kurala göre gereği. Biçimsiz değer (geliştirme derlemesi,
/// bozuk kural) hiçbir zaman engellemez.
UpdateNeed updateNeedFor({
  required String installed,
  required String minimum,
  required String recommended,
}) {
  final current = AppVersionNumber.tryParse(installed);
  if (current == null) {
    return UpdateNeed.none;
  }

  final min = AppVersionNumber.tryParse(minimum);
  if (min != null && current < min) {
    return UpdateNeed.required;
  }

  final rec = AppVersionNumber.tryParse(recommended);
  return rec != null && current < rec
      ? UpdateNeed.recommended
      : UpdateNeed.none;
}

/// `X-App-Platform` değeri (`DevicePlatform`); iOS ve Android dışında null
/// (testte ve masaüstünde başlık gönderilmez).
DevicePlatform? devicePlatformOf(TargetPlatform platform) => switch (platform) {
  TargetPlatform.iOS => DevicePlatform.iOS,
  TargetPlatform.android => DevicePlatform.android,
  _ => null,
};

/// Mağaza butonunun metni.
String storeUpdateLabel(DevicePlatform? platform) =>
    platform == DevicePlatform.android
    ? "Google Play'de güncelle"
    : "App Store'da güncelle";

/// Sürüm durumu.
@immutable
final class AppUpdateState {
  /// Durum.
  const new({
    required this.installed,
    this.need = UpdateNeed.none,
    this.minimum,
    this.recommended,
    this.storeUrl,
    this.bannerDismissed = false,
  });

  /// Yüklü sürüm metni.
  final String installed;

  /// Gerek.
  final UpdateNeed need;

  /// En düşük sürüm (biliniyorsa).
  final String? minimum;

  /// Önerilen sürüm (biliniyorsa).
  final String? recommended;

  /// Mağaza sayfası.
  final String? storeUrl;

  /// Kullanıcı bu önerilen sürümün şeridini kapattı.
  final bool bannerDismissed;

  /// Tam ekran güncelleme.
  bool get blocks => need == UpdateNeed.required;

  /// "Yeni sürüm hazır" şeridi.
  bool get showBanner => need == UpdateNeed.recommended && !bannerDismissed;
}

/// Şeridi kapatılan önerilen sürümün kalıcı kaydı (uygulamanın deposu).
abstract interface class DismissedUpdateStore {
  /// Kapatılan sürüm; yoksa null.
  Future<String?> read();

  /// Kapatılan sürümü yazar.
  Future<void> write(String version);
}

/// Sürüm denetimi: açılışta ve uygulama öne gelince [check], `426
/// app_update_required` yanıtında [requireUpdate].
class AppUpdateGate extends ChangeNotifier {
  /// [fetch] kuralı üretilmiş istemciyle okur.
  new({required this.installed, required this.fetch, required this.dismissed})
    : _state = AppUpdateState(installed: installed);

  /// Yüklü sürüm.
  final String installed;

  /// Kural; platform bilinmiyorsa null döner.
  final Future<AppVersionPolicy?> Function() fetch;

  /// Kapatılan şerit kaydı.
  final DismissedUpdateStore dismissed;

  AppUpdateState _state;

  /// Güncel durum.
  AppUpdateState get state => _state;

  /// Kuralı okur. Hata (bağlantı yok, 5xx, biçimsiz yanıt) durumu
  /// değiştirmez: denetim yapılamadı diye uygulama engellenmez.
  Future<void> check() async {
    final AppVersionPolicy? policy;
    final String? dismissedVersion;
    try {
      policy = await fetch();
      dismissedVersion = await dismissed.read();
    } on DioException {
      return;
    } on ApiProblem {
      return;
    } on FormatException {
      return;
    }

    if (policy == null) {
      return;
    }

    final need = updateNeedFor(
      installed: installed,
      minimum: policy.minimumVersion,
      recommended: policy.recommendedVersion,
    );
    _set(
      AppUpdateState(
        installed: installed,
        need: need,
        minimum: policy.minimumVersion,
        recommended: policy.recommendedVersion,
        storeUrl: policy.storeUrl,
        bannerDismissed: dismissedVersion == policy.recommendedVersion,
      ),
    );
  }

  /// Sunucu isteği 426 ile reddetti (`meta.minimumVersion`, `meta.storeUrl`).
  void requireUpdate(ApiProblem problem) {
    final minimum = problem.meta['minimumVersion'];
    final storeUrl = problem.meta['storeUrl'];
    _set(
      AppUpdateState(
        installed: installed,
        need: UpdateNeed.required,
        minimum: minimum is String ? minimum : _state.minimum,
        recommended: _state.recommended,
        storeUrl: storeUrl is String ? storeUrl : _state.storeUrl,
      ),
    );
  }

  /// Şeridi bu önerilen sürüm için kapatır; sonraki sürümde yine görünür.
  Future<void> dismissBanner() async {
    final version = _state.recommended;
    if (version == null) {
      return;
    }

    _set(
      AppUpdateState(
        installed: installed,
        need: _state.need,
        minimum: _state.minimum,
        recommended: version,
        storeUrl: _state.storeUrl,
        bannerDismissed: true,
      ),
    );
    await dismissed.write(version);
  }

  void _set(AppUpdateState next) {
    _state = next;
    notifyListeners();
  }
}

/// `X-App-Version` ve `X-App-Platform` başlıklarını ekler; `426
/// app_update_required` yanıtını [onUpgradeRequired]'a bildirir (hata yine
/// çağırana gider).
class AppVersionInterceptor extends Interceptor {
  /// [platform] null ise başlık eklenmez (sunucu denetlemez).
  new({required this.version, required this.platform, this.onUpgradeRequired});

  /// Yüklü sürüm.
  final String version;

  /// Platform.
  final DevicePlatform? platform;

  /// 426 bildirimi.
  final void Function(ApiProblem problem)? onUpgradeRequired;

  /// Sürüm başlığı.
  static const versionHeader = 'X-App-Version';

  /// Platform başlığı.
  static const platformHeader = 'X-App-Platform';

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final platform = this.platform;
    if (platform != null) {
      options.headers[versionHeader] = version;
      options.headers[platformHeader] = platform.value;
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 426) {
      final problem = ApiProblem.fromDioException(err);
      if (problem.code == 'app_update_required') {
        onUpgradeRequired?.call(problem);
      }
    }

    handler.next(err);
  }
}
