import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Stok girişi ve stoktan düş (StokHareketi, StokDus, Dilim 11): adet,
/// isteğe bağlı not, çıkışta neden (Salonda kullanıldı, Fire). Satış ve iade
/// stoka kendiliğinden yazılır. İzin: `stock.manage`. Kaydedilirse true.
class StockMovementSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({
    required this.product,
    required this.branch,
    required this.inbound,
    super.key,
  });

  /// Ürün (şube stoğuyla).
  final ProductDetail product;

  /// Şube.
  final BranchRef branch;

  /// "Stok girişi" seçili açılır; değilse "Stoktan düş".
  final bool inbound;

  @override
  ConsumerState<StockMovementSheet> createState() => _MovementState();
}

class _MovementState extends ConsumerState<StockMovementSheet> {
  final String _key = newIdempotencyKey();
  late bool _inbound = widget.inbound;
  StockMovementRequestKindEnum _reason = StockMovementRequestKindEnum.consumed;
  late final _quantity = TextEditingController(text: _inbound ? '' : '1');
  final _note = TextEditingController();
  bool _busy = false;
  bool _showErrors = false;
  String? _error;

  @override
  void dispose() {
    _quantity.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _value => int.tryParse(_quantity.text.trim());

  bool get _invalid {
    final v = _value;
    return v == null || v < 1 || v > maxMovementQuantity;
  }

  Future<void> _submit() async {
    if (_invalid) {
      setState(() => _showErrors = true);
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = _note.text.trim();
    try {
      await ref
          .read(productActionsProvider)
          .move(
            widget.product.id,
            StockMovementRequest(
              branchId: widget.branch.id,
              kind: _inbound ? StockMovementRequestKindEnum.received : _reason,
              quantity: _value!,
              note: note.isEmpty ? null : note,
            ),
            idempotencyKey: _key,
          );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _inbound ? 'Stok girişi kaydedildi.' : 'Stoktan düşüldü.',
          ),
        ),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(() => _error = errorMessage(e.code));
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final p = widget.product;
    final branch = widget.branch.name;
    final v = _invalid ? 0 : _value!;
    final after = p.stockQuantity + (_inbound ? v : -v);
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Stok hareketi',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: Row(
            spacing: OmvilaBosluk.bosluk3,
            children: [
              Icon(LucideIcons.package, color: r.metinMarka),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      p.name,
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    Text(
                      '$branch stoku ${units(p.stockQuantity)}',
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaSegment<bool>(
          ogeler: const [
            OmvilaSegmentOgesi(true, 'Stok girişi'),
            OmvilaSegmentOgesi(false, 'Stoktan düş'),
          ],
          secili: _inbound,
          onSecildi: (value) => setState(() => _inbound = value),
        ),
        if (!_inbound) ...[
          const SizedBox(height: OmvilaBosluk.bosluk4),
          const SectionLabel('Neden'),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Wrap(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              for (final (kind, label) in const [
                (StockMovementRequestKindEnum.consumed, 'Salonda kullanıldı'),
                (StockMovementRequestKindEnum.damaged, 'Fire'),
              ])
                SelectChip(
                  label: label,
                  selected: _reason == kind,
                  onTap: () => setState(() => _reason = kind),
                ),
            ],
          ),
        ],
        const SizedBox(height: OmvilaBosluk.bosluk4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              child: LabeledField(
                label: 'Adet',
                child: TextField(
                  controller: _quantity,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    errorText: _showErrors && _invalid
                        ? 'Adet 1 ile $maxMovementQuantity arasında olmalı.'
                        : null,
                    errorMaxLines: 3,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: LabeledField(
                label: 'Not',
                child: TextField(
                  controller: _note,
                  maxLength: 200,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: _inbound
                        ? 'Tedarikçi teslimatı'
                        : 'Örn. boya işleminde',
                    helperText: 'İsteğe bağlı',
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabelValueRows(
          dense: true,
          rows: [
            LabelValue('$branch stoku', '${p.stockQuantity} → ${units(after)}'),
          ],
        ),
        if (_inbound)
          Text(
            'Satış ve iade stoka kendiliğinden yazılır.',
            style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
          ),
        if (error != null) ...[
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: OmvilaYazi.ikincil.copyWith(color: r.hata),
            ),
          ),
        ],
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: _inbound ? 'Girişi kaydet' : 'Stoktan düş',
          tamGenislik: true,
          boyut: OmvilaButonBoyutu.lg,
          yukleniyor: _busy,
          onPressed: _busy ? null : _submit,
        ),
      ],
    );
  }
}
