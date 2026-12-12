import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Salon iade etti" (KaporaIade, Dilim 10): alınan kapora, iade edilen tutar
/// (kısmi olabilir, alınandan fazla olamaz) ve salon içi not. Salon iadeyi
/// kendi bankasından yapar; uygulama yalnız kaydeder (If-Match +
/// Idempotency-Key). Yalnız `appointment.deposit.mark` izniyle ve kapora
/// alınmışken açılır. Değişiklik olursa true döner.
class DepositRefundSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.appointment, super.key});

  /// Kaporası alınmış randevu.
  final AppointmentDetail appointment;

  @override
  ConsumerState<DepositRefundSheet> createState() => _DepositRefundSheetState();
}

class _DepositRefundSheetState extends ConsumerState<DepositRefundSheet> {
  // Aynı iade tekrar denenirken aynı anahtar gider.
  String _key = newIdempotencyKey();
  late final _amount = TextEditingController(
    text: moneyInputValue(_received.amountMinor),
  );
  final _note = TextEditingController();
  bool _busy = false;
  String? _amountError;

  AppointmentDetail get _a => widget.appointment;
  Money get _received => _a.deposit!.required_;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final minor = parseMoneyInput(_amount.text);
    if (minor == null || minor <= 0) {
      setState(() => _amountError = 'İade edilen tutarı yazın.');
      return;
    }

    if (minor > _received.amountMinor) {
      setState(
        () => _amountError = 'En çok ${money(_received)} iade edilebilir.',
      );
      return;
    }

    setState(() {
      _amountError = null;
      _busy = true;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = _note.text.trim();
    try {
      await ref
          .read(appointmentActionsProvider)
          .markDepositRefunded(
            _a,
            key: _key,
            amount: Money(amountMinor: minor, currency: _received.currency),
            note: note.isEmpty ? null : note,
          );
      messenger.showSnackBar(const SnackBar(content: Text('İade kaydedildi.')));
      navigator.pop(true);
    } on ApiProblem catch (e) {
      if (e.status != 0) {
        _key = newIdempotencyKey();
      }

      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.status == 412 || e.code == 'invalid_state_transition') {
        navigator.pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  static String _when(AppointmentDetail a) {
    final day = toBranchDate(a.startUtc, a.timeZone);
    return '${a.customer.fullName} · '
        '${formatDate(day, DateStyle.dayMonthShort)} '
        '${formatTime(a.startUtc, a.timeZone)}';
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final a = _a;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Salon iade etti',
          style: OmvilaYazi.baslik2.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk1),
        Text(
          'Kaporayı müşteriye geri gönderdiyseniz işaretleyin.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabelValueRows(
          dense: true,
          rows: [
            LabelValue('Alınan kapora', money(_received)),
            LabelValue('Müşteri', _when(a)),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabeledField(
          label: 'İade edilen tutar',
          child: TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: moneyDecoration(
              context,
              helperText: 'En çok alınan kapora kadar; kısmi iade olabilir',
              errorText: _amountError,
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        LabeledField(
          label: 'Not (isteğe bağlı)',
          child: TextField(
            controller: _note,
            maxLength: 300,
            decoration: const InputDecoration(
              counterText: '',
              hintText: 'Örn. müşteri erteleyemedi',
              helperText: 'Yalnız panelde ve uygulamada görünür',
            ),
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk3),
        Text(
          'İadeyi bankanızdan siz yaparsınız. İşaretlediğinizde tahsilat iade '
          "olarak kaydedilir; nakit iadeyse Kasa'da beklenen nakit düşer.",
          style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'İadeyi kaydet',
          boyut: OmvilaButonBoyutu.lg,
          tamGenislik: true,
          yukleniyor: _busy,
          yukleniyorEtiketi: 'Kaydediliyor…',
          onPressed: _busy ? null : _save,
        ),
      ],
    );
  }
}
