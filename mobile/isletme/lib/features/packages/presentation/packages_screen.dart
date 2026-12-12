import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Süresi yaklaşan" penceresi (sunucunun ExpiringSoon süzgeci, T-95);
/// yalnız metinde.
const _expiringSoonDays = 30;

/// Paketler (Paketler, PaketlerBos, Dilim 10): ilk şubenin üst kartları ve
/// paket tanımları.
class PackagesScreen extends ConsumerWidget {
  /// Paketler.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authControllerProvider).value;
    if (session == null || session.branches.isEmpty) {
      return const SizedBox.shrink();
    }

    final branch = session.branches.first;
    final async = ref.watch(packagesProvider(branch.id));
    final data = async.value;
    final hasItems = data?.items.isNotEmpty ?? false;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(packagesProvider(branch.id).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Paketler',
                eyebrow: hasItems
                    ? '${data!.items.length} paket tanımı · ${branch.name}'
                    : branch.name,
                showBack: true,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (data != null)
                ..._content(context, data)
              else if (async.hasError)
                LoadError(
                  title: 'Paketler yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.package,
                  onRetry: () => ref.invalidate(packagesProvider(branch.id)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, PackageList data) {
    final r = context.omvilaRenkler;
    if (data.items.isEmpty) {
      return [
        const SurfaceCard(
          padding: EdgeInsets.symmetric(
            horizontal: OmvilaBosluk.bosluk4,
            vertical: OmvilaBosluk.bosluk8,
          ),
          child: Column(
            spacing: OmvilaBosluk.bosluk6,
            children: [
              OmvilaBosDurum(
                ikon: LucideIcons.package,
                baslik: 'Henüz paket tanımı yok',
                aciklama:
                    'Seans paketi oluşturun; müşteri peşin alır, her '
                    'gelişinde bir seans düşer.',
              ),
            ],
          ),
        ),
      ];
    }

    final overview = data.overview;
    return [
      IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.marka,
                ustEtiket: 'Aktif müşteri paketi',
                deger: '${overview.activeCustomerPackages}',
                aciklama: 'kalan ${overview.remainingSessions} seans',
              ),
            ),
            Expanded(
              child: BentoBlok(
                ton: BentoTonu.kum,
                ustEtiket: 'Süresi yaklaşan',
                deger: '${overview.expiringSoon}',
                aciklama: '$_expiringSoonDays gün içinde bitiyor',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      const SectionHeader('Paket tanımları'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      for (final p in data.items) ...[
        _PackageRow(package: p),
        const SizedBox(height: OmvilaBosluk.bosluk2),
      ],
      const SizedBox(height: OmvilaBosluk.bosluk2),
      Text(
        'Online randevuda paketli hizmet seçilince seans ayrılır; salonda '
        'ödeme alırken "Paketten" seçilir.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

class _PackageRow extends StatelessWidget {
  const new({required this.package});

  final PackageDefinition package;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = package;
    return SurfaceCard(
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: r.zeminIkincil,
              borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
            ),
            child: Padding(
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk2),
              child: Icon(LucideIcons.package, size: 20, color: r.metin),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.name,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  packageDetail(p),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: OmvilaBosluk.bosluk1,
            children: [
              Text(
                formatMoney(p.price.amountMinor),
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
              TagPill(
                p.isActive ? 'Satışta' : 'Satışta değil',
                tone: p.isActive ? TagTone.marka : TagTone.notr,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
