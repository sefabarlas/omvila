import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_tokens.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Numara doğrulandı ama kullanıcı yok (`SignupRequired`): kayıt ekranı bu
/// numarayla açılır (Dilim 10; personeli işletme sahibi ekler).
class NoAccountException implements Exception {
  /// Hesap yok.
  const new({required this.signupToken});

  /// `manageSignup` için doğrulanmış numaranın jetonu (15 dk).
  final String signupToken;
}

/// Kayıt ekranındaki bilgiler (Kayit).
@immutable
class SignupDraft {
  /// Kayıt.
  const new({
    required this.ownerFullName,
    required this.businessName,
    required this.industryCode,
  });

  /// "Adınız soyadınız" (`normalizePersonName` ile).
  final String ownerFullName;

  /// "İşletme adı".
  final String businessName;

  /// İşletme türü.
  final IndustryCode industryCode;
}

/// Oturum: null = giriş yapılmamış. Uygulama açılışında yenileme jetonu
/// varsa sessizce yenilenir ve `manageGetSession` okunur.
final authControllerProvider =
    AsyncNotifierProvider<AuthController, ManageSession?>(AuthController.new);

/// Giriş, çıkış ve oturum.
class AuthController extends AsyncNotifier<ManageSession?> {
  OmvilaApi get _api => ref.read(apiProvider);

  @override
  Future<ManageSession?> build() async {
    final tokens = ref.watch(authTokensProvider)
      ..onSignedOut = () => state = const AsyncData(null);
    return switch (await tokens.refreshOutcome()) {
      RefreshOutcome.signedOut => null,
      RefreshOutcome.failed => throw const ApiProblem(
        status: 0,
        code: ApiProblem.networkErrorCode,
      ),
      RefreshOutcome.refreshed => await _loadSession(),
    };
  }

  Future<ManageSession> _loadSession() async {
    try {
      final response = await _api.getManageSessionApi().manageGetSession();
      return response.data!;
    } on DioException catch (e) {
      throw ApiProblem.fromDioException(e);
    }
  }

  /// Oturumu yeniden okur (Profilim'de ad, Ayarlar'da logo değişince).
  /// Okunamazsa eldeki oturum kalır (eski ad veya logo bir sonraki açılışta
  /// düzelir) ve false döner.
  Future<bool> reloadSession() async {
    try {
      state = AsyncData(await _loadSession());
      return true;
    } on ApiProblem {
      return false;
    }
  }

  bool _checkingSuspension = false;

  /// Bir istek 403 `brand_suspended` aldı (dilim-13): oturum bir kez yeniden
  /// okunur; askı bilgisi gelince yönlendirme HesapAskida'yı açar.
  Future<void> brandSuspended() async {
    final session = state.value;
    if (_checkingSuspension || session == null || session.suspension != null) {
      return;
    }

    _checkingSuspension = true;
    try {
      await reloadSession();
    } finally {
      _checkingSuspension = false;
    }
  }

  /// "Kod gönder" (giriş) ve "SMS kodu gönder" (kayıt).
  Future<OtpChallengeResponse> requestOtp(
    String phoneE164, {
    ManageOtpRequestPurposeEnum purpose = ManageOtpRequestPurposeEnum.login,
  }) async {
    try {
      final response = await _api.getManageAuthApi().manageRequestOtp(
        xClientType: clientType,
        manageOtpRequest: ManageOtpRequest(phone: phoneE164, purpose: purpose),
        extra: {skipAuthExtra: true},
      );
      return response.data!;
    } on DioException catch (e) {
      throw ApiProblem.fromDioException(e);
    }
  }

  /// "Giriş yap". Hesap yoksa [NoAccountException].
  Future<void> verifyOtp({required String otpId, required String code}) async {
    final ManageAuthResult result;
    try {
      final response = await _api.getManageAuthApi().manageVerifyOtp(
        xClientType: clientType,
        otpVerifyRequest: OtpVerifyRequest(
          otpId: otpId,
          code: code,
          rememberDevice: true,
        ),
        extra: {skipAuthExtra: true},
      );
      result = response.data!;
    } on DioException catch (e) {
      throw ApiProblem.fromDioException(e);
    }

    final signupToken = result.signupToken;
    if (result.result == ManageAuthResultResultEnum.signupRequired &&
        signupToken != null) {
      throw NoAccountException(signupToken: signupToken);
    }

    await _signedIn(result);
  }

  /// "İşletmeyi oluştur": marka, ilk şube, sahip üyeliği ve deneme aboneliği
  /// oluşur, oturum açılır (manageSignup).
  Future<void> signup({
    required String signupToken,
    required SignupDraft draft,
    required String idempotencyKey,
  }) async {
    final ManageAuthResult result;
    try {
      final response = await _api.getManageAuthApi().manageSignup(
        xClientType: clientType,
        idempotencyKey: idempotencyKey,
        signupRequest: SignupRequest(
          signupToken: signupToken,
          businessName: draft.businessName,
          industryCode: draft.industryCode,
          ownerFullName: draft.ownerFullName,
          acceptedTerms: true,
          privacyNoticeVersion: privacyNoticeVersion,
        ),
        extra: {skipAuthExtra: true},
      );
      result = response.data!;
    } on DioException catch (e) {
      throw ApiProblem.fromDioException(e);
    }

    await _signedIn(result);
  }

  Future<void> _signedIn(ManageAuthResult result) async {
    final accessToken = result.accessToken;
    if (accessToken == null) {
      throw const ApiProblem(status: 0, code: ApiProblem.networkErrorCode);
    }

    await ref
        .read(authTokensProvider)
        .save(accessToken: accessToken, refreshToken: result.refreshToken);
    final session = await _loadSession();
    state = AsyncData(session);
  }

  /// "Çıkış yap": sunucu oturumu kapanamasa da yerel jetonlar silinir; push
  /// jetonu cihazda silinir (sözleşme manageRegisterDevice).
  Future<void> logout() async {
    try {
      await _api.getManageAuthApi().manageLogout();
    } on DioException {
      // Çevrimdışıyken de çıkış yapılabilir; jeton süresiyle düşer.
    }

    await ref.read(pushServiceProvider).deleteToken();

    await ref.read(authTokensProvider).clear();
    state = const AsyncData(null);
  }

  /// Hesabı sil (manageDeleteAccount) sonrası: sunucu oturumları zaten
  /// kapattı; push jetonu ve yerel jetonlar silinir.
  Future<void> forgetDeletedAccount() async {
    await ref.read(pushServiceProvider).deleteToken();
    await ref.read(authTokensProvider).clear();
    state = const AsyncData(null);
  }
}

/// Açık mesaj kanalları (oturumdan; T-176 (8)).
final channelsProvider = Provider<MessageChannels>(
  (ref) =>
      resolveChannels(ref.watch(authControllerProvider).value?.messageChannels),
);

/// Oturumdaki kullanıcının izinleri ve rolü.
extension SessionPermissions on ManageSession {
  /// İzin var mı (roller-yetkiler.md).
  bool can(String permission) => permissions.contains(permission);

  /// Personel rolü ("Takvimim", "Primim").
  bool get isStaff => membership.role == ManageSessionMembershipRoleEnum.staff;
}
