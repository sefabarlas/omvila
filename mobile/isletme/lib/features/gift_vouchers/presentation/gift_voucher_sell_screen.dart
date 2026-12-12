import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/checkout.dart'
    show methodLabel;
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart'
    show untilLabel;
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart'
    show PickerField;
import 'package:omvila_isletme/shared/choice_sheet.dart';
import 'package:omvila_isletme/shared/customer_search_field.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Hediye çeki sat (HediyeCekiSat, Dilim 10): tutar, geçerlilik, isteğe
/// bağlı satın alan müşteri ve ödeme yöntemi. Uygulama ödeme almaz, yalnız
/// kaydeder; kod SMS veya e-postayla gönderilmez, salon müşteriye verir.
class GiftVoucherSellScreen extends ConsumerStatefulWidget {
  /// Satış.
  const new({required this.branch, this.initialAmount, super.key});

  /// Satış şubesi.
  final BranchRef branch;

  /// Ön dolgu tutarı (golden).
  @visibleForTesting
  final String? initialAmount;

  @override
  ConsumerState<GiftVoucherSellScreen> createState() => _SellState();
}

class _SellState extends ConsumerState<GiftVoucherSellScreen> {
  final String _idempotencyKey = newIdempotencyKey();
  late final _amount = TextEditingController(text: widget.initialAmount);
  int _validityDays = giftVoucherDefaultValidityDays;
  CollectedPaymentMethod _method = CollectedPaymentMethod.card;
  CustomerSummary? _customer;
  bool _searching = false;
  bool _showErrors = false;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickValidity() async {
    final picked = await pickChoice<int>(
      context,
      title: 'Geçerlilik',
      choices: [
        for (final (d, label) in giftVoucherValidityOptions)
          (value: d, label: label),
      ],
      selected: _validityDays,
    );
    if (picked != null) {
      setState(() => _validityDays = picked);
    }
  }

  Future<void> _submit() async {
    final minor = parseMoneyInput(_amount.text.trim());
    if (giftVoucherAmountError(minor) != null) {
      setState(() => _showErrors = true);
      return;
    }

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final sold = await sellGiftVoucher(
        ref.read(apiProvider),
        GiftVoucherSaleRequest(
          branchId: widget.branch.id,
          amount: Money(amountMinor: minor!, currency: MoneyCurrencyEnum.TRY),
          validityDays: _validityDays,
          paymentMethod: _method,
          purchaserCustomerId: _customer?.id,
        ),
        idempotencyKey: _idempotencyKey,
      );
      ref.invalidate(giftVouchersProvider);
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Çek oluşturuldu: ${sold.displayCode}. Kodu müşteriye verin.',
          ),
        ),
      );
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
    final r = context.omvilaRenkler;
    final minor = parseMoneyInput(_amount.text.trim());
    final error = giftVoucherAmountError(minor);
    final validity = giftVoucherValidityOptions
        .firstWhere((o) => o.$1 == _validityDays)
        .$2;
    final lastDay = addDays(
      branchToday(ref.watch(clockProvider), defaultTimeZone),
      _validityDays,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Hediye çeki sat'), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            SurfaceCard(
              color: r.zeminIkincil,
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Icon(LucideIcons.sparkles, size: 20, color: r.metinIkincil),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: widget.branch.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const TextSpan(
                            text:
                                ' şubesinde satılır · bütün şubelerde geçerli',
                          ),
                        ],
                      ),
                      style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: OmvilaBosluk.bosluk3,
              children: [
                Expanded(
                  child: LabeledField(
                    label: 'Tutar',
                    child: TextField(
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      onChanged: (_) => setState(() {}),
                      decoration: moneyDecoration(
                        context,
                        hintText: '1.000',
                        errorText: _showErrors ? error : null,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: LabeledField(
                    label: 'Geçerlilik',
                    child: PickerField(
                      label: 'Geçerlilik',
                      value: validity,
                      onTap: _pickValidity,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'Satın alan müşteri '),
                  TextSpan(
                    text: '(isteğe bağlı)',
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
              style: OmvilaYazi.etiket.copyWith(color: r.metin),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            _customerField(context),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            SurfaceCard(
              child: LabelValueRows(
                rows: [
                  LabelValue('Son gün', untilLabel(lastDay)),
                  const LabelValue('Kullanım', 'Randevu ödemesinde, kodla'),
                  LabelValue(
                    'Tutar',
                    error == null ? formatMoney(minor!) : '—',
                    strong: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: OmvilaBosluk.bosluk4),
            const SectionLabel('Ödeme yöntemi'),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              children: [
                for (final m in const [
                  CollectedPaymentMethod.cash,
                  CollectedPaymentMethod.card,
                  CollectedPaymentMethod.transfer,
                ])
                  SelectChip(
                    label: methodLabel(m),
                    selected: _method == m,
                    onTap: () => setState(() => _method = m),
                  ),
              ],
            ),
            const SizedBox(height: OmvilaBosluk.bosluk2),
            Text(
              'Satış bugünkü kasaya tahsilat olarak yazılır, satış primi '
              'yoktur.',
              style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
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
            etiket: error == null
                ? '${formatMoney(minor!)} al ve çeki oluştur'
                : 'Çeki oluştur',
            boyut: OmvilaButonBoyutu.lg,
            tamGenislik: true,
            yukleniyor: _busy,
            onPressed: _busy ? null : _submit,
          ),
        ),
      ),
    );
  }

  Widget _customerField(BuildContext context) {
    final r = context.omvilaRenkler;
    final c = _customer;
    if (c != null) {
      return SurfaceCard(
        padding: const EdgeInsets.symmetric(
          horizontal: OmvilaBosluk.bosluk4,
          vertical: OmvilaBosluk.bosluk2,
        ),
        child: Row(
          spacing: OmvilaBosluk.bosluk3,
          children: [
            InitialsAvatar(name: c.fullName, size: 32),
            Expanded(
              child: Text(
                c.fullName,
                style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _customer = null),
              child: const Text('Kaldır'),
            ),
          ],
        ),
      );
    }

    if (_searching) {
      return CustomerSearchField(
        onPicked: (picked) => setState(() {
          _customer = picked;
          _searching = false;
        }),
      );
    }

    return OmvilaButon(
      etiket: 'Müşteri seç',
      ikon: LucideIcons.userPlus,
      tur: OmvilaButonTuru.ikincil,
      tamGenislik: true,
      onPressed: () => setState(() => _searching = true),
    );
  }
}
