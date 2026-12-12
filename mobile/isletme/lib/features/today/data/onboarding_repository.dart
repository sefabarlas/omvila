import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Sonra yaparım" tercihinin anahtarı (bu cihazda, markaya göre; salon
/// paneli tarayıcıda aynı kuralla saklar).
String onboardingDismissedKey(String brandId) => 'kurulum.ertelendi.$brandId';

/// Bugün'ün kurulum kartı (MainKurulum, Dilim 10 KK2). Kart yalnız marka
/// Onboarding iken, settings.manage izniyle, adımlar bitmemiş ve kart
/// ertelenmemişse görünür; aksi hâlde null ve kurulum okunmaz.
final FutureProvider<OnboardingChecklist?> onboardingProvider =
    FutureProvider.autoDispose<OnboardingChecklist?>((ref) async {
      final session = ref.watch(authControllerProvider).value;
      if (session == null ||
          session.brand.status != ManageSessionBrandStatusEnum.onboarding ||
          !session.can('settings.manage')) {
        return null;
      }

      final store = ref.watch(keyValueStoreProvider);
      if (await store.read(onboardingDismissedKey(session.brand.id)) == '1') {
        return null;
      }

      try {
        final response = await ref
            .watch(apiProvider)
            .getManageSessionApi()
            .manageGetOnboarding();
        final checklist = response.data!;
        return checklist.completedCount >= checklist.totalCount
            ? null
            : checklist;
      } on DioException catch (e) {
        throw ApiProblem.fromDioException(e);
      }
    });

/// İşletme türü ("Kuaför için hazır liste önerdik").
final FutureProvider<IndustryCode> brandIndustryProvider =
    FutureProvider.autoDispose<IndustryCode>((ref) async {
      try {
        final response = await ref
            .watch(apiProvider)
            .getManageBrandApi()
            .manageGetBrand();
        return response.data!.industryCode;
      } on DioException catch (e) {
        throw ApiProblem.fromDioException(e);
      }
    });

/// Kurulum kartı eylemleri.
final onboardingActionsProvider = Provider<OnboardingActions>(
  OnboardingActions.new,
);

/// "Sonra yaparım" ve kurulum olayları.
class OnboardingActions {
  /// Eylemler.
  const new(this._ref);

  final Ref _ref;

  /// Kartı bu cihazda erteler; Bugün açılır.
  Future<void> dismiss(String brandId) async {
    await _ref
        .read(keyValueStoreProvider)
        .write(onboardingDismissedKey(brandId), '1');
    _ref.invalidate(onboardingProvider);
  }

  /// Rezervasyon bağlantısı paylaşıldı: adım tamamlanır (sunucu kuralı).
  Future<void> bookingLinkShared() =>
      record(ManageRecordOnboardingEventRequestEventEnum.bookingLinkCopied);

  /// Kurulum olayını bildirir (bağlantı, QR kartı, hikâye görseli).
  Future<void> record(ManageRecordOnboardingEventRequestEventEnum event) async {
    try {
      await _ref
          .read(apiProvider)
          .getManageSessionApi()
          .manageRecordOnboardingEvent(
            manageRecordOnboardingEventRequest:
                ManageRecordOnboardingEventRequest(event: event),
          );
    } on DioException {
      // Olay kaybolursa adım açık kalır; bir sonraki paylaşımda tamamlanır.
    }
    _ref.invalidate(onboardingProvider);
  }
}
