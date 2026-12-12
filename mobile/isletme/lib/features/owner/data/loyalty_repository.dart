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

/// Sadakat kartı kuralı (Sadakat; marka geneli, settings.manage).
final FutureProvider<LoyaltyProgram> loyaltyProgramProvider =
    FutureProvider.autoDispose<LoyaltyProgram>(
      (ref) => _call(
        ref.watch(apiProvider).getManageBrandApi().manageGetLoyaltyProgram,
      ),
    );

/// "Hediyenin geçerliliği" seçenekleri; null = Süresiz (sözleşme).
const loyaltyValidityDays = <int?>[null, 90, 180, 365];

/// Geçerlilik etiketi ("Süresiz", "90 gün").
String validityLabel(int? days) => days == null ? 'Süresiz' : '$days gün';

/// Formun taslağı.
typedef LoyaltyDraft = ({
  bool isEnabled,
  String stampTarget,
  String? rewardServiceId,
  LoyaltyEligibleScope scope,
  List<String> eligibleServiceIds,
  int? validityDays,
});

/// Alan hataları (panelle aynı metinler).
typedef LoyaltyErrors = ({
  String? stampTarget,
  String? rewardServiceId,
  String? eligibleServiceIds,
});

/// İstemci tarafı doğrulama (sunucu da aynı kuralı uygular).
LoyaltyErrors validateLoyalty(LoyaltyDraft d, LoyaltyProgram p) {
  final target = int.tryParse(d.stampTarget);
  return (
    stampTarget:
        target == null || target < p.stampTargetMin || target > p.stampTargetMax
        ? 'Hedef ${p.stampTargetMin} ile ${p.stampTargetMax} randevu '
              'arasında olmalı.'
        : null,
    rewardServiceId: d.isEnabled && d.rewardServiceId == null
        ? 'Hediye hizmeti seçin.'
        : null,
    eligibleServiceIds:
        d.scope == LoyaltyEligibleScope.selectedServices &&
            d.eligibleServiceIds.isEmpty
        ? 'Damga veren en az bir hizmet seçin.'
        : null,
  );
}

/// Hata var mı.
bool hasLoyaltyErrors(LoyaltyErrors e) =>
    e.stampTarget != null ||
    e.rewardServiceId != null ||
    e.eligibleServiceIds != null;

/// PUT gövdesi; tüm hizmetlerde liste boş gider.
LoyaltyProgramUpdate loyaltyUpdate(LoyaltyDraft d) => LoyaltyProgramUpdate(
  isEnabled: d.isEnabled,
  stampTarget: int.parse(d.stampTarget),
  rewardServiceId: d.rewardServiceId,
  eligibleScope: d.scope,
  eligibleServiceIds: d.scope == LoyaltyEligibleScope.selectedServices
      ? d.eligibleServiceIds
      : const [],
  rewardValidityDays: switch (d.validityDays) {
    90 => LoyaltyProgramUpdateRewardValidityDaysEnum.number90,
    180 => LoyaltyProgramUpdateRewardValidityDaysEnum.number180,
    365 => LoyaltyProgramUpdateRewardValidityDaysEnum.number365,
    _ => null,
  },
);

/// Kaydedilmiş kuraldan taslak.
LoyaltyDraft loyaltyDraft(LoyaltyProgram p) => (
  isEnabled: p.isEnabled,
  stampTarget: '${p.stampTarget}',
  rewardServiceId: p.rewardService?.id,
  scope: p.eligibleScope,
  eligibleServiceIds: [...p.eligibleServiceIds],
  validityDays: int.tryParse(p.rewardValidityDays?.value ?? ''),
);

/// Kuralı kaydeder (If-Match; ilk kayıtta W/"0").
final Provider<Future<LoyaltyProgram> Function(String, LoyaltyProgramUpdate)>
saveLoyaltyProvider = Provider((ref) {
  return (version, update) async {
    final saved = await _call(
      () => ref
          .read(apiProvider)
          .getManageBrandApi()
          .manageUpdateLoyaltyProgram(
            ifMatch: ifMatch(version),
            loyaltyProgramUpdate: update,
          ),
    );
    ref.invalidate(loyaltyProgramProvider);
    return saved;
  };
});
