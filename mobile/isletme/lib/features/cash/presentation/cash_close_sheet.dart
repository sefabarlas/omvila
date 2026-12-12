import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/cash/data/cash_repository.dart';
import 'package:omvila_isletme/features/cash/presentation/cash_format.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Günü kapat" (GunKapat, Dilim 10): sayılan nakit, beklenen (sunucu:
/// nakit tahsilat − nakit iade), fark ve fark açıklaması. Fark varsa
/// açıklama zorunlu (sunucu da 400 errors.differenceNote döner). Gün zaten
/// kapatıldıysa 409 cash_day_already_closed → kasa tazelenir. Değişiklik
/// olursa true döner.
class CashCloseSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.day, required this.dayKey, super.key});

  /// Açık gün.
  final CashDay day;

  /// Şube ve gün.
  final CashDayKey dayKey;

  @override
  ConsumerState<CashCloseSheet> createState() => _CashCloseSheetState();
}

class _CashCloseSheetState extends ConsumerState<CashCloseSheet> {
  // Aynı sayım tekrar denenirken aynı anahtar gider.
  String _key = newIdempotencyKey();
  final _counted = TextEditingController();
  final _note = TextEditingController();
  bool _busy = false;
  String? _countedError;
  String? _noteError;

  Money get _expected => widget.day.expectedCash;

  @override
  void dispose() {
    _counted.dispose();
    _note.dispose();
    super.dispose();
  }

  int? get _difference {
    final counted = parseMoneyInput(_counted.text);
    return counted == null ? null : counted - _expected.amountMinor;
  }

  Future<void> _save() async {
    final counted = parseMoneyInput(_counted.text);
    final note = _note.text.trim();
    final difference = _difference;
    setState(() {
      _countedError = counted == null ? 'Sayılan nakdi yazın.' : null;
      _noteError = difference != null && difference != 0 && note.isEmpty
          ? 'Fark var. Nedenini yazın.'
          : null;
    });
    if (counted == null || _noteError != null) {
      return;
    }

    setState(() => _busy = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await closeCashDay(
        ref.read(apiProvider),
        day: widget.dayKey,
        key: _key,
        countedCash: Money(amountMinor: counted, currency: _expected.currency),
        differenceNote: note.isEmpty ? null : note,
      );
      messenger.showSnackBar(const SnackBar(content: Text('Gün kapatıldı.')));
      navigator.pop(true);
    } on ApiProblem catch (e) {
      if (e.status != 0) {
        _key = newIdempotencyKey();
      }

      if (e.errors.containsKey('differenceNote')) {
        setState(() => _noteError = 'Fark var. Nedenini yazın.');
        return;
      }

      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.code == 'cash_day_already_closed') {
        navigator.pop(true);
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
    final difference = _difference;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Günü kapat', style: OmvilaYazi.baslik2.copyWith(color: r.metin)),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        Text(
          '${formatDate(widget.dayKey.date, DateStyle.panel)} · kasadaki '
          'nakdi sayın.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabeledField(
          label: 'Sayılan nakit',
          child: TextField(
            controller: _counted,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() => _countedError = null),
            decoration: moneyDecoration(context, errorText: _countedError),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        LabelValueRows(
          dense: true,
          rows: [
            LabelValue('Beklenen', money(_expected)),
            LabelValue(
              'Fark',
              difference == null
                  ? '—'
                  : differenceLabel(difference, _expected.currency),
              valueColor: difference == null
                  ? null
                  : differenceColor(context, difference),
            ),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabeledField(
          label: 'Fark açıklaması',
          child: TextField(
            controller: _note,
            maxLength: 300,
            onChanged: (_) => setState(() => _noteError = null),
            decoration: InputDecoration(
              counterText: '',
              hintText: 'Örn. bozuk para verildi',
              helperText: 'Fark varsa yazmanız gerekir',
              errorText: _noteError,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          'Kapanan gün yeniden kapatılmaz. Sonradan girilen tahsilat raporda '
          'ayrıca işaretlenir.',
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Günü kapat',
          ikon: LucideIcons.lock,
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Kapatılıyor…',
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
