import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omvila_isletme/features/setup/data/hours.dart';
import 'package:omvila_isletme/shared/pickers.dart';
import 'package:omvila_isletme/shared/ui.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Haftalık saatler kartı (CalismaSaatleri, PersonelSaatleri): yedi gün,
/// açık/kapalı anahtarı, aralık hapları ve "Aralık" ekleme.
class WeekHoursCard extends ConsumerWidget {
  /// Kart.
  const new({
    required this.drafts,
    required this.showErrors,
    required this.onChanged,
    this.latestNextDayEnd,
    super.key,
  });

  /// Yedi günün taslağı.
  final List<DayDraft> drafts;

  /// Gün hataları gösterilsin mi (kaydetmeye basıldıktan sonra).
  final bool showErrors;

  /// Ertesi güne taşan aralığın en geç bitişi.
  final String? latestNextDayEnd;

  /// Değişen taslak.
  final ValueChanged<List<DayDraft>> onChanged;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    DayDraft day,
    int? index,
  ) async {
    final pickers = ref.read(pickersProvider);
    final current = index == null ? null : day.intervals[index];
    final name = dayNames[day.dayOfWeek - 1];
    final start = await pickers.time(
      context,
      initial: current?.start,
      title: '$name başlangıç',
    );
    if (start == null || !context.mounted) {
      return;
    }

    final end = await pickers.time(
      context,
      initial: current?.end,
      title: '$name bitiş',
    );
    if (end == null || !context.mounted) {
      return;
    }

    onChanged(
      putInterval(drafts, day.dayOfWeek, index, (start: start, end: end)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = context.omvilaRenkler;
    return SurfaceCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (final (n, day) in drafts.indexed) ...[
            if (n > 0) Divider(height: 1, color: r.cizgi),
            _DayRow(
              day: day,
              error: showErrors
                  ? weekDayError(drafts, n, latestNextDayEnd: latestNextDayEnd)
                  : null,
              onOpen: (open) =>
                  onChanged(setDayOpen(drafts, day.dayOfWeek, open)),
              onEdit: (index) => _edit(context, ref, day, index),
              onRemove: (index) =>
                  onChanged(removeInterval(drafts, day.dayOfWeek, index)),
            ),
          ],
        ],
      ),
    );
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
