import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart';
import 'package:omvila_isletme/features/setup/data/time_off.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart'
    show PickerField;
import 'package:omvila_isletme/shared/pickers.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "24 Ara 2026".
String _dateLabel(String date) =>
    '${formatDate(date, DateStyle.dayMonthShort)} ${date.substring(0, 4)}';

/// İzin ekle (IzinEkle, IzinEkleSaatli): tüm gün (başlangıç–bitiş) veya tek
/// günde saat aralığı. Kaydetmeden önce seçili şubenin takviminden kişinin
/// açık randevuları sayılır; randevular iptal edilmez.
class TimeOffSheet extends ConsumerStatefulWidget {
  /// Alt sayfa.
  const new({
    required this.branchId,
    required this.staffId,
    required this.staffName,
    required this.today,
    this.timeZone = 'Europe/Istanbul',
    this.initial,
    super.key,
  });

  /// Başlangıç formu (golden: saatli izin); yoksa bugünden tüm gün.
  final TimeOffDraft? initial;

  /// Şube (uyarı sorgusu).
  final String branchId;

  /// Personel.
  final String staffId;

  /// Personelin adı (başlık ve uyarı).
  final String staffName;

  /// Şubenin bugünü; geçmiş gün seçilemez.
  final String today;

  /// Şubenin saat dilimi.
  final String timeZone;

  @override
  ConsumerState<TimeOffSheet> createState() => _TimeOffState();
}

class _TimeOffState extends ConsumerState<TimeOffSheet> {
  late final TimeOffDraft _draft =
      widget.initial ?? TimeOffDraft(today: widget.today);
  bool _submitted = false;
  bool _saving = false;

  Future<void> _pickDate(bool from) async {
    final picked = await ref
        .read(pickersProvider)
        .date(
          context,
          initial: from ? _draft.from : _draft.to,
          first: widget.today,
        );
    if (picked != null && mounted) {
      setState(() {
        if (from) {
          _draft.from = picked;
          if (_draft.to.compareTo(picked) < 0) {
            _draft.to = picked;
          }
        } else {
          _draft.to = picked;
        }
      });
    }
  }

  Future<void> _pickTime(bool start) async {
    final picked = await ref
        .read(pickersProvider)
        .time(
          context,
          initial: start ? _draft.start : _draft.end,
          title: start ? 'Başlangıç saati' : 'Bitiş saati',
        );
    if (picked != null && mounted) {
      setState(() => start ? _draft.start = picked : _draft.end = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_draft.error != null) {
      return;
    }

    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(staffActionsProvider)
          .addTimeOff(widget.staffId, _draft.toCreate(widget.timeZone));
      navigator.pop(true);
      messenger.showSnackBar(const SnackBar(content: Text('İzin eklendi')));
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  /// Kaydetmeden önceki uyarı; aralık geçersizse veya 31 günü aşarsa yok.
  int _affected() {
    final error = _draft.error;
    final days = daysBetween(_draft.from, _draft.lastDay);
    if (error != null || days < 0 || days >= maxTimeOffCheckDays) {
      return 0;
    }

    final appointments = ref
        .watch(
          affectedAppointmentsProvider((
            branchId: widget.branchId,
            staffId: widget.staffId,
            from: _draft.from,
            to: _draft.lastDay,
          )),
        )
        .value;
    return appointments == null
        ? 0
        : countAffected(
            appointments,
            widget.staffId,
            window: _draft.window(widget.timeZone),
          );
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final error = _submitted ? _draft.error : null;
    final affected = _affected();
    Widget picker(String label, String? value, VoidCallback onTap) => Expanded(
      child: LabeledField(
        label: label,
        child: PickerField(value: value, label: label, onTap: onTap),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: OmvilaBosluk.bosluk4,
      children: [
        Text(
          'İzin ekle · ${widget.staffName}',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            picker(
              _draft.allDay ? 'Başlangıç' : 'Tarih',
              _dateLabel(_draft.from),
              () => _pickDate(true),
            ),
            if (_draft.allDay)
              picker('Bitiş', _dateLabel(_draft.to), () => _pickDate(false)),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tüm gün',
                    style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                  ),
                  Text(
                    'Kapalıysa saat aralığı girersiniz',
                    style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                  ),
                ],
              ),
            ),
            Semantics(
              label: 'Tüm gün',
              child: Switch(
                value: _draft.allDay,
                thumbIcon: switchThumbIcon,
                onChanged: (v) => setState(() => _draft.allDay = v),
              ),
            ),
          ],
        ),
        if (!_draft.allDay)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OmvilaBosluk.bosluk3,
            children: [
              picker('Başlangıç saati', _draft.start, () => _pickTime(true)),
              picker('Bitiş saati', _draft.end, () => _pickTime(false)),
            ],
          ),
        LabeledField(
          label: 'Tür',
          child: Wrap(
            spacing: OmvilaBosluk.bosluk2,
            runSpacing: OmvilaBosluk.bosluk2,
            children: [
              for (final (type, label) in timeOffChoices)
                SelectChip(
                  label: label,
                  selected: _draft.type == type,
                  onTap: () => setState(() => _draft.type = type),
                ),
            ],
          ),
        ),
        if (error != null)
          Text(error, style: OmvilaYazi.aciklama.copyWith(color: r.hata)),
        if (affected > 0)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: OmvilaBosluk.bosluk3 + 2,
              vertical: OmvilaBosluk.bosluk3,
            ),
            decoration: BoxDecoration(
              color: r.uyariZemin,
              borderRadius: BorderRadius.circular(OmvilaKose.koseLg),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  affectedTitle(widget.staffName, affected),
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  'İzin eklenince randevular yerinde kalır; takvimde uyarıyla '
                  'görünür, başka personele aktarın veya iptal edin.',
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
        OmvilaButon(
          etiket: 'İzni ekle',
          tamGenislik: true,
          yukleniyor: _saving,
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }
}
