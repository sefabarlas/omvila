import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart'
    show firstNameOf;
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/cash/presentation/cash_format.dart'
    show paymentMethodLabel;
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// İade edilebilir adet: satılan − önceden iade edilen.
int returnable(ProductSaleLineView l) => l.quantity - l.returnedQuantity;

/// Ürün iadesi (UrunIade, Dilim 11): Kasa'da ürün satırına dokununca açılır.
/// Satılan ürünler (adet seçilir), "Stoka geri ekle" (varsayılan açık),
/// iade nedeni (zorunlu). Parayı salon geri verir; OMVILA tahsilatı iade
/// olarak işaretler, ürün primi geri alınır. İzin: `payment.collect`.
/// Kaydedilirse true.
class ProductReturnSheet extends ConsumerWidget {
  /// Alt sayfa.
  const new({required this.productSaleId, super.key});

  /// Satış.
  final String productSaleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(productSaleProvider(productSaleId));
    final sale = async.value;
    if (sale != null) {
      return _ReturnForm(sale: sale);
    }

    return async.hasError
        ? LoadError(
            title: 'Satış yüklenemedi',
            error: async.error,
            icon: LucideIcons.package,
            onRetry: () => ref.invalidate(productSaleProvider(productSaleId)),
          )
        : const Loading();
  }
}

class _ReturnForm extends ConsumerStatefulWidget {
  const new({required this.sale});

  final ProductSaleDetail sale;

  @override
  ConsumerState<_ReturnForm> createState() => _ReturnState();
}

class _ReturnState extends ConsumerState<_ReturnForm> {
  late final List<ProductSaleLineView> _open = [
    for (final l in widget.sale.lines)
      if (returnable(l) > 0) l,
  ];
  late final Map<String, int> _picked = {
    if (_open.length == 1) _open.first.id: returnable(_open.first),
  };
  final _reason = TextEditingController();
  bool _restock = true;
  bool _busy = false;
  bool _showErrors = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  List<ProductSaleLineView> get _chosen => [
    for (final l in _open)
      if ((_picked[l.id] ?? 0) > 0) l,
  ];

  Future<void> _submit(int amountMinor) async {
    final chosen = _chosen;
    setState(() => _showErrors = true);
    if (chosen.isEmpty || _reason.text.trim().isEmpty) {
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(productActionsProvider)
          .returnProducts(
            widget.sale,
            ProductReturnRequest(
              lines: [
                for (final l in chosen)
                  ProductReturnLineRequest(
                    lineId: l.id,
                    quantity: _picked[l.id]!,
                  ),
              ],
              restock: _restock,
              reason: _reason.text.trim(),
            ),
          );
      ref.invalidate(productSaleProvider(widget.sale.id));
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'İade kaydedildi; ${formatMoney(amountMinor)} iade olarak '
            'işaretlendi.',
          ),
        ),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      setState(
        () => _error = e.status == 412
            ? 'Satış bu arada değişti. Pencereyi kapatıp yeniden açın.'
            : errorMessage(e.code),
      );
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final sale = widget.sale;
    final today = branchToday(ref.watch(clockProvider), defaultTimeZone);
    final day = toBranchDate(sale.soldUtc, defaultTimeZone);
    final methods = {for (final p in sale.payments) p.method};
    final method = methods.length == 1
        ? paymentMethodLabel(methods.first)
        : null;
    final chosen = _chosen;
    final amountMinor = chosen.fold(
      0,
      (sum, l) => sum + l.unitPrice.amountMinor * _picked[l.id]!,
    );
    final branches =
        ref.watch(authControllerProvider).value?.branches ?? const [];
    final branchName = branches
        .where((b) => b.id == sale.branchId)
        .firstOrNull
        ?.name;
    final stockLabel = branchName == null ? 'Şube stoğu' : '$branchName stoku';
    final secondary = OmvilaYazi.ikincil.copyWith(color: r.metinIkincil);
    final error = _error;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Ürün iadesi',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        SurfaceCard(
          color: r.zeminIkincil,
          child: Row(
            spacing: OmvilaBosluk.bosluk3,
            children: [
              InitialsAvatar(
                name: sale.customer?.fullName ?? 'Müşterisiz satış',
                size: 36,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.customer?.fullName ?? 'Müşterisiz satış',
                      style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                    ),
                    Text(
                      [
                        [
                          inlineDay(day, today),
                          formatTime(sale.soldUtc, defaultTimeZone),
                        ].join(' '),
                        ?method,
                        if (sale.sellerName case final s?)
                          'satan ${firstNameOf(s)}',
                      ].join(' · '),
                      style: secondary,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        if (_open.isEmpty)
          Text('Bu satışın bütün ürünleri iade edildi.', style: secondary)
        else ...[
          const SectionLabel('İade edilecek ürünler'),
          for (final l in _open)
            _LineChoice(
              line: l,
              picked: _picked[l.id] ?? 0,
              onChanged: _busy
                  ? null
                  : (n) => setState(() {
                      _error = null;
                      _picked[l.id] = n;
                    }),
            ),
          if (_showErrors && chosen.isEmpty)
            Text(
              'İade edilecek ürünü seçin.',
              style: OmvilaYazi.ikincil.copyWith(color: r.hata),
            ),
          Divider(height: 1, color: r.cizgi),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              'Stoka geri ekle',
              style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
            ),
            subtitle: Text(
              'Açılmış veya hasarlı üründe kapatın; stok değişmez.',
              style: secondary,
            ),
            value: _restock,
            thumbIcon: switchThumbIcon,
            onChanged: _busy ? null : (v) => setState(() => _restock = v),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          LabeledField(
            label: 'İade nedeni',
            child: TextField(
              controller: _reason,
              maxLength: 200,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                counterText: '',
                hintText: 'Saçına uymadı',
                errorText: _showErrors && _reason.text.trim().isEmpty
                    ? 'İade nedenini yazın.'
                    : null,
              ),
            ),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk3),
          LabelValueRows(
            rows: [
              if (_restock)
                for (final l in chosen)
                  if (ref
                          .watch(
                            productProvider((
                              branchId: sale.branchId,
                              productId: l.productId,
                            )),
                          )
                          .value
                      case final p?)
                    LabelValue(
                      chosen.length > 1
                          ? '${l.name} · $stockLabel'
                          : stockLabel,
                      '${p.stockQuantity} → '
                      '${units(p.stockQuantity + _picked[l.id]!)}',
                    ),
              LabelValue(
                'İade tutarı',
                [formatMoney(amountMinor), ?method].join(' · '),
                strong: true,
              ),
            ],
          ),
          Text(
            'Parayı müşteriye salonunuz geri verir; OMVILA tahsilatı iade '
            'olarak işaretler. Ürün primi geri alınır. Hizmet ödemesi bu '
            'ekrandan değişmez.',
            style: secondary,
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
            etiket: amountMinor > 0
                ? '${formatMoney(amountMinor)} iadeyi kaydet'
                : 'İadeyi kaydet',
            tamGenislik: true,
            boyut: OmvilaButonBoyutu.lg,
            yukleniyor: _busy,
            onPressed: _busy ? null : () => _submit(amountMinor),
          ),
        ],
      ],
    );
  }
}

class _LineChoice extends StatelessWidget {
  const new({
    required this.line,
    required this.picked,
    required this.onChanged,
  });

  final ProductSaleLineView line;
  final int picked;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final l = line;
    final max = returnable(l);
    final change = onChanged;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk2),
      child: Row(
        spacing: OmvilaBosluk.bosluk2,
        children: [
          Checkbox(
            value: picked > 0,
            semanticLabel: l.name,
            onChanged: change == null
                ? null
                : (on) => change((on ?? false) ? max : 0),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.name,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  [
                    '${l.quantity} adet satıldı',
                    formatMoney(l.unitPrice.amountMinor),
                    if (l.returnedQuantity > 0)
                      '${l.returnedQuantity} iade edildi',
                  ].join(' · '),
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          if (max > 1) ...[
            IconButton(
              tooltip: '${l.name} iade adedini azalt',
              onPressed: change != null && picked > 1
                  ? () => change(picked - 1)
                  : null,
              icon: const Icon(LucideIcons.minus, size: 18),
            ),
            Text(
              '$picked',
              style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
            ),
            IconButton(
              tooltip: '${l.name} iade adedini artır',
              onPressed: change != null && picked < max
                  ? () => change(picked + 1)
                  : null,
              icon: const Icon(LucideIcons.plus, size: 18),
            ),
          ],
        ],
      ),
    );
  }
}
