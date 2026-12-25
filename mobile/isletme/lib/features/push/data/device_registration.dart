import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/push/data/push_prompt_controller.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';

const _appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '0.1.0',
);

/// Push jetonunu oturumdaki kullanıcıya kaydeder (manageRegisterDevice):
/// oturum açıkken ve izin verilmişken açılışta, izin verilince ve jeton
/// yenilenince. Aynı jeton sunucuda güncellenir (doğal anahtar).
final deviceRegistrationProvider = Provider<void>((ref) {
  final signedIn = ref.watch(
    // Askıdaki markada uç kapalı; yeniden açılınca kayıt yapılır (dilim-13).
    authControllerProvider.select(
      (s) => s.value != null && s.value?.suspension == null,
    ),
  );
  final granted = ref.watch(
    pushPromptProvider.select(
      (s) => s.value?.permission == PushPermission.granted,
    ),
  );
  if (!signedIn || !granted) {
    return;
  }

  final push = ref.watch(pushServiceProvider);
  final api = ref.watch(apiProvider);
  Future<void> register(String? token) async {
    if (token == null) {
      return;
    }

    try {
      await api.getManageNotificationsApi().manageRegisterDevice(
        deviceRegistration: DeviceRegistration(
          platform: defaultTargetPlatform == TargetPlatform.iOS
              ? DevicePlatform.iOS
              : DevicePlatform.android,
          pushToken: token,
          appVersion: _appVersion,
        ),
      );
    } on DioException {
      // Kayıt hatası uygulamayı durdurmaz; sonraki açılışta veya jeton
      // yenilenince yeniden denenir.
    }
  }

  unawaited(push.token().then(register));
  final refreshes = push.tokenRefreshes.listen(
    (token) => unawaited(register(token)),
  );
  ref.onDispose(refreshes.cancel);
});
