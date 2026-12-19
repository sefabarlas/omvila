import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart';
import 'package:omvila_isletme/features/packages/presentation/package_edit_screen.dart';
import 'package:omvila_isletme/features/packages/presentation/package_sell_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Süresi yaklaşan" penceresi (sunucunun ExpiringSoon süzgeci, T-95);
/// yalnız metinde.
const _expiringSoonDays = 30;

/// Paketler (Paketler, PaketlerBos, Dilim 10): seçili şubenin üst kartları ve
/// paket tanımları. Oluşturma ve düzenleme `package.manage` ile.
class PackagesScreen extends ConsumerWidget {
  /// Paketler.
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final async = ref.watch(packagesProvider(branch.id));
    final data = async.value;
    final canManage = session.can('package.manage');
    final canSell =
        session.can('package.sell') &&
        (data?.items.any((p) => p.isActive) ?? false);
    final hasItems = data?.items.isNotEmpty ?? false;
    void create() => Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const PackageEditScreen()));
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
                trailing: canManage && hasItems
                    ? IconButton.filled(
                        tooltip: 'Paket oluştur',
                        onPressed: create,
                        style: IconButton.styleFrom(
                          backgroundColor: r.metin,
                          foregroundColor: r.zemin,
                          fixedSize: const Size(44, 44),
                        ),
                        icon: const Icon(LucideIcons.plus, size: 20),
                      )
                    : null,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (data != null)
                ..._content(
                  context,
                  data,
                  canManage: canManage,
                  onCreate: create,
                )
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
      bottomNavigationBar: canSell
          ? SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: OmvilaButon(
                  etiket: 'Müşteriye paket sat',
                  ikon: LucideIcons.badgeDollarSign,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PackageSellScreen(branchId: branch.id),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  List<Widget> _content(
    BuildContext context,
    PackageList data, {
    required bool canManage,
    required VoidCallback onCreate,
  }) {
    final r = context.omvilaRenkler;
    if (data.items.isEmpty) {
      return [
        SurfaceCard(
          padding: const EdgeInsets.symmetric(
            horizontal: OmvilaBosluk.bosluk4,
            vertical: OmvilaBosluk.bosluk8,
          ),
          child: Column(
            spacing: OmvilaBosluk.bosluk6,
            children: [
              const OmvilaBosDurum(
                ikon: LucideIcons.package,
                baslik: 'Henüz paket tanımı yok',
                aciklama:
                    'Seans paketi oluşturun; müşteri peşin alır, her '
                    'gelişinde bir seans düşer.',
              ),
              if (canManage)
                OmvilaButon(
                  etiket: 'Paket oluştur',
                  ikon: LucideIcons.plus,
                  onPressed: onCreate,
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
        _PackageRow(package: p, canManage: canManage),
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
  const new({required this.package, required this.canManage});

  final PackageDefinition package;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = package;
    return SurfaceCard(
      onTap: canManage
          ? () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => PackageEditScreen(package: p),
              ),
            )
          : null,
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
