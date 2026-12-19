import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_repository.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/shell/presentation/tabs.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Şube seç alt sayfasını açar (Bugün başlığındaki şube adı; #492).
Future<void> showBranchPicker(BuildContext context) =>
    showOmvilaSheet<void>(context, builder: (_) => const BranchPickerSheet());

/// Şube seç (SubeSec): oturumdaki şubeler, adresleri ve seçili şube işareti;
/// dokununca seçer ve kapanır. "Şube ekle" yalnız `settings.manage` ile.
class BranchPickerSheet extends ConsumerWidget {
  /// Alt sayfa.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final session = ref.watch(authControllerProvider).value;
    final current = ref.watch(currentBranchProvider);
    final details = <String, Branch>{
      for (final b in ref.watch(branchListProvider).value ?? const <Branch>[])
        b.id: b,
    };
    final branches = session?.branches ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Şube', style: OmvilaYazi.baslik1.copyWith(color: r.metin)),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        Text(
          'Takvim, kasa, stok ve raporlar seçtiğiniz şubeyi gösterir.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        DecoratedBox(
          decoration: BoxDecoration(
            color: r.zeminIkincil,
            borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
          ),
          child: Column(
            children: [
              for (final (i, b) in branches.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                _BranchRow(
                  name: b.name,
                  address: switch (details[b.id]) {
                    final d? => '${d.addressLine}, ${d.district}',
                    null => null,
                  },
                  selected: b.id == current?.id,
                  onTap: () {
                    Navigator.of(context).pop();
                    unawaited(
                      ref.read(selectedBranchIdProvider.notifier).select(b.id),
                    );
                  },
                ),
              ],
            ],
          ),
        ),
        if (session?.can('settings.manage') ?? false) ...[
          const SizedBox(height: OmvilaBosluk.bosluk4),
          OmvilaButon(
            etiket: 'Şube ekle',
            ikon: LucideIcons.plus,
            tur: OmvilaButonTuru.ikincil,
            tamGenislik: true,
            onPressed: () {
              Navigator.of(context).pop();
              unawaited(context.push(Routes.branchNew));
            },
          ),
        ],
      ],
    );
  }
}

class _BranchRow extends StatelessWidget {
  const new({
    required this.name,
    required this.address,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String? address;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final line = address;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: OmvilaBosluk.bosluk4,
            vertical: OmvilaBosluk.bosluk3,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: r.zeminYukseltilmis,
                  borderRadius: BorderRadius.circular(OmvilaKose.koseSm),
                ),
                child: Icon(LucideIcons.store, size: 18, color: r.metin),
              ),
              const SizedBox(width: OmvilaBosluk.bosluk3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    if (line != null)
                      Text(
                        line,
                        style: OmvilaYazi.aciklama.copyWith(
                          color: r.metinIkincil,
                        ),
                      ),
                  ],
                ),
              ),
              if (selected) Icon(LucideIcons.check, size: 20, color: r.marka),
            ],
          ),
        ),
      ),
    );
  }
}
