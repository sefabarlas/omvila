import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';

import '../../helpers/fake_api.dart';
import '../../helpers/fixtures.dart';
import '../../helpers/screen_golden.dart';

const _kadikoy = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a01';
const _nisantasi = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5a02';

/// İki şubeli sahip oturumu (#492).
final Map<String, Object?> twoBranchSessionJson = {
  ...ownerSessionJson,
  'branches': [
    {'id': _kadikoy, 'name': 'Kadıköy'},
    {'id': _nisantasi, 'name': 'Nişantaşı'},
  ],
};

void main() {
  ProviderContainer container(MemoryKeyValueStore store) {
    final c = ProviderContainer(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        authControllerProvider.overrideWith(
          () => FixedAuth(session(twoBranchSessionJson)),
        ),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('kayıt yoksa oturumun ilk şubesi', () async {
    final c = container(MemoryKeyValueStore())
      ..listen(currentBranchProvider, (_, _) {});
    await c.read(authControllerProvider.future);
    await c.read(selectedBranchIdProvider.future);

    expect(c.read(currentBranchProvider)?.name, 'Kadıköy');
  });

  test('cihazdaki seçim okunur; veri sağlayıcısı aynı şubeyi alır', () async {
    final store = MemoryKeyValueStore()..values['branch.selected'] = _nisantasi;
    final c = container(store);
    final viaRef = FutureProvider(watchCurrentBranch);

    expect((await c.read(viaRef.future)).name, 'Nişantaşı');
    c.listen(currentBranchProvider, (_, _) {});
    expect(c.read(currentBranchProvider)?.name, 'Nişantaşı');
  });

  test('oturumda olmayan kayıt ilk şubeye düşer', () async {
    final store = MemoryKeyValueStore()
      ..values['branch.selected'] = '0193a1b2-7c4d-7e8f-9a0b-1c2d3e4f5aff';
    final c = container(store);
    final viaRef = FutureProvider(watchCurrentBranch);

    expect((await c.read(viaRef.future)).name, 'Kadıköy');
  });

  test('seçim hemen uygulanır ve cihaza yazılır', () async {
    final store = MemoryKeyValueStore();
    final c = container(store)..listen(currentBranchProvider, (_, _) {});
    await c.read(authControllerProvider.future);
    await c.read(selectedBranchIdProvider.future);

    await c.read(selectedBranchIdProvider.notifier).select(_nisantasi);

    expect(c.read(currentBranchProvider)?.name, 'Nişantaşı');
    expect(store.values['branch.selected'], _nisantasi);
  });
}
