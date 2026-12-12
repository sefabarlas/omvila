import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_edit_screen.dart';
import 'package:omvila_isletme/features/products/presentation/product_sell_screen.dart';
import 'package:omvila_isletme/features/products/presentation/products_screen.dart'
    show stockBadge;
import 'package:omvila_isletme/features/products/presentation/stock_movement_sheet.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

enum _Menu { edit, archive, restore }

/// Ürün ayrıntısı (UrunDetay, Dilim 11): şube stoğu ve eşik, "Stok girişi"
/// ve "Stoktan düş" (`stock.manage`), fiyat ve prim, son hareketler;
/// Düzenle ve Arşivle (`product.manage`); "Bu ürünü sat" (`payment.collect`).
class ProductDetailScreen extends ConsumerStatefulWidget {
  /// Ayrıntı.
  const new({required this.branch, required this.productId, super.key});

  /// Stoğu gösterilen şube.
  final BranchRef branch;

  /// Ürün.
  final String productId;

  @override
  ConsumerState<ProductDetailScreen> createState() => _DetailState();
}

class _DetailState extends ConsumerState<ProductDetailScreen> {
  bool _busy = false;

  ProductKey get _key =>
      (branchId: widget.branch.id, productId: widget.productId);

  Future<void> _move(ProductDetail p, {required bool inbound}) async {
    final changed = await showOmvilaSheet<bool>(
      context,
      builder: (_) => StockMovementSheet(
        product: p,
        branch: widget.branch,
        inbound: inbound,
      ),
    );
    if (changed ?? false) {
      ref.invalidate(productProvider(_key));
    }
  }

  Future<void> _menu(ProductDetail p, _Menu choice) async {
    if (choice == _Menu.edit) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => ProductEditScreen(branch: widget.branch, product: p),
        ),
      );
      ref.invalidate(productProvider(_key));
      return;
    }

    final archive = choice == _Menu.archive;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(productActionsProvider)
          .update(
            (id: p.id, version: p.version),
            widget.branch.id,
            ProductUpdateRequest(isActive: !archive),
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            archive
                ? '${p.name} arşive taşındı; satışta görünmez.'
                : '${p.name} yeniden satışta.',
          ),
        ),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      ref.invalidate(productProvider(_key));
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).value;
    final async = ref.watch(productProvider(_key));
    final p = async.value;
    final can = session?.can ?? (_) => false;
    final r = context.omvilaRenkler;
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(productProvider(_key).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: p?.name ?? 'Ürün',
                eyebrow: p == null
                    ? null
                    : [
                        ?p.manufacturer,
                        if (p.barcode case final b?) 'barkod $b',
                        if (!p.isActive) 'arşivde',
                      ].join(' · '),
                showBack: true,
                trailing: p != null && can('product.manage')
                    ? PopupMenuButton<_Menu>(
                        tooltip: 'Düzenle veya arşivle',
                        enabled: !_busy,
                        onSelected: (c) => _menu(p, c),
                        icon: const Icon(LucideIcons.ellipsis),
                        style: IconButton.styleFrom(
                          backgroundColor: r.metin,
                          foregroundColor: r.zemin,
                          fixedSize: const Size(44, 44),
                        ),
                        itemBuilder: (_) => [
                          const PopupMenuItem(
                            value: _Menu.edit,
                            child: Text('Düzenle'),
                          ),
                          if (p.isActive)
                            const PopupMenuItem(
                              value: _Menu.archive,
                              child: Text('Arşivle'),
                            )
                          else
                            const PopupMenuItem(
                              value: _Menu.restore,
                              child: Text('Arşivden çıkar'),
                            ),
                        ],
                      )
                    : null,
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (p != null)
                ..._content(context, p, can)
              else if (async.hasError)
                LoadError(
                  title: 'Ürün yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.package,
                  onRetry: () => ref.invalidate(productProvider(_key)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: p != null && p.isActive && can('payment.collect')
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
                  etiket: 'Bu ürünü sat',
                  ikon: LucideIcons.receipt,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => ProductSellScreen(
                          branch: widget.branch,
                          initialProduct: p,
                        ),
                      ),
                    );
                    ref.invalidate(productProvider(_key));
                  },
                ),
              ),
            )
          : null,
    );
  }

  List<Widget> _content(
    BuildContext context,
    ProductDetail p,
    bool Function(String) can,
  ) {
    final r = context.omvilaRenkler;
    final (badge, tone) = stockBadge(p.stockStatus);
    final percent = p.saleCommissionPercent;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    return [
      BentoBlok(
        ton: BentoTonu.kum,
        ustEtiket: 'Stok · ${widget.branch.name}',
        deger: units(p.stockQuantity),
        aciklama: 'azalma eşiği ${p.lowStockThreshold}',
        alt: Align(
          alignment: Alignment.centerLeft,
          child: TagPill(badge, tone: tone),
        ),
      ),
      if (can('stock.manage') && p.isActive) ...[
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: OmvilaButon(
                etiket: 'Stok girişi',
                ikon: LucideIcons.plus,
                tur: OmvilaButonTuru.ikincil,
                tamGenislik: true,
                onPressed: () => _move(p, inbound: true),
              ),
            ),
            Expanded(
              child: OmvilaButon(
                etiket: 'Stoktan düş',
                ikon: LucideIcons.minus,
                tur: OmvilaButonTuru.ikincil,
                tamGenislik: true,
                onPressed: () => _move(p, inbound: false),
              ),
            ),
          ],
        ),
      ],
      const SizedBox(height: OmvilaBosluk.bosluk4),
      SurfaceCard(
        child: LabelValueRows(
          rows: [
            LabelValue('Satış fiyatı', formatMoney(p.price.amountMinor)),
            LabelValue(
              'Satış primi',
              percent == null ? 'Personel oranı' : '%${_percent(percent)}',
            ),
            LabelValue('Bu ay satılan', units(p.soldThisMonthQuantity)),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      SectionHeader('Son hareketler · ${widget.branch.name}'),
      const SizedBox(height: OmvilaBosluk.bosluk2),
      if (p.movements.isEmpty)
        Text(
          'Bu şubede henüz hareket yok.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        )
      else
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, m) in p.movements.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                _MovementRow(movement: m, today: today),
              ],
            ],
          ),
        ),
    ];
  }
}

String _percent(num value) => value == value.roundToDouble()
    ? '${value.round()}'
    : value.toString().replaceAll('.', ',');

class _MovementRow extends StatelessWidget {
  const new({required this.movement, required this.today});

  final ProductStockMovementView movement;
  final String today;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final m = movement;
    final day = toBranchDate(m.occurredUtc, defaultTimeZone);
    final when = day == today
        ? 'bugün ${formatTime(m.occurredUtc, defaultTimeZone)}'
        : inlineDay(day, today);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movementTitle(m),
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  [?m.byName, when].join(' · '),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Text(
            signed(m.delta),
            style: OmvilaYazi.govdeGuclu.copyWith(
              color: m.delta > 0 ? r.basari : r.metin,
            ),
          ),
        ],
      ),
    );
  }
}
