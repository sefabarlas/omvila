import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Ürün satırları (UrunSat, OdemeAlUrun): ad veya barkodla arama, adet − / +,
/// satır tutarı ve kaldır. Stoktan fazla adet satılabilir; satırın altında
/// uyarı çıkar, stok eksiye düşer (engellemez).
class ProductLinesEditor extends ConsumerStatefulWidget {
  /// Satırlar.
  const new({
    required this.branchId,
    required this.lines,
    required this.onChanged,
    this.enabled = true,
    super.key,
  });

  /// Satış şubesi (stok bu şubenin).
  final String branchId;

  /// Satırlar.
  final List<ProductLine> lines;

  /// Satırlar değişti.
  final ValueChanged<List<ProductLine>> onChanged;

  /// Gönderilirken kapalı.
  final bool enabled;

  @override
  ConsumerState<ProductLinesEditor> createState() => _LinesState();
}

class _LinesState extends ConsumerState<ProductLinesEditor> {
  static const _maxMatches = 6;
  final _search = TextEditingController();
  String _q = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) {
        setState(() => _q = text.trim());
      }
    });
  }

  void _add(ProductSummary p) {
    _debounce?.cancel();
    _search.clear();
    setState(() => _q = '');
    widget.onChanged(addLine(widget.lines, p));
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final query = (branchId: widget.branchId, filter: ProductFilter.all, q: _q);
    final search = _q.isEmpty ? null : ref.watch(productsProvider(query));
    final matches = [
      for (final p in search?.value?.items ?? const <ProductSummary>[])
        if (p.isActive) p,
    ].take(_maxMatches).toList();
    final secondary = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _search,
          enabled: widget.enabled,
          onChanged: _onSearch,
          onSubmitted: (text) {
            final typed = text.trim();
            final exact =
                matches.where((p) => p.barcode == typed).firstOrNull ??
                (matches.length == 1 ? matches.first : null);
            if (exact != null) {
              _add(exact);
            }
          },
          decoration: const InputDecoration(
            hintText: 'Ürün adı veya barkodla ekle',
            prefixIcon: Icon(LucideIcons.search, size: 20),
          ),
        ),
        if (_q.isNotEmpty && search != null && search.hasValue)
          Material(
            color: r.zeminYukseltilmis,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (matches.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
                    child: Text('"$_q" ile ürün yok', style: secondary),
                  ),
                for (final p in matches)
                  ListTile(
                    title: Text(
                      p.name,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    subtitle: Text(
                      '${formatMoney(p.price.amountMinor)} · '
                      'stokta ${p.stockQuantity}',
                      style: secondary,
                    ),
                    trailing: Icon(LucideIcons.plus, color: r.metinMarka),
                    onTap: () => _add(p),
                  ),
              ],
            ),
          ),
        for (final l in widget.lines)
          _LineRow(
            line: l,
            enabled: widget.enabled,
            onQuantity: (n) =>
                widget.onChanged(setQuantity(widget.lines, l.product.id, n)),
            onRemove: () => widget.onChanged([
              for (final x in widget.lines)
                if (x.product.id != l.product.id) x,
            ]),
          ),
      ],
    );
  }
}

class _LineRow extends StatelessWidget {
  const new({
    required this.line,
    required this.enabled,
    required this.onQuantity,
    required this.onRemove,
  });

  final ProductLine line;
  final bool enabled;
  final ValueChanged<int> onQuantity;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = line.product;
    final n = line.quantity;
    Widget step(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton.outlined(
          tooltip: tooltip,
          onPressed: enabled ? onTap : null,
          style: IconButton.styleFrom(
            side: BorderSide(color: r.cizgiGuclu),
            fixedSize: const Size(40, 40),
            minimumSize: const Size(40, 40),
          ),
          icon: Icon(icon, size: 18),
        );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk3),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: r.cizgi)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      '${formatMoney(p.price.amountMinor)} · '
                      'stokta ${p.stockQuantity}',
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                    if (n > p.stockQuantity)
                      Text(
                        'Stokta görünmüyor; satış kaydedilir, stok eksiye '
                        'düşer.',
                        style: OmvilaYazi.ikincil.copyWith(
                          color: r.uyari,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: '${p.name} satırını kaldır',
                onPressed: enabled ? onRemove : null,
                icon: Icon(LucideIcons.x, size: 20, color: r.metinIkincil),
              ),
            ],
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              step(
                LucideIcons.minus,
                '${p.name} adedini azalt',
                n > 1 ? () => onQuantity(n - 1) : null,
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$n',
                  textAlign: TextAlign.center,
                  semanticsLabel: '${p.name} adedi $n',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              step(
                LucideIcons.plus,
                '${p.name} adedini artır',
                n < maxLineQuantity ? () => onQuantity(n + 1) : null,
              ),
              const Spacer(),
              Text(
                formatMoney(line.totalMinor),
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
