import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_musteri/app/providers.dart';
import 'package:omvila_musteri/features/app_update/app_update_controller.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// En düşük sürümün altında uygulamanın yerine GuncellemeZorunlu çizer;
/// açılışta ve öne gelişte kuralı okur.
class AppUpdateBoundary extends ConsumerStatefulWidget {
  /// Uygulama içeriğini sarar.
  const new({required this.child, super.key});

  /// Uygulama.
  final Widget child;

  @override
  ConsumerState<AppUpdateBoundary> createState() => _AppUpdateBoundaryState();
}

class _AppUpdateBoundaryState extends ConsumerState<AppUpdateBoundary> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _check);
    _check();
  }

  void _check() => unawaited(ref.read(appUpdateProvider.notifier).check());

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appUpdateProvider);
    if (!state.blocks) {
      return widget.child;
    }

    return GuncellemeZorunluEkrani(
      aciklama:
          'Kullandığınız sürüm artık desteklenmiyor. Randevularınız yerinde; '
          'güncelledikten sonra kaldığınız yerden devam edersiniz.',
      magazaEtiketi: storeUpdateLabel(ref.watch(appPlatformProvider)),
      yukluSurum: state.installed,
      gerekenSurum: state.minimum,
      ikon: LucideIcons.refreshCw,
      guncelleIkonu: LucideIcons.arrowRight,
      onGuncelle: () => _openStore(ref, state.storeUrl),
    );
  }
}

/// Randevularım'daki "Yeni sürüm hazır." şeridi (MainGuncellemeVar).
class AppUpdateBanner extends ConsumerWidget {
  /// Şerit; gerek yoksa boş.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appUpdateProvider);
    if (!state.showBanner) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: OmvilaBosluk.bosluk3),
      child: GuncellemeSeridi(
        metin: 'Mağazadan güncelleyebilirsiniz.',
        ikon: LucideIcons.sparkles,
        kapatIkonu: LucideIcons.x,
        onGuncelle: () => _openStore(ref, state.storeUrl),
        onKapat: () =>
            unawaited(ref.read(appUpdateProvider.notifier).dismissBanner()),
      ),
    );
  }
}

void _openStore(WidgetRef ref, String? storeUrl) {
  final uri = storeUrl == null ? null : Uri.tryParse(storeUrl);
  if (uri != null) {
    unawaited(ref.read(externalActionsProvider).openUrl(uri));
  }
}
