import 'dart:async';
import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/gift_vouchers/data/gift_voucher_repository.dart';
import 'package:omvila_isletme/features/packages/data/package_repository.dart'
    show untilLabel;
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kod uzunluğu (sunucu 8 karakter üretir; tire ve boşluk sayılmaz).
const _codeLength = 8;

/// "Hediye çeki" ödeme satırı (OdemeAlHediyeCeki, C4): kod, tutar ve
/// kodla bulunan çek. Çek bütün şubelerde geçerlidir.
class VoucherEntry extends ChangeNotifier {
  /// Satır; tutar önce alınacak tutarla dolar.
  new(int dueMinor)
    : amount = TextEditingController(
        text: dueMinor > 0 ? moneyInputValue(dueMinor) : '',
      );

  /// "Çek kodu".
  final code = TextEditingController();

  /// "Tutar".
  final TextEditingController amount;

  /// Bulunan çek.
  GiftVoucherSummary? voucher;

  /// Bulunamadı veya kullanılamaz.
  String? problem;

  /// Aranıyor.
  bool looking = false;

  Timer? _debounce;
  String _searched = '';

  /// Çekten düşülecek tutar (kuruş); geçersizse null.
  int? get amountMinor => parseMoneyInput(amount.text.trim());

  /// Kod 8 karaktere ulaşınca arar.
  void onCode(
    String text,
    Future<GiftVoucherSummary> Function(String) find,
    String today,
  ) {
    final q = codeQuery(text);
    _debounce?.cancel();
    if (q.length < _codeLength) {
      voucher = null;
      problem = null;
      _searched = '';
      notifyListeners();
      return;
    }

    if (q == _searched) {
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 250), () async {
      _searched = q;
      looking = true;
      notifyListeners();
      try {
        final v = await find(q);
        voucher = v;
        problem = voucherUnusable(v, today);
      } on ApiProblem catch (e) {
        voucher = null;
        problem = e.status == 404
            ? 'Bu kodla çek bulunamadı.'
            : errorMessage(e.code);
      }

      looking = false;
      notifyListeners();
    });
  }

  /// Gönderimden önce denetim; geçerliyse null.
  String? validate() {
    final v = voucher;
    if (v == null || problem != null) {
      return problem ?? 'Çek kodunu girin.';
    }

    final m = amountMinor;
    if (m == null || m <= 0) {
      return 'Çekten düşülecek tutarı girin.';
    }

    return m > v.balance.amountMinor
        ? 'Tutar çekin kalan bakiyesini '
              '(${formatMoney(v.balance.amountMinor)}) aşıyor.'
        : null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    code.dispose();
    amount.dispose();
    super.dispose();
  }
}

/// Çek kodu ve tutar alanları, altında bakiye kutusu.
class VoucherFields extends StatelessWidget {
  /// Alanlar.
  const new({
    required this.entry,
    required this.onCode,
    required this.onAmount,
    super.key,
  });

  /// Satır.
  final VoucherEntry entry;

  /// Kod değişti.
  final ValueChanged<String> onCode;

  /// Tutar değişti.
  final ValueChanged<String> onAmount;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final v = entry.voucher;
    final problem = entry.problem;
    final used = entry.amountMinor ?? 0;
    final left = math.max(0, (v?.balance.amountMinor ?? 0) - used);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk3,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            Expanded(
              flex: 3,
              child: LabeledField(
                label: 'Çek kodu',
                child: TextField(
                  controller: entry.code,
                  textCapitalization: TextCapitalization.characters,
                  maxLength: 20,
                  onChanged: onCode,
                  decoration: InputDecoration(
                    counterText: '',
                    hintText: '7K4M-Q2PX',
                    suffixIcon: entry.looking
                        ? const Padding(
                            padding: EdgeInsets.all(OmvilaBosluk.bosluk3),
                            child: SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2,
              child: LabeledField(
                label: 'Tutar',
                child: TextField(
                  controller: entry.amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: onAmount,
                  decoration: moneyDecoration(context),
                ),
              ),
            ),
          ],
        ),
        if (problem != null)
          Semantics(
            liveRegion: true,
            child: Text(
              problem,
              style: OmvilaYazi.ikincil.copyWith(color: r.hata),
            ),
          )
        else if (v != null)
          DecoratedBox(
            decoration: BoxDecoration(
              color: r.basariZemin,
              borderRadius: BorderRadius.circular(OmvilaKose.koseMd),
            ),
            child: Padding(
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: OmvilaBosluk.bosluk3,
                children: [
                  Icon(LucideIcons.circleCheck, size: 20, color: r.basari),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: 'Kalan ${formatMoney(v.balance.amountMinor)}',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          TextSpan(
                            text:
                                ' · ${untilLabel(localDateOf(v.expiresOn))}'
                                ' · ödemeden sonra '
                                '${formatMoney(left)}'
                                ' kalır',
                          ),
                        ],
                      ),
                      style: OmvilaYazi.ikincil.copyWith(color: r.basari),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
