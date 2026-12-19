import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_detail_screen.dart';
import 'package:omvila_isletme/features/products/presentation/product_edit_screen.dart';
import 'package:omvila_isletme/features/products/presentation/product_sell_screen.dart';
import 'package:omvila_isletme/features/products/presentation/stock_count_screen.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Stok rozeti (Stokta, Azaldı, Tükendi).
(String, TagTone) stockBadge(ProductStockStatus status) => switch (status) {
  ProductStockStatus.low => ('Azaldı', TagTone.uyari),
  ProductStockStatus.out_ => ('Tükendi', TagTone.hata),
  _ => ('Stokta', TagTone.notr),
};

/// Stok adedinin rengi (azalan uyarı, tükenen hata).
Color stockColor(BuildContext context, ProductStockStatus status) {
  final r = context.omvilaRenkler;
  return switch (status) {
    ProductStockStatus.low => r.uyari,
    ProductStockStatus.out_ => r.hata,
    _ => r.metin,
  };
}

/// Ürünler (Urunler, UrunlerBos, Dilim 11): seçili şubenin stoğu, dört blok,
/// ad veya barkod araması, Azalan / Tükendi / Arşiv süzgeci. "Stok sayımı"
/// `stock.manage`, "Ürün ekle" `product.manage`, "Ürün sat"
/// `payment.collect`. Ürün yalnız salonda satılır.
class ProductsScreen extends ConsumerStatefulWidget {
  /// Ürünler.
  const new({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsState();
}

class _ProductsState extends ConsumerState<ProductsScreen> {
  ProductFilter _filter = ProductFilter.all;
  String _q = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) {
        setState(() => _q = text.trim());
      }
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) {
      ref.invalidate(productsProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authControllerProvider).value;
    final branch = ref.watch(currentBranchProvider);
    if (session == null || branch == null) {
      return const SizedBox.shrink();
    }

    final query = (branchId: branch.id, filter: _filter, q: _q);
    final async = ref.watch(productsProvider(query));
    final page = async.value;
    final r = context.omvilaRenkler;
    final canSell = session.can('payment.collect');
    Widget action(String tooltip, IconData icon, Widget screen) =>
        IconButton.filled(
          tooltip: tooltip,
          onPressed: () => _open(screen),
          style: IconButton.styleFrom(
            backgroundColor: r.metin,
            foregroundColor: r.zemin,
            fixedSize: const Size(44, 44),
          ),
          icon: Icon(icon, size: 20),
        );
    final empty = page != null && _isNever(page);
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => ref.refresh(productsProvider(query).future),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk2,
              OmvilaBosluk.bosluk4,
              OmvilaBosluk.bosluk8,
            ),
            children: [
              ScreenTitle(
                title: 'Ürünler',
                eyebrow: '${branch.name} · stok bu şube için',
                showBack: true,
                trailing: empty
                    ? null
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: OmvilaBosluk.bosluk2,
                        children: [
                          if (session.can('stock.manage'))
                            action(
                              'Stok sayımı',
                              LucideIcons.listChecks,
                              StockCountScreen(branch: branch),
                            ),
                          if (session.can('product.manage'))
                            action(
                              'Ürün ekle',
                              LucideIcons.plus,
                              ProductEditScreen(branch: branch),
                            ),
                        ],
                      ),
              ),
              const SizedBox(height: OmvilaBosluk.bosluk4),
              if (page != null)
                if (empty)
                  _empty(session.can('product.manage'), branch)
                else
                  ..._content(context, page, branch)
              else if (async.hasError)
                LoadError(
                  title: 'Ürünler yüklenemedi',
                  error: async.error,
                  icon: LucideIcons.package,
                  onRetry: () => ref.invalidate(productsProvider(query)),
                )
              else
                const Loading(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: canSell && page != null && !empty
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
                  etiket: 'Ürün sat',
                  ikon: LucideIcons.receipt,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  onPressed: () => _open(ProductSellScreen(branch: branch)),
                ),
              ),
            )
          : null,
    );
  }

  bool _isNever(ProductPage page) =>
      page.items.isEmpty &&
      _q.isEmpty &&
      _filter == ProductFilter.all &&
      page.summary.activeCount == 0;

  Widget _empty(bool canAdd, BranchRef branch) => SurfaceCard(
    padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
    child: OmvilaBosDurum(
      ikon: LucideIcons.package,
      baslik: 'Henüz ürün yok',
      aciklama:
          'Salonda sattığınız şampuan, maske gibi ürünleri ekleyin; stok her '
          'şube için ayrı tutulur, satışta kendiliğinden düşer.',
      eylemEtiketi: canAdd ? 'Ürün ekle' : null,
      eylemIkonu: LucideIcons.plus,
      onEylem: canAdd ? () => _open(ProductEditScreen(branch: branch)) : null,
    ),
  );

  List<Widget> _content(
    BuildContext context,
    ProductPage page,
    BranchRef branch,
  ) {
    final r = context.omvilaRenkler;
    final s = page.summary;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final counted = s.lastCountedUtc;
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Expanded(child: a),
          Expanded(child: b),
        ],
      ),
    );
    return [
      pair(
        BentoBlok(
          ton: BentoTonu.marka,
          ustEtiket: 'Aktif ürün',
          deger: '${s.activeCount}',
          aciklama: 'stokta ${units(s.stockQuantity)}',
        ),
        BentoBlok(
          ton: BentoTonu.yuzey,
          ustEtiket: 'Bu ay satılan',
          deger: units(s.soldThisMonthQuantity),
          aciklama: formatMoney(s.soldThisMonthAmount.amountMinor),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      pair(
        BentoBlok(
          ton: BentoTonu.kum,
          ustEtiket: 'Azalan stok',
          deger: '${s.lowStockCount}',
          aciklama: s.outOfStockCount > 0
              ? '${s.outOfStockCount} ürün tükendi'
              : 'eşiğin altında',
        ),
        BentoBlok(
          ton: BentoTonu.yuzey,
          ustEtiket: 'Son sayım',
          deger: counted == null
              ? '—'
              : relativeDay(toBranchDate(counted, defaultTimeZone), today),
          aciklama: counted == null
              ? 'henüz sayılmadı'
              : s.lastCountedByName ?? '',
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      TextField(
        onChanged: _onSearch,
        decoration: const InputDecoration(
          hintText: 'Ürün adı veya barkod',
          prefixIcon: Icon(LucideIcons.search, size: 20),
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: OmvilaBosluk.bosluk2,
          children: [
            for (final f in ProductFilter.values)
              SelectChip(
                label: filterLabel(f, s),
                selected: _filter == f,
                onTap: () => setState(() => _filter = f),
              ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      if (page.items.isEmpty)
        SurfaceCard(
          padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.package,
            ikonTonu: BosDurumIkonTonu.notr,
            baslik: _q.isEmpty ? 'Bu süzgeçte ürün yok' : '"$_q" ile ürün yok',
            aciklama:
                'Ürünler adı, ürün markası ve şube stoğuyla burada '
                'görünür.',
          ),
        )
      else
        SurfaceCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (final (i, p) in page.items.indexed) ...[
                if (i > 0) Divider(height: 1, color: r.cizgi),
                _ProductRow(
                  product: p,
                  onTap: () => _open(
                    ProductDetailScreen(branch: branch, productId: p.id),
                  ),
                ),
              ],
            ],
          ),
        ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'Ürün yalnız salonda satılır; fiş ve faturayı kendi kasanızdan '
        'kesersiniz.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

class _ProductRow extends StatelessWidget {
  const new({required this.product, required this.onTap});

  final ProductSummary product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = product;
    final (badge, tone) = stockBadge(p.stockStatus);
    return InkWell(
      onTap: onTap,
      child: Padding(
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
                    p.name,
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    [
                      ?p.manufacturer,
                      formatMoney(p.price.amountMinor),
                    ].join(' · '),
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
                  units(p.stockQuantity),
                  style: OmvilaYazi.govdeGuclu.copyWith(
                    color: stockColor(context, p.stockStatus),
                  ),
                ),
                if (p.isActive)
                  TagPill(badge, tone: tone)
                else
                  const TagPill('Arşivde', tone: TagTone.notr),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
