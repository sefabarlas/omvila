import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/hours_repository.dart';
import 'package:omvila_isletme/shared/pickers.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "1 Ocak 2027".
String _dateLabel(String date) =>
    '${formatDate(date, DateStyle.dayMonth)} ${date.substring(0, 4)}';

/// Özel gün ekle (OzelGunEkle): eklenirse true.
Future<bool?> showSpecialDaySheet(
  BuildContext context, {
  required String branchId,
  required String today,
}) => showOmvilaSheet<bool>(
  context,
  builder: (_) => SpecialDaySheet(branchId: branchId, today: today),
);

/// Kapalı gün (tek veya çok günlü) ya da o gün için özel saat.
class SpecialDaySheet extends ConsumerStatefulWidget {
  /// Özel gün ekle.
  const new({required this.branchId, required this.today, super.key});

  /// Şube.
  final String branchId;

  /// Şubenin bugünü; geçmiş gün seçilemez.
  final String today;

  @override
  ConsumerState<SpecialDaySheet> createState() => _SpecialDayState();
}

class _SpecialDayState extends ConsumerState<SpecialDaySheet> {
  final _note = TextEditingController();
  late String _from = widget.today;
  late String _to = widget.today;
  bool _closed = true;
  String? _start;
  String? _end;
  bool _submitted = false;
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  String? get _dateError => _closed && _to.compareTo(_from) < 0
      ? 'Bitiş tarihi başlangıçtan önce olamaz.'
      : null;

  String? get _hoursError {
    if (_closed) {
      return null;
    }

    if (_start == null || _end == null) {
      return 'Başlangıç ve bitiş saatini girin.';
    }

    return _start == _end ? 'Bitiş saati başlangıçla aynı olamaz.' : null;
  }

  Future<void> _pickDate(bool from) async {
    final picked = await ref
        .read(pickersProvider)
        .date(context, initial: from ? _from : _to, first: widget.today);
    if (picked != null && mounted) {
      setState(() => from ? _from = picked : _to = picked);
    }
  }

  Future<void> _pickTime(bool start) async {
    final picked = await ref
        .read(pickersProvider)
        .time(
          context,
          initial: start ? _start : _end,
          title: start ? 'Açılış' : 'Kapanış',
        );
    if (picked != null && mounted) {
      setState(() => start ? _start = picked : _end = picked);
    }
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_dateError != null || _hoursError != null) {
      return;
    }

    setState(() => _saving = true);
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final note = _note.text.trim();
    try {
      await ref
          .read(hoursActionsProvider)
          .addOverride(
            widget.branchId,
            WorkingHoursOverrideCreate(
              fromDate: parseLocalDate(_from),
              toDate: _closed && _to != _from ? parseLocalDate(_to) : null,
              kind: _closed
                  ? WorkingHoursOverrideCreateKindEnum.closure
                  : WorkingHoursOverrideCreateKindEnum.shortDay,
              isClosed: _closed,
              intervals: [
                if (!_closed) TimeInterval(start: _start!, end: _end!),
              ],
              note: note.isEmpty ? null : note,
            ),
          );
      navigator.pop(true);
      messenger.showSnackBar(const SnackBar(content: Text('Özel gün eklendi')));
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final dateError = _submitted ? _dateError : null;
    final hoursError = _submitted ? _hoursError : null;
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
          'Özel gün ekle',
          style: OmvilaYazi.baslik1.copyWith(color: r.metin),
        ),
        LabeledField(
          label: 'Ad',
          child: TextField(
            controller: _note,
            maxLength: 200,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(
              hintText: 'Yılbaşı',
              counterText: '',
              helperText:
                  'Takvimde ve müşterinin göreceği kapalı gün notunda yazar',
              helperMaxLines: 2,
            ),
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: OmvilaBosluk.bosluk3,
          children: [
            picker(
              _closed ? 'Başlangıç' : 'Tarih',
              _dateLabel(_from),
              () => _pickDate(true),
            ),
            if (_closed)
              picker('Bitiş', _dateLabel(_to), () => _pickDate(false)),
          ],
        ),
        if (dateError != null) _Error(dateError),
        LabeledField(
          label: 'O gün',
          child: OmvilaSegment<bool>(
            ogeler: const [
              OmvilaSegmentOgesi(true, 'Kapalı'),
              OmvilaSegmentOgesi(false, 'Özel saat'),
            ],
            secili: _closed,
            onSecildi: (closed) => setState(() => _closed = closed),
          ),
        ),
        if (!_closed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: OmvilaBosluk.bosluk3,
            children: [
              picker('Açılış', _start, () => _pickTime(true)),
              picker('Kapanış', _end, () => _pickTime(false)),
            ],
          ),
        if (hoursError != null) _Error(hoursError),
        OmvilaButon(
          etiket: 'Özel günü ekle',
          tamGenislik: true,
          yukleniyor: _saving,
          onPressed: _saving ? null : _submit,
        ),
      ],
    );
  }
}

class _Error extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: OmvilaYazi.aciklama.copyWith(color: context.omvilaRenkler.hata),
  );
}

/// Dokununca seçici açan alan ("1 Ocak 2027", "10:00").
class PickerField extends StatelessWidget {
  /// Alan.
  const new({
    required this.value,
    required this.label,
    required this.onTap,
    super.key,
  });

  /// Seçili değer; yoksa "Seçin".
  final String? value;

  /// Ekran okuyucu etiketi.
  final String label;

  /// Seçiciyi açar.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final radius = BorderRadius.circular(OmvilaKose.koseMd);
    return Semantics(
      button: true,
      label: label,
      value: value,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: InputDecorator(
          decoration: const InputDecoration(),
          child: Text(
            value ?? 'Seçin',
            style: OmvilaYazi.govde.copyWith(
              color: value == null ? r.metinIkincil : r.metin,
            ),
          ),
        ),
      ),
    );
  }
}
