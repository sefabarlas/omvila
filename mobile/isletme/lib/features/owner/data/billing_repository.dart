import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// SMS ve kontör (Kontor; settings.manage).
final FutureProvider<SmsOverview> smsOverviewProvider =
    FutureProvider.autoDispose<SmsOverview>(
      (ref) => _call(
        ref.watch(apiProvider).getManageNotificationsApi().manageGetSmsOverview,
      ),
    );

/// Kontör paketleri (KontorAl; subscription.manage).
final FutureProvider<List<CreditPackage>> creditPackagesProvider =
    FutureProvider.autoDispose<List<CreditPackage>>(
      (ref) async => (await _call(
        ref
            .watch(apiProvider)
            .getManageSubscriptionApi()
            .manageListCreditPackages,
      )).items,
    );

const _latin = {'Ç': 'C', 'Ğ': 'G', 'İ': 'I', 'Ö': 'O', 'Ş': 'S', 'Ü': 'U'};

/// Gönderen adı girişini operatör biçimine çevirir (panelle aynı): büyük
/// harf, Türkçe harf Latin karşılığına, boşluk ve noktalama atılır.
String normalizeSenderName(String input) {
  final upper = input.replaceAll('i', 'İ').replaceAll('ı', 'I').toUpperCase();
  return upper
      .split('')
      .map((c) => _latin[c] ?? c)
      .join()
      .replaceAll(RegExp('[^A-Z0-9]'), '');
}

/// SmsSenderRequest.name deseni: 3–11, büyük Latin harf ve rakam, en az
/// bir harf.
final RegExp senderNamePattern = RegExp(r'^(?=.*[A-Z])[A-Z0-9]{3,11}$');

/// Sahibin ödeme ve kontör eylemleri. OMVILA ödeme almaz; havale bilgisi
/// gösterilir ve salon bildirir.
class BillingActions {
  /// Eylemler.
  new(this._ref);

  final Ref _ref;

  /// Paket için havale bilgisi (kayıt oluşturmaz).
  Future<CreditPurchaseInstructions> purchase(String packageId) => _call(
    () => _ref
        .read(apiProvider)
        .getManageSubscriptionApi()
        .managePurchaseCredits(
          creditPurchaseRequest: CreditPurchaseRequest(
            creditPackageId: packageId,
          ),
        ),
  );

  /// Gönderen adı başvurusu.
  Future<SmsSender> requestSender(String name, String key) async {
    final sender = await _call(
      () => _ref
          .read(apiProvider)
          .getManageNotificationsApi()
          .manageRequestSmsSender(
            idempotencyKey: key,
            smsSenderRequest: SmsSenderRequest(name: name),
          ),
    );
    _ref.invalidate(smsOverviewProvider);
    return sender;
  }

  /// "Havaleyi bildir" (abonelik veya kontör).
  Future<PaymentNoticeSummary> notifyTransfer({
    required PaymentNoticePurpose purpose,
    required String key,
    String? creditPackageId,
    String? senderName,
    PickedImage? receipt,
  }) => _call(
    () => _ref
        .read(apiProvider)
        .getManageSubscriptionApi()
        .manageNotifyTransfer(
          idempotencyKey: key,
          purpose: purpose,
          creditPackageId: creditPackageId,
          senderName: senderName,
          receipt: receipt == null ? null : multipartImage(receipt),
        ),
  );
}

/// Eylemler.
final Provider<BillingActions> billingActionsProvider =
    Provider<BillingActions>(BillingActions.new);
