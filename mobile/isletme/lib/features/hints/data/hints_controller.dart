import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';

/// Kapatılan ilk giriş ipuçları (T-184). Başlangıç değeri oturumdaki
/// `user.seenHints`; kapatılan ipucu hemen gizlenir, sunucuya
/// `manageMarkHintSeen` ile yazılır.
final seenHintsProvider = NotifierProvider<SeenHintsController, Set<HintKey>>(
  SeenHintsController.new,
);

/// Görülen ipuçları.
class SeenHintsController extends Notifier<Set<HintKey>> {
  @override
  Set<HintKey> build() {
    final session = ref.watch(authControllerProvider).value;
    return {...?session?.user.seenHints};
  }

  /// İpucunu kapatır. Yazılamazsa ipucu bu oturumda gizli kalır, sonraki
  /// açılışta yeniden görünür.
  void markSeen(HintKey hint) {
    if (state.contains(hint)) {
      return;
    }
    state = {...state, hint};
    unawaited(_save(hint));
  }

  Future<void> _save(HintKey hint) async {
    try {
      await ref
          .read(apiProvider)
          .getManageSessionApi()
          .manageMarkHintSeen(hint: hint);
    } on Object {
      // Bağlantı yoksa ipucu bir sonraki açılışta yeniden gösterilir.
    }
  }
}
