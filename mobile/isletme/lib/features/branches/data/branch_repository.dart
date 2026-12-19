import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Kullanıcının kapsamındaki şubeler, adresleriyle (SubeSec).
final FutureProvider<List<Branch>> branchListProvider =
    FutureProvider.autoDispose<List<Branch>>((ref) async {
      final api = ref.watch(apiProvider).getManageBranchesApi();
      return (await _call(api.manageListBranches)).items;
    });

/// "Şube ekle" formu (SubeEkle). Kopyalanacak şube null ise "sonra gireceğim".
typedef BranchDraft = ({
  String name,
  String addressLine,
  String district,
  String city,

  /// E.164; boşsa null.
  String? phone,
  String? copyWorkingHoursFromBranchId,
  String? copyServicePricesFromBranchId,
});

/// Plan şube sınırında: `403` + `meta.planLimit` (manageCreateBranch).
bool isPlanLimit(ApiProblem e) =>
    e.status == 403 && e.meta.containsKey('planLimit');

/// Şubeyi ekler (Idempotency-Key tekrar denemede aynı), oturumu yeniler ve
/// yeni şubeyi seçer (`settings.manage`).
final createBranchProvider =
    Provider<Future<Branch> Function(BranchDraft, String)>(
      (ref) => (draft, key) async {
        final branch = await _call(
          () => ref
              .read(apiProvider)
              .getManageBranchesApi()
              .manageCreateBranch(
                idempotencyKey: key,
                branchCreate: BranchCreate(
                  name: draft.name,
                  addressLine: draft.addressLine,
                  district: draft.district,
                  city: draft.city,
                  phone: draft.phone,
                  copyWorkingHoursFromBranchId:
                      draft.copyWorkingHoursFromBranchId,
                  copyServicePricesFromBranchId:
                      draft.copyServicePricesFromBranchId,
                ),
              ),
        );
        await ref.read(authControllerProvider.notifier).reloadSession();
        await ref.read(selectedBranchIdProvider.notifier).select(branch.id);
        ref.invalidate(branchListProvider);
        return branch;
      },
    );
