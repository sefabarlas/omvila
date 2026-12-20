import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout.dart';
import 'package:omvila_isletme/features/appointments/presentation/voucher_payment.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';
import 'package:omvila_isletme/features/hints/presentation/hint_card.dart';
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart'
    show staffProvider;
import 'package:omvila_isletme/features/products/data/product_repository.dart';
import 'package:omvila_isletme/features/products/presentation/product_lines.dart';
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

class _Row {
  new(this.method, int amountMinor)
    : amount = TextEditingController(
        text: amountMinor > 0 ? _input(amountMinor) : '',
      );

  CollectedPaymentMethod method;
  final TextEditingController amount;
}

String _input(int amountMinor) {
  final lira = amountMinor ~/ 100;
  final kurus = amountMinor % 100;
  return kurus == 0 ? '$lira' : '$lira,${kurus.toString().padLeft(2, '0')}';
}

/// "Tamamla ve ödeme al" (OdemeAl, dilim-05 KK5): kalemler, kapora (havale)
/// düşümü, alınacak tutar; yöntem Nakit / Kart (salonun POS'u) / Havale /
/// Paketten (müşterinin kullanılabilir paketi varsa); "İkinci ödeme ekle".
/// OMVILA ödeme almaz: kart formu yok, yalnız yöntem kaydedilir. Bir
/// gönderim bir Idempotency-Key; sunucu reddederse yenilenir. Tamamlanırsa
/// true döner.
class CheckoutSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({
    required this.appointment,
    this.initialVoucher,
    this.startWithGift = false,
    this.initialProducts = const [],
    super.key,
  });

  /// CheckedIn randevu.
  final AppointmentDetail appointment;

  /// "Hediye çeki" seçili ve kodu bulunmuş başlar (golden).
  @visibleForTesting
  final GiftVoucherSummary? initialVoucher;

  /// "Sadakat hediyesini kullan" açık başlar (golden).
  @visibleForTesting
  final bool startWithGift;

  /// Ürün satırlarıyla başlar (golden).
  @visibleForTesting
  final List<ProductLine> initialProducts;

  @override
  ConsumerState<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends ConsumerState<CheckoutSheet> {
  late final List<_Row> _rows = [
    _Row(
      CollectedPaymentMethod.cash,
      widget.appointment.amountDue.amountMinor +
          linesTotalMinor(widget.initialProducts),
    ),
  ];
  bool _usePackage = false;

  /// "Hediye çeki" seçiliyse çek satırı; ek ödemeler [_rows]'ta.
  VoucherEntry? _voucher;

  /// "Sadakat hediyesini kullan" açıksa hak ve kalem.
  LoyaltyGift? _gift;
  bool _giftStarted = false;

  /// "Ürünler" (OdemeAlUrun, Dilim 11): randevuyla aynı işlemde satılır.
  late List<ProductLine> _products = widget.initialProducts;
  late bool _addingProducts = _products.isNotEmpty;

  /// Ürün primi; varsayılan randevunun ilk kalemindeki personel.
  late String? _productSeller = activeItems(widget.appointment)
      .map((i) => i.staffId)
      .nonNulls
      .firstOrNull;

  /// Son çizimdeki hizmet kısmı (paket ve hediye düşülmüş).
  int _lastServiceDue = 0;
  bool _busy = false;
  String? _error;
  String _key = newIdempotencyKey();

  AppointmentDetail get _a => widget.appointment;

  @override
  void initState() {
    super.initState();
    if (widget.initialVoucher case final v?) {
      _chooseVoucher();
      _voucher!
        ..voucher = v
        ..code.text = v.displayCode;
    }
  }

  @override
  void dispose() {
    _voucher?.dispose();
    for (final row in _rows) {
      row.amount.dispose();
    }

    super.dispose();
  }

  List<RedemptionMatch> _matches() {
    final session = ref.watch(authControllerProvider).value;
    if (!(session?.can('customer.view') ?? false)) {
      return const [];
    }

    final packages = ref
        .watch(customerPackagesProvider(_a.customer.brandCustomerId))
        .value;
    if (packages == null) {
      return const [];
    }

    final today = branchToday(ref.watch(clockProvider), _a.timeZone);
    return redemptionMatches(_a, packages, today);
  }

  /// Hizmet kısmı: amountDue − paketten düşülenler − hediye kalemi.
  int _serviceDueOf(List<RedemptionMatch> redemptions) =>
      math.max(0, amountToCollect(_a, redemptions) - (_gift?.amountMinor ?? 0));

  /// Alınacak: hizmet kısmı + ürünler.
  int _dueOf(List<RedemptionMatch> redemptions) =>
      _serviceDueOf(redemptions) + linesTotalMinor(_products);

  void _changeProducts(List<ProductLine> lines) {
    setState(() {
      _error = null;
      _products = lines;
      // Tek ödeme satırında tutar alınacağı izler; bölünmüşse kullanıcı böler.
      if (_voucher == null && _rows.length == 1) {
        final due = _lastServiceDue + linesTotalMinor(lines);
        _rows.first.amount.text = due > 0 ? _input(due) : '';
      }
    });
  }

  void _startProducts() => setState(() => _addingProducts = true);

  Future<void> _pickSeller(List<StaffSummary> staff) async {
    final picked = await pickChoice<String>(
      context,
      title: 'Satan personel',
      choices: [for (final s in staff) (value: s.id, label: s.fullName)],
      selected: _productSeller ?? '',
    );
    if (picked != null) {
      setState(() => _productSeller = picked);
    }
  }

  LoyaltyGift? _availableGift() {
    final session = ref.watch(authControllerProvider).value;
    if (!(session?.can('customer.view') ?? false)) {
      return null;
    }

    final card = ref
        .watch(customerLoyaltyCardProvider(_a.customer.brandCustomerId))
        .value;
    return loyaltyGift(_a, card);
  }

  void _toggleGift(LoyaltyGift? gift) {
    setState(() {
      _error = null;
      _gift = gift;
      _usePackage = false;
      final due = _dueOf(const []);
      if (_voucher case final voucher?) {
        final service = _serviceDueOf(const []);
        voucher.amount.text = service > 0 ? moneyInputValue(service) : '';
      } else {
        _resetRows(_rows.first.method, due);
      }
    });
  }

  void _resetRows(CollectedPaymentMethod method, int amountMinor) {
    for (final row in _rows) {
      row.amount.dispose();
    }

    _rows
      ..clear()
      ..add(_Row(method, amountMinor));
  }

  void _chooseVoucher() {
    setState(() {
      _error = null;
      _usePackage = false;
      _voucher ??= VoucherEntry(_serviceDueOf(const []))
        ..addListener(() => setState(() {}));
      for (final row in _rows) {
        row.amount.dispose();
      }

      _rows.clear();
    });
  }

  void _choose(CollectedPaymentMethod? method, List<RedemptionMatch> matches) {
    setState(() {
      _error = null;
      if (_voucher case final voucher?) {
        voucher.dispose();
        _voucher = null;
        _usePackage = method == null;
        _resetRows(
          method ?? CollectedPaymentMethod.cash,
          method == null ? _dueOf(matches) : _dueOf(const []),
        );
      } else if (method == null) {
        _usePackage = true;
        _resetRows(CollectedPaymentMethod.cash, _dueOf(matches));
      } else if (_usePackage) {
        _usePackage = false;
        _resetRows(method, _dueOf(const []));
      } else {
        _rows.first.method = method;
      }
    });
  }

  void _addRow(int due) {
    final entered = _rows.fold(
      _voucher?.amountMinor ?? 0,
      (sum, r) => sum + (parseMoneyInput(r.amount.text) ?? 0),
    );
    setState(() {
      _error = null;
      _rows.add(_Row(CollectedPaymentMethod.card, due - entered));
    });
  }

  Future<void> _submit(int due, List<RedemptionMatch> redemptions) async {
    final currency = _a.total.currency;
    final payments = <CompletionPayment>[];
    final voucher = _voucher;
    if (due > 0) {
      if (voucher?.validate() case final problem?) {
        setState(() => _error = problem);
        return;
      }

      if ((voucher?.amountMinor ?? 0) > _serviceDueOf(redemptions)) {
        setState(
          () => _error =
              'Hediye çeki ürün tutarını ödemez. Ürün tutarı için başka '
              'yöntem ekleyin.',
        );
        return;
      }

      final amounts = [for (final r in _rows) parseMoneyInput(r.amount.text)];
      if (amounts.any((m) => m == null || m <= 0)) {
        setState(() => _error = 'Her ödeme için tutarı girin, ör. 450.');
        return;
      }

      final total = amounts.fold(
        voucher?.amountMinor ?? 0,
        (sum, m) => sum + m!,
      );
      if (total != due) {
        setState(
          () => _error =
              'Ödemelerin toplamı (${formatMoney(total)}) alınacak tutarla '
              '(${formatMoney(due)}) aynı olmalı.',
        );
        return;
      }

      for (var i = 0; i < _rows.length; i++) {
        payments.add(
          CompletionPayment(
            method: _rows[i].method,
            amount: Money(amountMinor: amounts[i]!, currency: currency),
          ),
        );
      }
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(appointmentActionsProvider)
          .complete(
            _a,
            key: _key,
            request: ManageCompleteRequest(
              payments: payments,
              packageRedemptions: redemptions.isEmpty
                  ? null
                  : [for (final r in redemptions) r.request],
              loyaltyRewardRedemption: _gift?.request,
              giftVoucherRedemptions: voucher == null || due == 0
                  ? null
                  : [
                      GiftVoucherRedemptionRequest(
                        giftVoucherId: voucher.voucher!.id,
                        amount: Money(
                          amountMinor: voucher.amountMinor!,
                          currency: currency,
                        ),
                      ),
                    ],
              productLines: _products.isEmpty
                  ? null
                  : [for (final l in _products) l.request],
              productSellerStaffId: _products.isEmpty ? null : _productSeller,
            ),
          );
      if (_products.isNotEmpty) {
        ref.invalidate(productsProvider);
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            due > 0
                ? 'Randevu tamamlandı, ödeme kasaya işlendi.'
                : 'Randevu tamamlandı.',
          ),
        ),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      // Düzeltilmiş gövde yeni anahtarla gider.
      if (e.status != 0) {
        _key = newIdempotencyKey();
      }

      if (e.code == 'payment_total_mismatch') {
        final expected = e.meta['expectedAmountMinor'];
        setState(
          () => _error = expected is int
              ? 'Alınacak tutar ${formatMoney(expected)} olmalı. Tutarları '
                    'kontrol edin.'
              : errorMessage(e.code),
        );
      } else if (e.code == 'loyalty_reward_unavailable') {
        _toggleGift(null);
        setState(() => _error = errorMessage(e.code));
        ref.invalidate(
          customerLoyaltyCardProvider(_a.customer.brandCustomerId),
        );
      } else if (e.errors.containsKey('productSellerStaffId')) {
        setState(
          () => _error =
              'Bu personel bu şubede çalışmıyor. Başka personel seçin.',
        );
      } else if (e.code == 'product_unavailable') {
        final id = e.meta['productId'];
        final name = _products
            .where((l) => l.product.id == id)
            .firstOrNull
            ?.product
            .name;
        setState(
          () => _error = name == null
              ? errorMessage(e.code)
              : '$name satışta değil. Ürünü listeden kaldırın.',
        );
      } else if (e.errors.containsKey('giftVoucherRedemptions')) {
        setState(
          () => _error =
              'Hediye çeki ürün tutarını ödemez. Ürün tutarı için başka '
              'yöntem ekleyin.',
        );
      } else if (e.code == 'gift_voucher_unavailable') {
        setState(() => _error = errorMessage(e.code));
      } else if (e.code == 'package_session_unavailable') {
        setState(() {
          _error = errorMessage(e.code);
          _usePackage = false;
          _resetRows(CollectedPaymentMethod.cash, _dueOf(const []));
        });
        ref.invalidate(customerPackagesProvider(_a.customer.brandCustomerId));
      } else {
        messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
        if (e.status == 412 || e.code == 'invalid_state_transition') {
          navigator.pop(true);
        }
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final tz = _a.timeZone;
    final gift = _availableGift();
    if (widget.startWithGift && !_giftStarted && gift != null) {
      _giftStarted = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _toggleGift(gift));
    }

    final giftItem = _gift?.request.appointmentItemId;
    final matches = [
      for (final m in _matches())
        if (m.request.appointmentItemId != giftItem) m,
    ];
    final redemptions = _usePackage ? matches : const <RedemptionMatch>[];
    _lastServiceDue = _serviceDueOf(redemptions);
    final due = _dueOf(redemptions);
    final deposit = depositHeld(_a);
    final canProducts =
        ref.watch(authControllerProvider).value?.can('payment.collect') ??
        false;
    final status = RandevuDurumu.fromDisplayStatus(_a.displayStatus);
    final error = _error;
    final voucher = _voucher;
    final canVoucher =
        ref.watch(authControllerProvider).value?.can('payment.collect') ??
        false;
    final today = branchToday(ref.watch(clockProvider), _a.timeZone);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            'Tamamla ve ödeme al',
            style: OmvilaYazi.altSayfaBasligi.copyWith(color: r.metin),
          ),
        ),
        Text(
          [
            _a.customer.fullName,
            timeRange(_a.startUtc, _a.endUtc, tz),
            ?status?.etiket,
          ].join(' · '),
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const HintCard(
          hint: HintKey.checkout,
          title: 'Ödemeyi salonda alırsınız.',
          body:
              'Burada yalnız nasıl ödendiğini seçersiniz. Kartla ödemede '
              'salonunuzun POS cihazını kullanın.',
          padding: EdgeInsets.only(top: OmvilaBosluk.bosluk3),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        if (gift != null) ...[
          _GiftToggle(
            gift: gift,
            on: _gift != null,
            onChanged: _busy ? null : (on) => _toggleGift(on ? gift : null),
          ),
          const SizedBox(height: OmvilaBosluk.bosluk2),
        ],
        LabelValueRows(
          rows: [
            for (final item in activeItems(_a))
              if (item.id == giftItem)
                LabelValue(
                  [
                    item.serviceName,
                    if (item.staffName != null) firstNameOf(item.staffName),
                  ].join(' · '),
                  formatMoney(0),
                  tag: 'Hediye',
                  was: formatMoney(itemAmount(item)),
                )
              else
                LabelValue(
                  [
                    item.serviceName,
                    if (item.staffName != null) firstNameOf(item.staffName),
                  ].join(' · '),
                  (item.paidFromPackage ?? false)
                      ? 'Paketten'
                      : formatMoney(itemAmount(item)),
                ),
            if (deposit > 0)
              LabelValue(
                'Kapora (havale)',
                '−${formatMoney(deposit)}',
                valueColor: r.basari,
              ),
            for (final m in redemptions)
              LabelValue(
                'Paketten (${m.packageName})',
                '−${formatMoney(m.amountMinor)}',
                valueColor: r.basari,
              ),
          ],
        ),
        if (canProducts) ..._productSection(context),
        LabelValueRows(
          rows: [LabelValue('Alınacak', formatMoney(due), strong: true)],
        ),
        if (due > 0 || matches.isNotEmpty) ...[
          const SizedBox(height: OmvilaBosluk.bosluk4),
          const SectionLabel('Ödeme yöntemi'),
          const SizedBox(height: OmvilaBosluk.bosluk2),
          Wrap(
            spacing: OmvilaBosluk.bosluk2,
            runSpacing: OmvilaBosluk.bosluk2,
            children: [
              for (final m in collectedMethods)
                SelectChip(
                  label: methodLabel(m),
                  selected:
                      !_usePackage &&
                      voucher == null &&
                      _rows.first.method == m,
                  onTap: _busy ? null : () => _choose(m, matches),
                ),
              if (matches.isNotEmpty)
                SelectChip(
                  label: 'Paketten',
                  icon: LucideIcons.package,
                  selected: _usePackage,
                  onTap: _busy ? null : () => _choose(null, matches),
                ),
              if (canVoucher && due > 0)
                SelectChip(
                  label: 'Hediye çeki',
                  selected: voucher != null,
                  onTap: _busy ? null : _chooseVoucher,
                ),
            ],
          ),
        ],
        if (due > 0 && voucher != null) ...[
          const SizedBox(height: OmvilaBosluk.bosluk3),
          VoucherFields(
            entry: voucher,
            onCode: (text) => voucher.onCode(
              text,
              (code) => lookupGiftVoucher(ref.read(apiProvider), code),
              today,
            ),
            onAmount: (_) => setState(() {}),
          ),
        ],
        if (due > 0 &&
            (_rows.length > 1 || _usePackage || voucher != null)) ...[
          const SizedBox(height: OmvilaBosluk.bosluk3),
          for (var i = 0; i < _rows.length; i++)
            _PaymentRowField(
              index: i,
              row: _rows[i],
              // Paket seçiliyken kalan tutarın yöntemi bu satırda seçilir.
              showMethods: i > 0 || _usePackage || voucher != null,
              onMethod: (m) => setState(() => _rows[i].method = m),
              onRemove: i == 0 && voucher == null
                  ? null
                  : () => setState(() => _rows.removeAt(i).amount.dispose()),
            ),
        ],
        if (due > 0 &&
            _rows.length + (voucher == null ? 0 : 1) < maxPaymentRows)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _busy ? null : () => _addRow(due),
              icon: const Icon(LucideIcons.plus, size: 20),
              label: const Text('İkinci ödeme ekle'),
              style: TextButton.styleFrom(
                foregroundColor: r.metinMarka,
                textStyle: OmvilaYazi.govdeGuclu,
                padding: EdgeInsets.zero,
              ),
            ),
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
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          voucher != null
              ? 'Çekle ödenen tutar bugünkü tahsilata girmez; çek satıldığı '
                    'gün tahsil edildi.'
              : _gift != null
              ? 'Tamamlanınca personelin primi hak edilir (hediye kaleminde '
                    'prim yok). Uygulama ödeme almaz, yalnız salonda alınan '
                    'ödemeyi kaydeder.'
              : _products.isNotEmpty
              ? 'Tamamlanınca hizmet ve ürün primi hak edilir, ürün stoktan '
                    'düşer. Hediye çeki ürün tutarını ödemez.'
              : 'Tamamlanınca personelin primi hak edilir. Uygulama ödeme '
                    'almaz, yalnız salonda alınan ödemeyi kaydeder.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        OmvilaButon(
          etiket: voucher != null && _rows.isEmpty && due > 0
              ? 'Çekle öde ve tamamla'
              : due > 0
              ? '${formatMoney(due)} al ve tamamla'
              : 'Tamamla',
          tamGenislik: true,
          boyut: OmvilaButonBoyutu.lg,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Kaydediliyor…',
          onPressed: _busy ? null : () => _submit(due, redemptions),
        ),
      ],
    );
  }
}

extension on _CheckoutSheetState {
  List<Widget> _productSection(BuildContext context) {
    final r = context.omvilaRenkler;
    final staff = _products.isEmpty
        ? const <StaffSummary>[]
        : ref.watch(staffProvider(_a.branchId)).value ?? const [];
    final sellerName = staff
        .where((s) => s.id == _productSeller)
        .firstOrNull
        ?.fullName;
    return [
      const SizedBox(height: OmvilaBosluk.bosluk2),
      Row(
        children: [
          const Expanded(child: SectionLabel('Ürünler')),
          if (!_addingProducts)
            TextButton.icon(
              onPressed: _busy ? null : _startProducts,
              icon: const Icon(LucideIcons.plus, size: 20),
              label: const Text('Ürün ekle'),
              style: TextButton.styleFrom(
                foregroundColor: r.metinMarka,
                textStyle: OmvilaYazi.govdeGuclu,
              ),
            ),
        ],
      ),
      if (_addingProducts)
        ProductLinesEditor(
          branchId: _a.branchId,
          lines: _products,
          enabled: !_busy,
          onChanged: _changeProducts,
        ),
      if (_products.isNotEmpty)
        InkWell(
          onTap: _busy ? null : () => _pickSeller(staff),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: OmvilaBosluk.bosluk3),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: r.cizgi)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Satan personel · ürün primi',
                    style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
                  ),
                ),
                Text(
                  sellerName ?? 'Seçilmedi',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Icon(LucideIcons.chevronRight, size: 20, color: r.metinIkincil),
              ],
            ),
          ),
        ),
    ];
  }
}

class _PaymentRowField extends StatelessWidget {
  const new({
    required this.index,
    required this.row,
    required this.showMethods,
    required this.onMethod,
    required this.onRemove,
  });

  final int index;
  final _Row row;
  final bool showMethods;
  final ValueChanged<CollectedPaymentMethod> onMethod;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final remove = onRemove;
    return Padding(
      padding: const EdgeInsets.only(bottom: OmvilaBosluk.bosluk3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showMethods) ...[
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              runSpacing: OmvilaBosluk.bosluk2,
              children: [
                for (final m in collectedMethods)
                  SelectChip(
                    label: methodLabel(m),
                    selected: row.method == m,
                    onTap: () => onMethod(m),
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
          ],
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: row.amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText:
                        '${index + 1}. ödeme · ${methodLabel(row.method)}',
                    suffixText: '₺',
                  ),
                ),
              ),
              if (remove != null)
                IconButton(
                  onPressed: remove,
                  tooltip: 'Ödemeyi kaldır',
                  icon: const Icon(LucideIcons.x, size: 20),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "Sadakat hediyesini kullan" kutusu (OdemeAlHediye).
class _GiftToggle extends StatelessWidget {
  const new({required this.gift, required this.on, required this.onChanged});

  final LoyaltyGift gift;
  final bool on;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final radius = BorderRadius.circular(OmvilaKose.koseLg);
    return Material(
      color: r.zeminMarkaYumusak,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: on ? r.metinMarka : r.zeminMarkaYumusak,
          width: 2,
        ),
      ),
      child: SwitchListTile(
        shape: RoundedRectangleBorder(borderRadius: radius),
        secondary: Icon(LucideIcons.sparkles, color: r.metinMarka),
        title: Text(
          'Sadakat hediyesini kullan',
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
        ),
        subtitle: Text(
          '${gift.rewardCount} hediye hakkı · ${gift.serviceName} kalemine '
          'uygulanır',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        value: on,
        thumbIcon: switchThumbIcon,
        onChanged: onChanged,
      ),
    );
  }
}
