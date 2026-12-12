import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Sayım bütün aktif ürünleri ister: sonraki sayfalar da yüklenir.
final FutureProviderFamily<(List<ProductSummary>, ProductListSummary), String>
countProductsProvider = FutureProvider.autoDispose
    .family<(List<ProductSummary>, ProductListSummary), String>((
      ref,
      branchId,
    ) async {
      final sales = ref.watch(apiProvider).getManageSalesApi();
      final items = <ProductSummary>[];
      String? cursor;
      ProductListSummary? summary;
      do {
        try {
          final page = (await sales.manageListProducts(
            branchId: branchId,
            filter: ProductListFilter.all,
            cursor: cursor,
          )).data!;
          items.addAll(page.items.where((p) => p.isActive));
          summary ??= page.summary;
          cursor = page.nextCursor;
        } on DioException catch (e) {
          throw ApiProblem.fromDioException(e);
        }
      } while (cursor != null);
      return (items, summary);
    });

/// Stok sayımı (StokSayimi, Dilim 11): şubenin aktif ürünleri "sistemde"
/// adediyle; salon saydığı adedi girer. Boş satır sayılmamış sayılır ve
/// gönderilmez; fark olan ürünlere sunucu sayım düzeltmesi yazar. İzin:
/// `stock.manage`.
class StockCountScreen extends ConsumerStatefulWidget {
  /// Sayım.
  const new({required this.branch, super.key});

  /// Sayılan şube.
  final BranchRef branch;

  @override
  ConsumerState<StockCountScreen> createState() => _CountState();
}

class _CountState extends ConsumerState<StockCountScreen> {
  final String _key = newIdempotencyKey();
  final _counted = <String, TextEditingController>{};
  bool _busy = false;

  @override
  void dispose() {
    for (final c in _counted.values) {
      c.dispose();
    }

    super.dispose();
  }

  TextEditingController _field(String id) =>
      _counted.putIfAbsent(id, TextEditingController.new);

  List<(ProductSummary, int)> _lines(List<ProductSummary> products) => [
    for (final p in products)
      if (int.tryParse(_counted[p.id]?.text.trim() ?? '') case final n?) (p, n),
  ];

  Future<void> _submit(List<(ProductSummary, int)> lines) async {
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final result = await ref
          .read(productActionsProvider)
          .count(
            StockCountRequest(
              branchId: widget.branch.id,
              lines: [
                for (final (p, n) in lines)
                  StockCountLineRequest(productId: p.id, countedQuantity: n),
              ],
            ),
            idempotencyKey: _key,
          );
      final fixed = result.lines.where((l) => l.delta != 0).length;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            fixed > 0
                ? 'Sayım kaydedildi; $fixed ürüne sayım düzeltmesi yazıldı.'
                : 'Sayım kaydedildi; fark yok.',
          ),
        ),
      );
      navigator.pop();
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(countProductsProvider(widget.branch.id));
    final data = async.value;
    final lines = data == null
        ? const <(ProductSummary, int)>[]
        : _lines(data.$1);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk8,
          ),
          children: [
            ScreenTitle(
              title: 'Stok sayımı',
              eyebrow: 'Ürünler · ${widget.branch.name}',
              showBack: true,
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            if (data != null)
              ..._content(context, data.$1, data.$2, lines)
            else if (async.hasError)
              LoadError(
                title: 'Ürünler yüklenemedi',
                error: async.error,
                icon: LucideIcons.package,
                onRetry: () =>
                    ref.invalidate(countProductsProvider(widget.branch.id)),
              )
            else
              const Loading(),
          ],
        ),
      ),
      bottomNavigationBar: data == null || data.$1.isEmpty
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: OmvilaButon(
                  etiket: 'Sayımı kaydet',
                  ikon: LucideIcons.check,
                  boyut: OmvilaButonBoyutu.lg,
                  tamGenislik: true,
                  yukleniyor: _busy,
                  onPressed: lines.isEmpty || _busy
                      ? null
                      : () => _submit(lines),
                ),
              ),
            ),
    );
  }

  List<Widget> _content(
    BuildContext context,
    List<ProductSummary> products,
    ProductListSummary summary,
    List<(ProductSummary, int)> lines,
  ) {
    final r = context.omvilaRenkler;
    if (products.isEmpty) {
      return [
        const SurfaceCard(
          padding: EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk6),
          child: OmvilaBosDurum(
            ikon: LucideIcons.package,
            baslik: 'Sayılacak ürün yok',
            aciklama: 'Sayım aktif ürünlerle yapılır; önce ürün ekleyin.',
          ),
        ),
      ];
    }

    final deltas = [for (final (p, n) in lines) n - p.stockQuantity];
    final missing = deltas.where((d) => d < 0).fold(0, (s, d) => s + d);
    final extra = deltas.where((d) => d > 0).fold(0, (s, d) => s + d);
    final counted = summary.lastCountedUtc;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    return [
      SurfaceCard(
        child: LabelValueRows(
          rows: [
            LabelValue('Sayılan ürün', '${lines.length} / ${products.length}'),
            LabelValue(
              'Düzeltilecek',
              '${deltas.where((d) => d != 0).length} ürün',
            ),
            LabelValue(
              'Eksik',
              missing == 0 ? '—' : '${signed(missing)} adet',
              valueColor: missing == 0 ? null : r.hata,
            ),
            LabelValue(
              'Fazla',
              extra == 0 ? '—' : '${signed(extra)} adet',
              valueColor: extra == 0 ? null : r.basari,
            ),
            LabelValue(
              'Son sayım',
              counted == null
                  ? 'Henüz yok'
                  : [
                      relativeDay(
                        toBranchDate(counted, defaultTimeZone),
                        today,
                      ),
                      ?summary.lastCountedByName,
                    ].join(' · '),
            ),
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk4),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (i, p) in products.indexed) ...[
              if (i > 0) Divider(height: 1, color: r.cizgi),
              _CountRow(
                product: p,
                controller: _field(p.id),
                onChanged: () => setState(() {}),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'Raftaki adedi girin; fark olan ürünlere sayım düzeltmesi yazılır. '
        'Boş bıraktığınız satır sayılmamış sayılır ve değişmez.',
        style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
      ),
    ];
  }
}

class _CountRow extends StatelessWidget {
  const new({
    required this.product,
    required this.controller,
    required this.onChanged,
  });

  final ProductSummary product;
  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = product;
    final n = int.tryParse(controller.text.trim());
    final delta = n == null ? null : n - p.stockQuantity;
    final (diff, color) = switch (delta) {
      null => ('sayılmadı', r.metinIkincil),
      0 => ('—', r.metinIkincil),
      final d => (signed(d), d < 0 ? r.hata : r.basari),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk2,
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
                  'sistemde ${units(p.stockQuantity)}',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          Text(
            diff,
            style: OmvilaYazi.ikincil.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(
            width: 72,
            child: Semantics(
              label: '${p.name} sayılan adet',
              child: TextField(
                controller: controller,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                onChanged: (_) => onChanged(),
                decoration: const InputDecoration(hintText: '—', isDense: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
