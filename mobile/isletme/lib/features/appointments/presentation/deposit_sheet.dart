import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/appointments/data/appointment_repository.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/features/appointments/presentation/contact_customer.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/hints/presentation/hint_card.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Kapora geldi mi?" (KaporaOnay, Dilim 4): tutar, açıklama kodu, müşteri
/// bildirimi, kalan süre; "Kapora geldi" (If-Match + Idempotency-Key),
/// "Hatırlat" (randevu başına bir kez) ve
/// `appointment.approve` izniyle "Kaporasız onayla" (Dilim 10). Yalnız
/// `appointment.deposit.mark` izniyle açılır. Değişiklik olursa true döner.
class DepositSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({required this.appointment, super.key});

  /// Kapora bekleyen randevu.
  final AppointmentDetail appointment;

  @override
  ConsumerState<DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<DepositSheet> {
  // Aynı "Kapora geldi" eylemi tekrar denenirken aynı anahtar gider.
  String _key = newIdempotencyKey();
  bool _marking = false;
  bool _reminding = false;
  bool _reminded = false;
  bool _waiving = false;

  AppointmentDetail get _a => widget.appointment;

  Future<void> _mark() async {
    setState(() => _marking = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(appointmentActionsProvider)
          .markDepositReceived(_a, key: _key);
      messenger.showSnackBar(
        const SnackBar(content: Text('Kapora işaretlendi, randevu onaylandı.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      if (e.status != 0) {
        _key = newIdempotencyKey();
      }

      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.code == 'invalid_state_transition' || e.code == 'hold_expired') {
        navigator.pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _marking = false);
      }
    }
  }

  Future<void> _remind() async {
    setState(() => _reminding = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(appointmentActionsProvider).remindDeposit(_a);
      messenger.showSnackBar(
        const SnackBar(content: Text('Hatırlatma mesajı gönderildi.')),
      );
      setState(() => _reminded = true);
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.code == 'deposit_reminder_already_sent') {
        setState(() => _reminded = true);
      }
    } finally {
      if (mounted) {
        setState(() => _reminding = false);
      }
    }
  }

  Future<void> _waive() async {
    setState(() => _waiving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(appointmentActionsProvider).approveWithoutDeposit(_a);
      messenger.showSnackBar(
        const SnackBar(content: Text('Kapora almadan onaylandı.')),
      );
      navigator.pop(true);
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
      if (e.code == 'invalid_state_transition' || e.code == 'hold_expired') {
        navigator.pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _waiving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final deposit = _a.deposit!;
    final tz = _a.timeZone;
    final now = ref.watch(clockProvider).now();
    final reported = deposit.customerReportedUtc;
    final hold = _a.holdExpiresUtc;
    final remaining = hold?.difference(now);
    // Kapora isteği ulaşmadı: salon işlem yapana kadar iptal olmaz (T-177).
    final unreached = _a.undeliveredMessage?.autoCancelDisabled ?? false;
    final staff = {
      for (final i in activeItems(_a))
        if (i.staffName != null) i.staffName!,
    };
    final reminded = _reminded || deposit.remindedUtc != null;
    final canWaive =
        ref.watch(authControllerProvider).value?.can('appointment.approve') ??
        false;
    final busy = _marking || _reminding || _waiving;
    // KaporaOnay.png: iki ikincil düğme yan yana; büyük yazıda alt alta.
    final sideBySide = MediaQuery.textScalerOf(context).scale(1) <= 1.1;
    final remind = OmvilaButon(
      etiket: reminded ? 'Hatırlatıldı' : 'Hatırlat',
      ikon: LucideIcons.messageSquare,
      tur: OmvilaButonTuru.ikincil,
      tamGenislik: true,
      yukleniyor: _reminding,
      yukleniyorEtiketi: 'Gönderiliyor…',
      onPressed: reminded || busy ? null : _remind,
    );
    final waive = OmvilaButon(
      etiket: 'Kaporasız onayla',
      ikon: LucideIcons.circleCheck,
      tur: OmvilaButonTuru.ikincil,
      tamGenislik: true,
      yukleniyor: _waiving,
      yukleniyorEtiketi: 'Onaylanıyor…',
      onPressed: busy ? null : _waive,
    );
    return Column(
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
                    '${_a.customer.fullName} · '
                    '${formatTime(_a.startUtc, tz)}',
                    style: OmvilaYazi.baslik3.copyWith(
                      color: r.metin,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    [servicesOf(_a), ...staff].join(' · '),
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
            const SizedBox(width: OmvilaBosluk.bosluk2),
            const OmvilaDurumRozeti(durum: RandevuDurumu.kaporaBekleniyor),
          ],
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        const HintCard(
          hint: HintKey.depositConfirm,
          title: 'Kapora salonunuzun hesabına gelir.',
          body:
              "Müşteri havaleyi IBAN'ınıza yapar, OMVILA para almaz. Havaleyi "
              'hesabınızda görünce buradan işaretlersiniz.',
          padding: EdgeInsets.only(bottom: OmvilaBosluk.bosluk4),
        ),
        if (unreached) ...[
          _UnreachedNotice(customer: _a.customer),
          const SizedBox(height: OmvilaBosluk.bosluk4),
        ],
        SurfaceCard(
          color: r.zeminIkincil,
          padding: const EdgeInsets.symmetric(
            horizontal: OmvilaBosluk.bosluk4,
            vertical: OmvilaBosluk.bosluk1,
          ),
          child: LabelValueRows(
            dense: true,
            rows: [
              LabelValue('Tutar', money(deposit.required_)),
              if (deposit.transferCode != null)
                LabelValue('Açıklama kodu', deposit.transferCode!),
              LabelValue(
                'Müşteri bildirimi',
                reported == null
                    ? 'Yok'
                    : '“Havaleyi yaptım” · ${formatTime(reported, tz)}',
              ),
              if (unreached)
                const LabelValue('Otomatik iptal', 'Kapalı')
              else if (remaining != null)
                LabelValue(
                  'Kalan süre',
                  remaining.isNegative
                      ? 'Süre doldu'
                      : formatDuration((remaining.inSeconds / 60).ceil()),
                  valueColor: remaining.isNegative ? r.hata : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        Text(
          'Banka uygulamanızda açıklama kodunu arayın. İşaretleyince randevu '
          'kesinleşir ve müşteriye mesaj gider.',
          style: OmvilaYazi.ikincil.copyWith(color: r.metin),
        ),
        const SizedBox(height: OmvilaBosluk.bosluk4),
        OmvilaButon(
          etiket: 'Kapora geldi',
          ikon: LucideIcons.check,
          tamGenislik: true,
          yukleniyor: _marking,
          yukleniyorEtiketi: 'İşaretleniyor…',
          onPressed: busy ? null : _mark,
        ),
        const SizedBox(height: OmvilaBosluk.bosluk2),
        if (canWaive && sideBySide)
          Row(
            spacing: OmvilaBosluk.bosluk2,
            children: [
              Expanded(flex: 3, child: remind),
              Expanded(flex: 4, child: waive),
            ],
          )
        else ...[
          remind,
          if (canWaive) ...[
            const SizedBox(height: OmvilaBosluk.bosluk2),
            waive,
          ],
        ],
      ],
    );
  }
}

/// "Müşteriye ulaşılamadı." uyarısı ve "Müşteriyi ara" (KaporaOnay).
class _UnreachedNotice extends ConsumerWidget {
  const new({required this.customer});

  final AppointmentDetailCustomer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      color: r.uyariZemin,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: OmvilaBosluk.bosluk3,
        children: [
          Icon(LucideIcons.triangleAlert, size: 20, color: r.uyari),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Müşteriye ulaşılamadı. ',
                        style: OmvilaYazi.ikincil.copyWith(
                          color: r.uyari,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const TextSpan(
                        text:
                            'Kapora isteği teslim edilmedi. Siz işlem yapana '
                            'kadar randevu iptal olmaz.',
                      ),
                    ],
                  ),
                  style: OmvilaYazi.ikincil.copyWith(color: r.uyari),
                ),
                TextButton(
                  onPressed: () => contactCustomer(
                    context,
                    ref,
                    customer,
                    PhoneRevealRequestPurposeEnum.call,
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: r.uyari,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, OmvilaBoyut.dokunmaMin),
                    textStyle: OmvilaYazi.ikincil.copyWith(
                      fontWeight: FontWeight.w700,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  child: const Text('Müşteriyi ara'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
