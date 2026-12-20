import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/app/router.dart';
import 'package:omvila_musteri/features/app_update/app_update_view.dart';
import 'package:omvila_musteri/features/notifications/data/device_registration.dart';
import 'package:omvila_musteri/features/notifications/data/push_service.dart';
import 'package:omvila_musteri/shared/tema_tercihi_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Türkçe yerel ayar (dil yalnız tr).
const trLocale = Locale('tr', 'TR');

/// Uygulama kökü: tema kullanıcının tercihine göre (varsayılan sistem),
/// dil Türkçe.
class OmvilaMusteriApp extends ConsumerStatefulWidget {
  /// Uygulama.
  const new({super.key});

  @override
  ConsumerState<OmvilaMusteriApp> createState() => _OmvilaMusteriAppState();
}

class _OmvilaMusteriAppState extends ConsumerState<OmvilaMusteriApp> {
  StreamSubscription<PushTarget>? _pushTaps;

  @override
  void initState() {
    super.initState();
    // Push jetonu oturum ve izin oldukça kayıtlı tutulur.
    ref.listenManual(deviceRegistrationProvider, (_, _) {});
    // Bildirime dokununca ilgili randevu açılır.
    _pushTaps = ref.read(pushServiceProvider).openedTargets.listen((target) {
      final router = ref.read(routerProvider);
      switch (target) {
        case AppointmentTarget(:final appointmentId):
          unawaited(router.push(Routes.randevu(appointmentId)));
      }
    });
  }

  @override
  void dispose() {
    unawaited(_pushTaps?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'OMVILA',
    debugShowCheckedModeBanner: false,
    theme: OmvilaTema.acik(),
    darkTheme: OmvilaTema.koyu(),
    themeMode:
        ref.watch(temaTercihiProvider).value?.themeMode ?? ThemeMode.system,
    locale: trLocale,
    supportedLocales: const [trLocale],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    routerConfig: ref.watch(routerProvider),
    builder: (context, child) =>
        AppUpdateBoundary(child: child ?? const SizedBox.shrink()),
  );
}
