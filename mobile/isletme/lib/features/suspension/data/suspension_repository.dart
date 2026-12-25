import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// OMVILA'nın iletişim adresi ("OMVILA'ya yaz").
const supportEmail = 'info@omvila.com.tr';

/// Uygulama açıkken marka askıya alınırsa (dilim-13) ilk 403
/// `brand_suspended` yanıtında oturum yeniden okunur; yönlendirme
/// HesapAskida'yı açar.
class BrandSuspendedInterceptor extends Interceptor {
  /// [onSuspended] oturumu yeniden okur.
  new({required this.onSuspended});

  /// Marka askıda yanıtı geldi.
  final void Function() onSuspended;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 403 &&
        ApiProblem.fromDioException(err).code ==
            ErrorCode.brandSuspended.value) {
      onSuspended();
    }

    handler.next(err);
  }
}

/// "Verileri dışa aktar" (manageRequestDataExport): bağlantı e-postayla gider.
class SuspensionRepository {
  /// Depo.
  const new(this._api);

  final OmvilaApi _api;

  /// Dışa aktarma isteği; ağ hatasından sonra aynı anahtarla yinelenir.
  Future<void> requestDataExport({
    required String email,
    required String idempotencyKey,
  }) async {
    try {
      await _api.getManageBrandApi().manageRequestDataExport(
        idempotencyKey: idempotencyKey,
        dataExportRequest: DataExportRequest(email: email),
      );
    } on DioException catch (e) {
      throw ApiProblem.fromDioException(e);
    }
  }
}

/// Depo sağlayıcısı.
final suspensionRepositoryProvider = Provider<SuspensionRepository>(
  (ref) => SuspensionRepository(ref.watch(apiProvider)),
);

/// Marka askıda mı (oturumdan).
extension SessionSuspension on ManageSession {
  /// Askıda.
  bool get isSuspended => suspension != null;
}
