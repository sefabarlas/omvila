import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/appointments/presentation/appointment_format.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Kapora alınmış ve randevu gelinmeden kapanmış (iptal, gelmedi): ayrıntı
/// RandevuDetayIade düzeniyle Kapora kartı ve Geçmiş gösterir.
bool showsDepositCard(AppointmentDetail a) {
  final status = a.deposit?.status;
  return (a.status == AppointmentStatus.cancelled ||
          a.status == AppointmentStatus.noShow) &&
      (status == DepositStatus.received || status == DepositStatus.refunded);
}

/// "25 Kas 09:12".
String _dayTime(DateTime utc, String timeZone) =>
    '${formatDate(toBranchDate(utc, timeZone), DateStyle.dayMonthShort)} '
    '${formatTime(utc, timeZone)}';

String _day(DateTime utc, String timeZone) =>
    formatDate(toBranchDate(utc, timeZone), DateStyle.dayMonthShort);

/// Kapora kartı (RandevuDetayIade): alınan tutar, açıklama kodu, iade.
class DepositCard extends StatelessWidget {
  /// Kart.
  const new({super.key, required this.appointment});

  /// Randevu.
  final AppointmentDetail appointment;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final a = appointment;
    final d = a.deposit!;
    final received = d.receivedUtc;
    final refunded = d.refundedAmount;
    final refundedUtc = d.refundedUtc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SurfaceCard(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk1,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionLabel('Kapora'),
              LabelValueRows(
                rows: [
                  LabelValue(
                    'Alınan',
                    [
                      money(d.required_),
                      [
                        'havale',
                        if (received != null) _day(received, a.timeZone),
                      ].join(', '),
                    ].join(' · '),
                  ),
                  if (d.transferCode case final code?)
                    LabelValue('Açıklama kodu', code),
                  if (d.status == DepositStatus.refunded)
                    LabelValue(
                      'İade',
                      [
                        money(refunded ?? d.required_),
                        if (refundedUtc != null) _day(refundedUtc, a.timeZone),
                      ].join(' · '),
                    )
                  else
                    LabelValue('İade', 'İşaretlenmedi', valueColor: r.uyari),
                ],
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk1,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk1,
            0,
          ),
          child: Text(
            'Salon kaporayı kendi bankasından iade eder. OMVILA para '
            'göndermez, yalnız kaydeder; müşteriye bildirim gitmez.',
            style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
          ),
        ),
      ],
    );
  }
}

/// Geçmiş satırı; sunucu `detail` verirse o yazılır (panelle aynı metinler).
String historyLabel(AppointmentHistoryEntry e) =>
    e.detail ??
    switch (e.kind) {
      AppointmentHistoryEntryKindEnum.created => 'Randevu oluşturuldu',
      AppointmentHistoryEntryKindEnum.approved => 'Onaylandı',
      AppointmentHistoryEntryKindEnum.declined => 'Reddet ile iptal edildi',
      AppointmentHistoryEntryKindEnum.holdExpired =>
        'Yanıt süresi doldu, otomatik iptal edildi',
      AppointmentHistoryEntryKindEnum.rescheduled => 'Saati değiştirildi',
      AppointmentHistoryEntryKindEnum.cancelled => 'İptal edildi',
      AppointmentHistoryEntryKindEnum.checkedIn => 'Geldi olarak işaretlendi',
      AppointmentHistoryEntryKindEnum.noShow => 'Gelmedi olarak işaretlendi',
      AppointmentHistoryEntryKindEnum.noShowUndone => 'Gelmedi geri alındı',
      AppointmentHistoryEntryKindEnum.completed => 'Tamamlandı',
      AppointmentHistoryEntryKindEnum.depositReported =>
        'Müşteri kaporayı gönderdiğini bildirdi',
      AppointmentHistoryEntryKindEnum.depositReceived => 'Kapora geldi',
      AppointmentHistoryEntryKindEnum.notificationSent =>
        'İşletmeye bildirim gönderildi',
      AppointmentHistoryEntryKindEnum.depositWaived => 'Kaporasız onaylandı',
      AppointmentHistoryEntryKindEnum.depositReminded =>
        'Kapora hatırlatması gönderildi',
      AppointmentHistoryEntryKindEnum.depositRefunded =>
        'Salon kaporayı iade etti',
      _ => 'Randevu güncellendi',
    };

/// Geçmiş kartı (RandevuDetayIade): nokta, olay, gün ve saat.
class HistoryCard extends StatelessWidget {
  /// Kart.
  const new({super.key, required this.appointment});

  /// Randevu.
  final AppointmentDetail appointment;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final a = appointment;
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionLabel('Geçmiş'),
          for (final e in a.history)
            Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk3),
              child: Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: r.bilgi,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: OmvilaBosluk.bosluk3),
                  Expanded(
                    child: Text(
                      historyLabel(e),
                      style: OmvilaYazi.govde.copyWith(color: r.metin),
                    ),
                  ),
                  const SizedBox(width: OmvilaBosluk.bosluk3),
                  Text(
                    _dayTime(e.occurredUtc, a.timeZone),
                    style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
