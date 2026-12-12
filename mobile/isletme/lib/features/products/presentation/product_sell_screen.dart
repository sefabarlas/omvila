import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout.dart'
    show collectedMethods, methodLabel;
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_lines.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/customer_search_field.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Ayrıntıdaki ürünü satır olarak (aynı alanlar).
ProductSummary summaryOf(ProductDetail p) => ProductSummary(
  id: p.id,
  name: p.name,
  manufacturer: p.manufacturer,
  barcode: p.barcode,
  price: p.price,
  saleCommissionPercent: p.saleCommissionPercent,
  lowStockThreshold: p.lowStockThreshold,
  isActive: p.isActive,
  stockQuantity: p.stockQuantity,
  stockStatus: p.stockStatus,
  soldThisMonthQuantity: p.soldThisMonthQuantity,
  version: p.version,
);

class _Pay {
  new(this.method);

  CollectedPaymentMethod method;
  final amount = TextEditingController();
}

/// Ürün sat (UrunSat, Dilim 11): randevusuz satış; isteğe bağlı müşteri,
/// ürün satırları, isteğe bağlı satan personel (prim), ödeme yöntemi
/// ("İkinci ödeme ekle" ile bölünür). Satış bugünkü kasaya tahsilat olarak
/// yazılır, stoktan düşer. Uygulama ödeme almaz. İzin: `payment.collect`.
class ProductSellScreen extends ConsumerStatefulWidget {
  /// Satış.
  const new({
    required this.branch,
    this.initialProduct,
    this.customer,
    this.initialLines,
    super.key,
  });

  /// Satış şubesi.
  final BranchRef branch;

  /// Ürün ayrıntısından "Bu ürünü sat".
  final ProductDetail? initialProduct;

  /// Önceden seçili müşteri.
  final CustomerSummary? customer;

  /// Başlangıç satırları (golden).
  @visibleForTesting
  final List<ProductLine>? initialLines;

  @override
  ConsumerState<ProductSellScreen> createState() => _SellState();
}

class _SellState extends ConsumerState<ProductSellScreen> {
  String _key = newIdempotencyKey();
  late CustomerSummary? _customer = widget.customer;
  late List<ProductLine> _lines =
      widget.initialLines ??
      [if (widget.initialProduct case final p?) ProductLine(summaryOf(p), 1)];

  /// null: oturumdaki personel; '' : seçilmedi.
  String? _staffId;
  final _pays = [_Pay(CollectedPaymentMethod.cash)];
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final p in _pays) {
      p.amount.dispose();
    }

    super.dispose();
  }

  String? get _seller {
    final id =
        _staffId ?? ref.watch(authControllerProvider).value?.membership.staffId;
    return id == null || id.isEmpty ? null : id;
  }

  Future<void> _pickStaff(List<StaffSummary> staff) async {
    final picked = await pickChoice<String>(
      context,
      title: 'Satan personel',
      choices: [
        (value: '', label: 'Seçilmedi'),
        for (final s in staff) (value: s.id, label: s.fullName),
      ],
      selected: _seller ?? '',
    );
    if (picked != null) {
      setState(() => _staffId = picked);
    }
  }

  void _addPay(int total) {
    setState(() {
      _error = null;
      _pays.first.amount.text = moneyInputValue(total);
      _pays.add(_Pay(CollectedPaymentMethod.card));
    });
  }

  Future<void> _submit(int total) async {
    if (_lines.isEmpty) {
      setState(() => _error = 'En az bir ürün ekleyin.');
      return;
    }

    final amounts = _pays.length == 1
        ? [total]
        : [for (final p in _pays) parseMoneyInput(p.amount.text)];
    if (amounts.any((m) => m == null || m <= 0)) {
      setState(() => _error = 'Her ödeme için tutarı girin, ör. 450.');
      return;
    }

    final sum = amounts.fold(0, (s, m) => s + m!);
    if (sum != total) {
      setState(
        () => _error =
            'Ödemelerin toplamı (${formatMoney(sum)}) satış tutarıyla '
            '(${formatMoney(total)}) aynı olmalı.',
      );
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final sale = await ref
          .read(productActionsProvider)
          .sell(
            ProductSaleRequest(
              branchId: widget.branch.id,
              customerId: _customer?.id,
              sellerStaffId: _seller,
              lines: [for (final l in _lines) l.request],
              payments: [
                for (final (i, p) in _pays.indexed)
                  CompletionPayment(
                    method: p.method,
                    amount: Money(
                      amountMinor: amounts[i]!,
                      currency: MoneyCurrencyEnum.TRY,
                    ),
                  ),
              ],
            ),
            idempotencyKey: _key,
          );
      ref.invalidate(productsProvider);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Satış kaydedildi; ${formatMoney(sale.total.amountMinor)} '
            'kasaya işlendi.',
          ),
        ),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      if (e.status != 0) {
        _key = newIdempotencyKey();
      }

      setState(
        () => _error = e.errors.containsKey('sellerStaffId')
            ? 'Bu personel bu şubede çalışmıyor. Başka personel seçin.'
            : e.code == 'invalid_state_transition' ||
                  e.code == 'product_unavailable'
            ? 'Satırlardan biri arşivlenmiş. Kaldırıp yeniden ekleyin.'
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
    final total = linesTotalMinor(_lines);
    final staff = ref.watch(staffProvider(widget.branch.id)).value ?? const [];
    final seller = _seller;
    final sellerName = seller == null
        ? 'Seçilmedi'
        : staff.where((s) => s.id == seller).firstOrNull?.fullName ??
              'Seçilmedi';
    final error = _error;
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün sat'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const SectionLabel('Müşteri', trailing: 'isteğe bağlı'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _customerField(context),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Ürünler'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            ProductLinesEditor(
              branchId: widget.branch.id,
              lines: _lines,
              enabled: !_busy,
              onChanged: (lines) => setState(() {
                _error = null;
                _lines = lines;
              }),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk3),
            SurfaceCard(
              child: Column(
                children: [
                  InkWell(
                    onTap: _busy ? null : () => _pickStaff(staff),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: OmvilaBosluk.bosluk2,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Satan personel',
                              style: OmvilaYazi.govde.copyWith(
                                color: r.metinIkincil,
                              ),
                            ),
                          ),
                          Text(
                            sellerName,
                            style: OmvilaYazi.govdeGuclu.copyWith(
                              color: r.metin,
                            ),
                          ),
                          Icon(
                            LucideIcons.chevronRight,
                            size: 20,
                            color: r.metinIkincil,
                          ),
                        ],
                      ),
                    ),
                  ),
                  LabelValueRows(
                    rows: [
                      LabelValue('Toplam', formatMoney(total), strong: true),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            for (final (i, p) in _pays.indexed) ...[
              SectionLabel(i == 0 ? 'Ödeme yöntemi' : 'İkinci ödeme'),
              const SizedBox(height: OmvilaBosluk.bosluk2),
              Wrap(
                spacing: OmvilaBosluk.bosluk2,
                children: [
                  for (final m in collectedMethods)
                    SelectChip(
                      label: methodLabel(m),
                      selected: p.method == m,
                      onTap: _busy ? null : () => setState(() => p.method = m),
                    ),
                ],
              ),
              if (_pays.length > 1) ...[
                const SizedBox(height: OmvilaBosluk.bosluk2),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: p.amount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: InputDecoration(
                          labelText:
                              '${i + 1}. ödeme · ${methodLabel(p.method)}',
                          suffixText: '₺',
                        ),
                      ),
                    ),
                    if (i > 0)
                      IconButton(
                        tooltip: 'Ödemeyi kaldır',
                        onPressed: () =>
                            setState(() => _pays.removeAt(i).amount.dispose()),
                        icon: const Icon(LucideIcons.x, size: 20),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: OmvilaBosluk.bosluk3),
            ],
            if (_pays.length == 1 && total > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: _busy ? null : () => _addPay(total),
                  icon: const Icon(LucideIcons.plus, size: 20),
                  label: const Text('İkinci ödeme ekle'),
                  style: TextButton.styleFrom(
                    foregroundColor: r.metinMarka,
                    textStyle: OmvilaYazi.govdeGuclu,
                    padding: EdgeInsets.zero,
                  ),
                ),
              ),
            if (error != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  error,
                  style: OmvilaYazi.ikincil.copyWith(color: r.hata),
                ),
              ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Text(
              'Satış bugünkü kasaya tahsilat olarak yazılır ve stoktan düşer. '
              'Satış primi satan personele yazılır. Hediye çeki ürün '
              'ödemesinde kullanılmaz.',
              style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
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
            etiket: total > 0
                ? '${formatMoney(total)} al ve satışı kaydet'
                : 'Satışı kaydet',
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _busy,
            yukleniyorEtiketi: 'Kaydediliyor…',
            onPressed: _busy ? null : () => _submit(total),
          ),
        ),
      ),
    );
  }

  Widget _customerField(BuildContext context) {
    final r = context.omvilaRenkler;
    final c = _customer;
    if (c == null) {
      return CustomerSearchField(
        onPicked: (picked) => setState(() => _customer = picked),
      );
    }

    return SurfaceCard(
      padding: const EdgeInsets.symmetric(
        horizontal: OmvilaBosluk.bosluk4,
        vertical: OmvilaBosluk.bosluk3,
      ),
      child: Row(
        spacing: OmvilaBosluk.bosluk3,
        children: [
          InitialsAvatar(name: c.fullName, size: 36),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.fullName,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  '${c.visitCount} ziyaret',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: _busy ? null : () => setState(() => _customer = null),
            child: const Text('Değiştir'),
          ),
        ],
      ),
    );
  }
}
