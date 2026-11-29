import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/features/auth/presentation/auth_controller.dart';
import 'package:omvila_musteri/features/notifications/data/push_service.dart';

/// Oturum açıkken ve izin verilmişken push jetonunu açılışta ve jeton
/// yenilenince kaydeder (meRegisterDevice; "Bildirimlere izin ver"deki kayıt
/// NotificationPrefsController'da). Aynı jeton sunucuda güncellenir.
final deviceRegistrationProvider = Provider<void>((ref) {
  final signedIn = ref.watch(
    authControllerProvider.select((s) => s == AuthStatus.signedIn),
  );
  if (!signedIn) {
    return;
  }

  final push = ref.watch(pushServiceProvider);
  final devices = ref.watch(deviceRepositoryProvider);
  Future<void> register(FutureOr<String?> Function() token) async {
    if (await push.permission() != PushPermission.granted) {
      return;
    }

    final value = await token();
    if (value == null) {
      return;
    }

    try {
      await devices.register(value);
    } on Exception {
      // Kayıt hatası uygulamayı durdurmaz; sonraki açılışta veya jeton
      // yenilenince yeniden denenir.
    }
  }

  unawaited(register(push.token));
  final refreshes = push.tokenRefreshes.listen(
    (token) => unawaited(register(() => token)),
  );
  ref.onDispose(refreshes.cancel);
});
