import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/setup/data/hours.dart';
import 'package:omvila_isletme/features/setup/data/hours_repository.dart';
import 'package:omvila_isletme/features/setup/presentation/special_day_sheet.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_isletme/shared/image_upload.dart';
import 'package:omvila_isletme/shared/pickers.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_isletme/shared/widgets.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "İstanbul (UTC+3)": şehir saat diliminden, fark o anki değerden.
String timeZoneLabel(String timeZone, DateTime now) {
  final city = timeZone == 'Europe/Istanbul'
      ? 'İstanbul'
      : timeZone.split('/').last.replaceAll('_', ' ');
  final offset = toBranchTime(now, timeZone).timeZoneOffset;
  final hours = offset.inMinutes ~/ 60;
  final minutes = offset.inMinutes.abs() % 60;
  final sign = offset.isNegative ? '-' : '+';
  final value = minutes == 0
      ? '$sign${hours.abs()}'
      : '$sign${hours.abs()}:${minutes.toString().padLeft(2, '0')}';
  return offset == Duration.zero ? '$city (UTC)' : '$city (UTC$value)';
}

/// "31 Aralık", "20–22 Mart", "28 Şubat – 2 Mart".
String dateRangeLabel(String from, String to) {
  final end = formatDate(to, DateStyle.dayMonth);
  if (from == to) {
    return end;
  }

  return from.substring(0, 7) == to.substring(0, 7)
      ? '${formatDate(from, DateStyle.day)}–$end'
      : '${formatDate(from, DateStyle.dayMonth)} – $end';
}

/// Çalışma saatleri (CalismaSaatleri, Dilim 10): haftalık saatler (günde
/// birden çok aralık, gece yarısını aşan aralık) ve özel günler.
class WorkingHoursScreen extends ConsumerStatefulWidget {
  /// Çalışma saatleri.
  const new({super.key});

  @override
  ConsumerState<WorkingHoursScreen> createState() => _WorkingHoursState();
}

class _WorkingHoursState extends ConsumerState<WorkingHoursScreen> {
  List<DayDraft>? _drafts;
  String? _version;
  bool _submitted = false;
  bool _saving = false;

  String? _latest(HoursData data) => data.hours.latestNextDayEnd;

  Future<void> _save(HoursData data) async {
    final drafts = _drafts!;
    setState(() => _submitted = true);
    final invalid = [
      for (var n = 0; n < 7; n++)
        weekDayError(drafts, n, latestNextDayEnd: _latest(data)),
    ].any((e) => e != null);
    if (invalid) {
      return;
    }

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final saved = await ref
          .read(hoursActionsProvider)
          .save(data.branch.id, _version!, toWeeklyHours(drafts));
      if (!mounted) {
        return;
      }

      setState(() {
        _drafts = toDrafts(saved);
        _version = saved.version;
        _submitted = false;
      });
      ref.invalidate(onboardingProvider);
      messenger.showSnackBar(const SnackBar(content: Text('Kaydedildi')));
    } on ApiProblem catch (e) {
      if (!mounted) {
        return;
      }

      if (e.status == 412) {
        setState(() => _drafts = null);
        ref.invalidate(hoursProvider);
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            e.status == 412 ? staleRecordMessage : errorMessage(e.code),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  Future<void> _edit(DayDraft day, int? index) async {
    final pickers = ref.read(pickersProvider);
    final current = index == null ? null : day.intervals[index];
    final name = dayNames[day.dayOfWeek - 1];
    final start = await pickers.time(
      context,
      initial: current?.start,
      title: '$name başlangıç',
    );
    if (start == null || !mounted) {
      return;
    }

    final end = await pickers.time(
      context,
      initial: current?.end,
      title: '$name bitiş',
    );
    if (end == null || !mounted) {
      return;
    }

    setState(
      () => _drafts = putInterval(_drafts!, day.dayOfWeek, index, (
        start: start,
        end: end,
      )),
    );
  }

  Future<void> _remove(HoursData data, OverrideGroup group) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(hoursActionsProvider)
          .removeOverride(data.branch.id, group.ids);
      messenger.showSnackBar(
        const SnackBar(content: Text('Özel gün kaldırıldı')),
      );
    } on ApiProblem catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(errorMessage(e.code))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final async = ref.watch(hoursProvider);
    final data = async.value;
    if (data != null && (_drafts == null || _version == null)) {
      _drafts = toDrafts(data.hours);
      _version = data.hours.version;
    }

    final drafts = _drafts;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk2,
            OmvilaBosluk.bosluk4,
            OmvilaBosluk.bosluk6,
          ),
          children: [
            const ScreenTitle(title: 'Çalışma saatleri', showBack: true),
            if (data != null && drafts != null)
              ..._body(context, data, drafts)
            else if (async.hasError)
              LoadError(
                title: 'Çalışma saatleri yüklenemedi',
                error: async.error,
                icon: LucideIcons.clock,
                onRetry: () => ref.invalidate(hoursProvider),
              )
            else
              const Loading(),
          ],
        ),
      ),
      bottomNavigationBar: data == null || drafts == null
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk2,
                  OmvilaBosluk.bosluk4,
                  OmvilaBosluk.bosluk4,
                ),
                child: OmvilaButon(
                  etiket: 'Kaydet',
                  tamGenislik: true,
                  yukleniyor: _saving,
                  onPressed: _saving ? null : () => _save(data),
                ),
              ),
            ),
      backgroundColor: r.zemin,
    );
  }

  List<Widget> _body(
    BuildContext context,
    HoursData data,
    List<DayDraft> drafts,
  ) {
    final r = context.omvilaRenkler;
    final now = ref.watch(clockProvider).now();
    final groups = groupOverrides(data.overrides);
    return [
      const SizedBox(height: OmvilaBosluk.bosluk1),
      Text(
        '${data.branch.name} · ${timeZoneLabel(data.branch.timeZone, now)}',
        style: OmvilaYazi.govde.copyWith(color: r.metinIkincil),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      Text(
        'Bir güne birden çok aralık ekleyebilirsiniz. Bitiş başlangıçtan '
        'önceyse aralık ertesi güne taşar.',
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            for (final (n, day) in drafts.indexed) ...[
              if (n > 0) Divider(height: 1, color: r.cizgi),
              _DayRow(
                day: day,
                error: _submitted
                    ? weekDayError(drafts, n, latestNextDayEnd: _latest(data))
                    : null,
                onOpen: (open) => setState(
                  () => _drafts = setDayOpen(drafts, day.dayOfWeek, open),
                ),
                onEdit: (index) => _edit(day, index),
                onRemove: (index) => setState(
                  () => _drafts = removeInterval(drafts, day.dayOfWeek, index),
                ),
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk6),
      const SectionHeader('Özel günler ve tatiller'),
      Text(
        'O gün haftalık saatlerin yerine geçer.',
        style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
      ),
      const SizedBox(height: OmvilaBosluk.bosluk3),
      SurfaceCard(
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final group in groups) ...[
              _OverrideRow(group: group, onRemove: () => _remove(data, group)),
              Divider(height: 1, color: r.cizgi),
            ],
            Padding(
              padding: const EdgeInsets.all(OmvilaBosluk.bosluk2),
              child: Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => showSpecialDaySheet(
                    context,
                    branchId: data.branch.id,
                    today: branchToday(
                      ref.read(clockProvider),
                      data.branch.timeZone,
                    ),
                  ),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Özel gün ekle'),
                ),
              ),
            ),
          ],
        ),
      ),
    ];
  }
}

class _DayRow extends StatelessWidget {
  const new({
    required this.day,
    required this.error,
    required this.onOpen,
    required this.onEdit,
    required this.onRemove,
  });

  final DayDraft day;
  final String? error;
  final ValueChanged<bool> onOpen;
  final ValueChanged<int?> onEdit;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final name = dayNames[day.dayOfWeek - 1];
    final message = error;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk4,
        OmvilaBosluk.bosluk2,
        OmvilaBosluk.bosluk3,
        OmvilaBosluk.bosluk3,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  name,
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
              ),
              if (!day.open)
                Text(
                  'Kapalı',
                  style: OmvilaYazi.ikincil.copyWith(color: r.metinIkincil),
                ),
              Semantics(
                label: '$name açık',
                child: Switch(value: day.open, onChanged: onOpen),
              ),
            ],
          ),
          if (day.open)
            Wrap(
              spacing: OmvilaBosluk.bosluk2,
              runSpacing: OmvilaBosluk.bosluk2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final (n, i) in day.intervals.indexed) ...[
                  _IntervalPill(
                    interval: i,
                    onEdit: () => onEdit(n),
                    onRemove: () => onRemove(n),
                  ),
                  if (endsNextDay(i))
                    Text(
                      'ertesi gün ${i.end}',
                      style: OmvilaYazi.aciklama.copyWith(
                        color: r.metinIkincil,
                      ),
                    ),
                ],
                if (day.intervals.length < maxIntervalsPerDay)
                  TextButton.icon(
                    onPressed: () => onEdit(null),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('Aralık'),
                  ),
              ],
            ),
          if (message != null)
            Padding(
              padding: const EdgeInsets.only(top: OmvilaBosluk.bosluk2),
              child: Text(
                message,
                style: OmvilaYazi.aciklama.copyWith(color: r.hata),
              ),
            ),
        ],
      ),
    );
  }
}

/// "10:00 – 13:00"; dokununca saat değiştirme ve kaldırma menüsü.
class _IntervalPill extends StatelessWidget {
  const new({
    required this.interval,
    required this.onEdit,
    required this.onRemove,
  });

  final IntervalDraft interval;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final label = '${interval.start} – ${interval.end}';
    return PopupMenuButton<bool>(
      tooltip: label,
      onSelected: (edit) => edit ? onEdit() : onRemove(),
      itemBuilder: (_) => const [
        PopupMenuItem(value: true, child: Text('Saati değiştir')),
        PopupMenuItem(value: false, child: Text('Aralığı kaldır')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: OmvilaBosluk.bosluk3,
          vertical: OmvilaBosluk.bosluk2,
        ),
        decoration: BoxDecoration(
          color: r.zeminYukseltilmis,
          borderRadius: BorderRadius.circular(OmvilaKose.koseTam),
          border: Border.all(color: r.cizgi),
        ),
        child: Text(
          label,
          style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
        ),
      ),
    );
  }
}

class _OverrideRow extends StatelessWidget {
  const new({required this.group, required this.onRemove});

  final OverrideGroup group;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final r = context.omvilaRenkler;
    final date = dateRangeLabel(group.from, group.to);
    final note = group.override.note;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        OmvilaBosluk.bosluk4,
        OmvilaBosluk.bosluk3,
        OmvilaBosluk.bosluk2,
        OmvilaBosluk.bosluk3,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  note == null || note.isEmpty ? date : '$date · $note',
                  style: OmvilaYazi.govdeGuclu.copyWith(color: r.metin),
                ),
                Text(
                  overrideSummary(group),
                  style: OmvilaYazi.aciklama.copyWith(color: r.metinIkincil),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: '$date özel gününü kaldır',
            onPressed: onRemove,
            icon: Icon(LucideIcons.trash2, size: 20, color: r.metin),
          ),
        ],
      ),
    );
  }
}
