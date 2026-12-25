import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/profile/presentation/profile_screen.dart'
    show roleLabel;
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/features/suspension/data/suspension_repository.dart';
import 'package:omvila_isletme/features/suspension/presentation/data_export_sheet.dart';
import 'package:omvila_isletme/shared/full_height_scroll.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Marka askıda (HesapAskida, HesapAskidaPersonel; dilim-13): uygulamanın
/// yerine açılır. Sahip OMVILA'nın notunu görür, yazar ve verilerini dışa
/// aktarır; diğer roller işletme sahibine yönlendirilir. Uygulama öne
/// gelince yeniden bakılır.
class BrandSuspendedScreen extends ConsumerStatefulWidget {
  /// Ekran.
  const new({super.key});

  @override
  ConsumerState<BrandSuspendedScreen> createState() =>
      _BrandSuspendedScreenState();
}

class _BrandSuspendedScreenState extends ConsumerState<BrandSuspendedScreen> {
  late final AppLifecycleListener _lifecycle;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(authControllerProvider.notifier).reloadSession()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    setState(() => _checking = true);
    final loaded = await ref
        .read(authControllerProvider.notifier)
        .reloadSession();
    if (!mounted) {
      return;
    }

    setState(() => _checking = false);
    if (!loaded) {
      showProblem(
        context,
        const ApiProblem(status: 0, code: ApiProblem.networkErrorCode),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final session = ref.watch(authControllerProvider).value;
    final suspension = session?.suspension;
    if (session == null || suspension == null) {
      return const SizedBox.shrink();
    }

    final owner =
        session.membership.role == ManageSessionMembershipRoleEnum.owner;
    final note = owner ? suspension.messageToBrand : null;
    final secondary = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    return Scaffold(
      backgroundColor: r.zemin,
      body: SafeArea(
        child: FullHeightScroll(
          child: Padding(
            padding: const EdgeInsets.all(OmvilaBosluk.bosluk4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SurfaceCard(
                  padding: const EdgeInsets.fromLTRB(
                    OmvilaBosluk.bosluk6,
                    OmvilaBosluk.bosluk8,
                    OmvilaBosluk.bosluk6,
                    OmvilaBosluk.bosluk6,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _LockBox(),
                      const SizedBox(height: OmvilaBosluk.bosluk5),
                      Semantics(
                        header: true,
                        child: Text(
                          owner ? 'Hesabınız askıda' : 'İşletme hesabı askıda',
                          textAlign: TextAlign.center,
                          style: OmvilaYazi.baslik2.copyWith(
                            color: r.metin,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${session.brand.name}.',
                              style: TextStyle(
                                color: r.metin,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            TextSpan(
                              text: owner
                                  ? ' Uygulama, salon paneli ve online '
                                        'rezervasyon '
                                        '${_since(suspension.suspendedUtc)} '
                                        'kapalı.'
                                  : ' Uygulama ve salon paneli şu an kapalı; '
                                        'takviminiz açılamıyor. Ayrıntı için '
                                        'işletme sahibine danışın.',
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                        style: secondary.copyWith(
                          fontSize: 15,
                          height: 22 / 15,
                        ),
                      ),
                      if (note != null) ...[
                        const SizedBox(height: 18),
                        _Note(text: note),
                      ],
                      const SizedBox(height: 14),
                      Text(
                        owner
                            ? 'Kayıtlarınız duruyor. Onaylı randevular ve '
                                  'hatırlatmaları sürüyor, abonelik süreniz '
                                  'durdu.'
                            : 'Kayıtlar duruyor. Onaylı randevular ve '
                                  'müşterilere giden hatırlatmalar sürüyor.',
                        textAlign: TextAlign.center,
                        style: secondary,
                      ),
                      const SizedBox(height: OmvilaBosluk.bosluk5),
                      if (owner) ...[
                        OmvilaButon(
                          etiket: 'OMVILA’ya yaz',
                          boyut: OmvilaButonBoyutu.lg,
                          tamGenislik: true,
                          onPressed: _write,
                        ),
                        const SizedBox(height: 10),
                        OmvilaButon(
                          etiket: 'Verileri dışa aktar',
                          tur: OmvilaButonTuru.ikincil,
                          boyut: OmvilaButonBoyutu.lg,
                          tamGenislik: true,
                          onPressed: () =>
                              unawaited(showDataExportSheet(context)),
                        ),
                      ] else
                        OmvilaButon(
                          etiket: 'Yeniden dene',
                          tur: OmvilaButonTuru.ikincil,
                          boyut: OmvilaButonBoyutu.lg,
                          tamGenislik: true,
                          yukleniyor: _checking,
                          onPressed: _retry,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  [
                    if (session.user.fullName.isNotEmpty) session.user.fullName,
                    roleLabel(session.membership.role),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: secondary.copyWith(fontSize: 13),
                ),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: OmvilaBosluk.bosluk2,
                  children: [
                    _Link(
                      label: 'Oturumu kapat',
                      onPressed: () => unawaited(
                        ref.read(authControllerProvider.notifier).logout(),
                      ),
                    ),
                    _Link(
                      label: 'Hesabı sil',
                      onPressed: () =>
                          unawaited(context.push(Routes.accountDeletion)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Posta uygulaması yoksa adres gösterilir.
  Future<void> _write() async {
    final opened = await ref
        .read(externalLauncherProvider)
        .open(Uri(scheme: 'mailto', path: supportEmail));
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bize yazın: $supportEmail')),
      );
    }
  }
}

/// "20 Kasım 2026’dan beri".
String _since(DateTime suspendedUtc) {
  final day = toBranchDate(suspendedUtc, defaultTimeZone);
  final date = '${formatDate(day, DateStyle.dayMonth)} ${day.substring(0, 4)}';
  return '${withYearAblative(date).replaceFirst("'", '’')} beri';
}

class _LockBox extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Center(
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          color: r.hataZemin,
          borderRadius: BorderRadius.circular(OmvilaKose.koseXl),
        ),
        child: Icon(LucideIcons.lock, size: 28, color: r.hata),
      ),
    );
  }
}

/// "OMVILA’nın notu".
class _Note extends StatelessWidget {
  const new({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: 14,
      ),
      decoration: BoxDecoration(
        color: r.zeminIkincil,
        borderRadius: BorderRadius.circular(16),
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'OMVILA’nın notu',
              style: OmvilaYazi.etiketKucuk.copyWith(
                color: r.metin,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              text,
              style: OmvilaYazi.ikincil.copyWith(
                color: r.metin,
                fontSize: 15,
                height: 22 / 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Link extends StatelessWidget {
  const new({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: context.omvilaRenkler.metinMarka,
      minimumSize: const Size(0, OmvilaBoyut.dokunmaMin),
      padding: const EdgeInsets.symmetric(horizontal: 10),
      textStyle: OmvilaYazi.etiketKucuk.copyWith(fontWeight: FontWeight.w700),
    ),
    child: Text(label),
  );
}
