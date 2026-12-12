import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Çalışma saatleri ekranının verisi: şube (ad, saat dilimi), haftalık
/// saatler, bugünden sonraki özel günler.
typedef HoursData = ({
  Branch branch,
  WeeklyHours hours,
  List<WorkingHoursOverride> overrides,
});

/// Çalışma saatleri (CalismaSaatleri).
final FutureProvider<HoursData> hoursProvider =
    FutureProvider.autoDispose<HoursData>((ref) async {
      final session = await ref.watch(authControllerProvider.future);
      final api = ref.watch(apiProvider).getManageBranchesApi();
      final branchId = session!.branches.first.id;
      final branch = await _call(() => api.manageGetBranch(branchId: branchId));
      final today = branchToday(ref.watch(clockProvider), branch.timeZone);
      final (hours, overrides) = await (
        _call(() => api.manageGetBranchWorkingHours(branchId: branchId)),
        _call(
          () => api.manageListBranchOverrides(
            branchId: branchId,
            from: parseLocalDate(today),
          ),
        ),
      ).wait;
      return (branch: branch, hours: hours, overrides: overrides.items);
    });

/// Çalışma saatleri ve özel gün işlemleri.
final hoursActionsProvider = Provider<HoursActions>(HoursActions.new);

/// Kaydet, özel gün ekle ve kaldır.
class HoursActions {
  /// İşlemler.
  const new(this._ref);

  final Ref _ref;

  ManageBranchesApi get _api => _ref.read(apiProvider).getManageBranchesApi();

  /// Haftalık saatleri If-Match ile kaydeder.
  Future<WeeklyHours> save(
    String branchId,
    String version,
    WeeklyHours hours,
  ) => _call(
    () => _api.manageSetBranchWorkingHours(
      ifMatch: ifMatch(version),
      branchId: branchId,
      weeklyHours: hours,
    ),
  );

  /// Özel gün ekler.
  Future<void> addOverride(
    String branchId,
    WorkingHoursOverrideCreate create,
  ) async {
    await _call(
      () => _api.manageCreateBranchOverride(
        branchId: branchId,
        workingHoursOverrideCreate: create,
      ),
    );
    _ref.invalidate(hoursProvider);
  }

  /// Özel günü (çok günlüyse bütün günlerini) kaldırır.
  Future<void> removeOverride(String branchId, List<String> ids) async {
    for (final id in ids) {
      await _call(
        () =>
            _api.manageDeleteBranchOverride(branchId: branchId, overrideId: id),
      );
    }

    _ref.invalidate(hoursProvider);
  }
}
