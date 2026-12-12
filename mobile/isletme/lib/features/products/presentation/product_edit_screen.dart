import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Ürün ekle ve düzenle (UrunEkle, Dilim 11): ad, ürün markası, barkod,
/// satış fiyatı (marka geneli), satış primi (boşsa personelin oranı), azalma
/// eşiği; eklerken bu şubenin başlangıç stoku. İzin: `product.manage`.
class ProductEditScreen extends ConsumerStatefulWidget {
  /// Ekle (product null) veya düzenle.
  const new({required this.branch, this.product, super.key});

  /// Başlangıç stokunun şubesi.
  final BranchRef branch;

  /// Düzenlenen ürün.
  final ProductDetail? product;

  @override
  ConsumerState<ProductEditScreen> createState() => _EditState();
}

class _EditState extends ConsumerState<ProductEditScreen> {
  final String _key = newIdempotencyKey();
  late final ProductDetail? _p = widget.product;
  late final _name = TextEditingController(text: _p?.name);
  late final _manufacturer = TextEditingController(text: _p?.manufacturer);
  late final _barcode = TextEditingController(text: _p?.barcode);
  late final _price = TextEditingController(
    text: _p == null ? '' : moneyInputValue(_p.price.amountMinor),
  );
  late final _percent = TextEditingController(
    text: switch (_p?.saleCommissionPercent) {
      final v? => v == v.roundToDouble() ? '${v.round()}' : '$v',
      null => '',
    }.replaceAll('.', ','),
  );
  late final _threshold = TextEditingController(
    text: '${_p?.lowStockThreshold ?? defaultLowStockThreshold}',
  );
  final _initial = TextEditingController();
  bool _showErrors = false;
  bool _busy = false;
  Map<String, String> _server = const {};

  @override
  void dispose() {
    for (final c in [
      _name,
      _manufacturer,
      _barcode,
      _price,
      _percent,
      _threshold,
      _initial,
    ]) {
      c.dispose();
    }

    super.dispose();
  }

  num? get _percentValue {
    final t = _percent.text.trim();
    return t.isEmpty ? null : num.tryParse(t.replaceAll(',', '.'));
  }

  Map<String, String> _local() {
    final price = parseMoneyInput(_price.text);
    final percentText = _percent.text.trim();
    final percent = _percentValue;
    final initialText = _initial.text.trim();
    final initial = initialText.isEmpty ? 0 : int.tryParse(initialText);
    return {
      if (_name.text.trim().isEmpty) 'name': 'Ürün adını yazın.',
      if (price == null || price <= 0) 'price': 'Fiyatı yazın: 420',
      if (percentText.isNotEmpty &&
          (percent == null || percent < 0 || percent > 100))
        'percent': 'Oran 0 ile 100 arasında olmalı.',
      if (int.tryParse(_threshold.text.trim()) == null)
        'threshold': 'Eşiği tam sayı yazın: 3',
      if (initial == null || initial > maxMovementQuantity)
        'initial': 'Adet 0 ile $maxMovementQuantity arasında olmalı.',
    };
  }

  String? _error(String field, Map<String, String> local) =>
      (_showErrors ? local[field] : null) ?? _server[field];

  Future<void> _submit() async {
    final local = _local();
    setState(() {
      _showErrors = true;
      _server = const {};
    });
    if (local.isNotEmpty) {
      return;
    }

    String? optional(TextEditingController c) =>
        c.text.trim().isEmpty ? null : c.text.trim();
    final price = Money(
      amountMinor: parseMoneyInput(_price.text)!,
      currency: MoneyCurrencyEnum.TRY,
    );
    final threshold = int.parse(_threshold.text.trim());
    final initial = int.tryParse(_initial.text.trim()) ?? 0;
    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final actions = ref.read(productActionsProvider);
    try {
      final p = _p;
      final saved = p == null
          ? await actions.create(
              ProductCreateRequest(
                name: _name.text.trim(),
                manufacturer: optional(_manufacturer),
                barcode: optional(_barcode),
                price: price,
                saleCommissionPercent: _percentValue,
                lowStockThreshold: threshold,
                initialStock: initial > 0
                    ? ProductInitialStock(
                        branchId: widget.branch.id,
                        quantity: initial,
                      )
                    : null,
              ),
              idempotencyKey: _key,
            )
          : await actions.update(
              (id: p.id, version: p.version),
              widget.branch.id,
              ProductUpdateRequest(
                name: _name.text.trim(),
                manufacturer: optional(_manufacturer),
                barcode: optional(_barcode),
                price: price,
                saleCommissionPercent: _percentValue,
                lowStockThreshold: threshold,
              ),
            );
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            p == null ? '${saved.name} eklendi.' : 'Değişiklikler kaydedildi.',
          ),
        ),
      );
      navigator.pop();
    } on ApiProblem catch (e) {
      String? taken(String field, String message) =>
          (e.errors[field] ?? const []).contains('already_exists')
          ? message
          : null;
      final server = {
        'name': ?taken('name', 'Bu adda bir ürün zaten var.'),
        'barcode': ?taken('barcode', 'Bu barkodla bir ürün zaten var.'),
      };
      if (server.isEmpty) {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      }

      setState(() => _server = server);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final local = _local();
    final editing = _p != null;
    Widget field(
      String label,
      TextEditingController controller, {
      String? error,
      String? hint,
      String? helper,
      String? prefix,
      TextInputType? keyboard,
      bool digits = false,
    }) => LabeledField(
      label: label,
      child: TextField(
        controller: controller,
        keyboardType: keyboard,
        inputFormatters: digits
            ? [FilteringTextInputFormatter.digitsOnly]
            : null,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: hint,
          helperText: helper,
          helperMaxLines: 2,
          errorText: error,
          errorMaxLines: 3,
          prefixText: prefix,
        ),
      ),
    );
    Widget pair(Widget a, Widget b) => Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        Expanded(child: a),
        Expanded(child: b),
      ],
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Ürünü düzenle' : 'Ürün ekle'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            field(
              'Ürün adı',
              _name,
              hint: 'Onarıcı şampuan 250 ml',
              error: _error('name', local),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            pair(
              field('Ürün markası', _manufacturer, helper: 'İsteğe bağlı'),
              field(
                'Barkod',
                _barcode,
                helper: 'İsteğe bağlı',
                keyboard: TextInputType.number,
                error: _error('barcode', local),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            pair(
              field(
                'Satış fiyatı',
                _price,
                prefix: '₺ ',
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                error: _error('price', local),
              ),
              field(
                'Satış primi',
                _percent,
                prefix: '% ',
                hint: 'Personel oranı',
                helper: 'Boşsa personelin oranı',
                keyboard: const TextInputType.numberWithOptions(decimal: true),
                error: _error('percent', local),
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            pair(
              field(
                'Azalma eşiği',
                _threshold,
                helper: 'Stok bu adede inince Azaldı',
                keyboard: TextInputType.number,
                digits: true,
                error: _error('threshold', local),
              ),
              editing
                  ? const SizedBox.shrink()
                  : field(
                      'Başlangıç stoku · ${widget.branch.name}',
                      _initial,
                      hint: '0',
                      helper: 'adet',
                      keyboard: TextInputType.number,
                      digits: true,
                      error: _error('initial', local),
                    ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            SurfaceCard(
              color: r.zeminIkincil,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Icon(LucideIcons.info, size: 20, color: r.metinIkincil),
                  Expanded(
                    child: Text(
                      'Fiyat bütün şubelerde aynıdır. Stok her şube için ayrı '
                      'tutulur; öteki şubelerin stok girişini şube yöneticisi '
                      'yapar.',
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
          ),
          child: OmvilaButon(
            etiket: editing ? 'Değişiklikleri kaydet' : 'Ürünü ekle',
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ),
      ),
    );
  }
}
