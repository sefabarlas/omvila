import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Hesabı sil (R1, T-179): kod isteği, personelin silmesi ve sahibin
/// işletmeyi kapatma talebi.
class AccountDeletionRepository {
  /// Depo.
  const new(this._api);

  final OmvilaApi _api;

  /// Kendi numarama kod (manageRequestAccountDeletionOtp).
  Future<OtpChallengeResponse> requestOtp() =>
      _call(() => _api.getManageAuthApi().manageRequestAccountDeletionOtp());

  /// Personel: hesabı siler (manageDeleteAccount).
  Future<ManageAccountDeletionResult> deleteAccount({
    required String otpId,
    required String code,
  }) => _call(
    () => _api.getManageAuthApi().manageDeleteAccount(
      accountDeletionConfirm: AccountDeletionConfirm(otpId: otpId, code: code),
    ),
  );

  /// Sahip: işletmeyi kapatma talebi (manageRequestBrandClosure).
  Future<BrandClosureRequest> requestBrandClosure({
    required String otpId,
    required String code,
  }) => _call(
    () => _api.getManageSubscriptionApi().manageRequestBrandClosure(
      accountDeletionConfirm: AccountDeletionConfirm(otpId: otpId, code: code),
    ),
  );
}

/// Depo sağlayıcısı.
final accountDeletionRepositoryProvider = Provider<AccountDeletionRepository>(
  (ref) => AccountDeletionRepository(ref.watch(apiProvider)),
);

/// Bekleyen kapatma talebi (manageGetBrandClosureRequest); yoksa (404) null.
final FutureProvider<BrandClosureRequest?> brandClosureRequestProvider =
    FutureProvider.autoDispose<BrandClosureRequest?>((ref) async {
      try {
        return await _call(
          () => ref
              .watch(apiProvider)
              .getManageSubscriptionApi()
              .manageGetBrandClosureRequest(),
        );
      } on ApiProblem catch (e) {
        if (e.status == 404) {
          return null;
        }

        rethrow;
      }
    });

/// İşletmeyi kapatma koşulları (manageGetBrandClosureTerms): kapatılınca
/// verilerin salt okunur kaldığı gün sayısı ayardan gelir.
final FutureProvider<BrandClosureTerms> brandClosureTermsProvider =
    FutureProvider.autoDispose<BrandClosureTerms>(
      (ref) => _call(
        () => ref
            .watch(apiProvider)
            .getManageSubscriptionApi()
            .manageGetBrandClosureTerms(),
      ),
    );
