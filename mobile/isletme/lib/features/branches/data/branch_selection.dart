import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';

/// Seçili şubenin kimliği (#492; SubeSec). Yalnız bu cihazda saklanır;
/// kayıt yoksa null (oturumdaki ilk şube).
final selectedBranchIdProvider =
    AsyncNotifierProvider<SelectedBranchController, String?>(
      SelectedBranchController.new,
    );

/// Seçili şubeyi okur ve yazar.
class SelectedBranchController extends AsyncNotifier<String?> {
  static const _key = 'branch.selected';

  @override
  Future<String?> build() => ref.read(keyValueStoreProvider).read(_key);

  /// Seçimi hemen uygular, sonra cihaza yazar.
  Future<void> select(String branchId) async {
    state = AsyncData(branchId);
    await ref.read(keyValueStoreProvider).write(_key, branchId);
  }
}

/// Şubeye bağlı bütün ekranların gösterdiği şube: oturumdaki şubelerden
/// (kullanıcının kapsamı; şube yöneticisinde yalnız kendi şubesi) seçili
/// olan, o yoksa ilki. Oturum, şube veya cihazdaki seçim henüz yoksa null.
final currentBranchProvider = Provider<BranchRef?>((ref) {
  final branches = ref.watch(
    authControllerProvider.select((s) => s.value?.branches),
  );
  if (branches == null || branches.isEmpty) {
    return null;
  }

  final selected = ref.watch(selectedBranchIdProvider);
  if (selected.isLoading && !selected.hasValue) {
    return null;
  }

  final id = selected.value;
  return branches.firstWhere((b) => b.id == id, orElse: () => branches.first);
});

/// Veri sağlayıcıları için: oturum ve cihazdaki seçim okunduktan sonra seçili
/// şube ([currentBranchProvider] ile aynı kural). İkisi beklemeden önce
/// izlenir; seçim veya oturum değişince çağıran sağlayıcı yeniden çalışır.
Future<BranchRef> watchCurrentBranch(Ref ref) async {
  final (session, id) = await (
    ref.watch(authControllerProvider.future),
    ref.watch(selectedBranchIdProvider.future),
  ).wait;
  final branches = session?.branches ?? const <BranchRef>[];
  if (branches.isEmpty) {
    throw StateError('Oturumda şube yok.');
  }

  return branches.firstWhere((b) => b.id == id, orElse: () => branches.first);
}
