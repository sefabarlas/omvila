import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/app/router.dart';
import 'package:omvila_isletme/features/app_update/app_update_view.dart';
import 'package:omvila_isletme/features/push/data/device_registration.dart';
import 'package:omvila_isletme/features/push/data/push_service.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/keyboard_dismiss.dart';
import 'package:omvila_isletme/shared/tema_tercihi_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// OMVILA İşletme kökü: tema kullanıcının tercihine göre (varsayılan
/// sistem), dil Türkçe.
class IsletmeApp extends ConsumerStatefulWidget {
  /// Uygulama.
  const new({super.key});

  @override
  ConsumerState<IsletmeApp> createState() => _IsletmeAppState();
}

class _IsletmeAppState extends ConsumerState<IsletmeApp> {
  StreamSubscription<PushTarget>? _pushTaps;

  @override
  void initState() {
    super.initState();
    // Push jetonu oturum ve izin oldukça kayıtlı tutulur.
    ref.listenManual(deviceRegistrationProvider, (_, _) {});
    // Bildirime dokununca ilgili ekran açılır.
    _pushTaps = ref.read(pushServiceProvider).openedTargets.listen((target) {
      final router = ref.read(routerProvider);
      switch (target) {
        case AppointmentTarget(:final appointmentId):
          unawaited(router.push(Routes.appointment(appointmentId)));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_pushTaps?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'OMVILA İşletme',
      debugShowCheckedModeBanner: false,
      theme: OmvilaTema.acik(),
      darkTheme: OmvilaTema.koyu(),
      themeMode:
          ref.watch(temaTercihiProvider).value?.themeMode ?? ThemeMode.system,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => AppUpdateBoundary(
        child: KeyboardDismiss(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
