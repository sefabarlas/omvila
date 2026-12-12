import 'package:flutter/foundation.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// Aralık taslağı ("10:00", "13:00").
typedef IntervalDraft = ({String start, String end});

/// Bir günün taslağı (ISO gün: 1 = Pazartesi … 7 = Pazar).
@immutable
class DayDraft {
  /// Gün.
  const new({
    required this.dayOfWeek,
    required this.open,
    required this.intervals,
  });

  /// ISO gün.
  final int dayOfWeek;

  /// Açık mı.
  final bool open;

  /// Aralıklar (kapalı günde de yeniden açılırsa diye tutulur).
  final List<IntervalDraft> intervals;

  /// Kopya.
  DayDraft copyWith({bool? open, List<IntervalDraft>? intervals}) => DayDraft(
    dayOfWeek: dayOfWeek,
    open: open ?? this.open,
    intervals: intervals ?? this.intervals,
  );
}

/// Gün adları (salon paneliyle aynı).
const dayNames = [
  'Pazartesi',
  'Salı',
  'Çarşamba',
  'Perşembe',
  'Cuma',
  'Cumartesi',
  'Pazar',
];

/// Sözleşme: günde en fazla 4 aralık (WeeklyHours).
const maxIntervalsPerDay = 4;

/// Sunucudaki saatler → yedi günlük taslak (listede olmayan gün kapalı).
List<DayDraft> toDrafts(WeeklyHours hours) => [
  for (var day = 1; day <= 7; day++)
    _draft(day, hours.days.where((d) => d.dayOfWeek == day).firstOrNull),
];

DayDraft _draft(int day, WeeklyHoursDaysInner? source) => DayDraft(
  dayOfWeek: day,
  open: source != null,
  intervals: [
    for (final i in source?.intervals ?? const <TimeInterval>[])
      (start: i.start, end: i.end),
  ],
);

/// Taslak → gönderilecek saatler (kapalı gün listeye girmez).
WeeklyHours toWeeklyHours(List<DayDraft> drafts) => WeeklyHours(
  days: [
    for (final d in drafts.where((d) => d.open))
      WeeklyHoursDaysInner(
        dayOfWeek: d.dayOfWeek,
        intervals: [
          for (final i in [
            ...d.intervals,
          ]..sort((a, b) => a.start.compareTo(b.start)))
            TimeInterval(start: i.start, end: i.end),
        ],
      ),
  ],
);

/// Gün açılınca önerilen aralıklar: en yakın önceki (yoksa sonraki) açık
/// günün saatleri; hiç açık gün yoksa boş (saat kodda sabit yazılmaz).
List<IntervalDraft> suggestedIntervals(List<DayDraft> drafts, int dayOfWeek) {
  final open = drafts.where((d) => d.open && d.intervals.isNotEmpty);
  final source =
      open.where((d) => d.dayOfWeek < dayOfWeek).lastOrNull ??
      open.where((d) => d.dayOfWeek > dayOfWeek).firstOrNull;
  return [...?source?.intervals];
}

/// Günü açar veya kapatır. Saati olmayan gün açılınca önerilen saatler
/// gelir; kapanan günün saatleri tutulur.
List<DayDraft> setDayOpen(List<DayDraft> drafts, int dayOfWeek, bool open) => [
  for (final d in drafts)
    if (d.dayOfWeek != dayOfWeek)
      d
    else if (!open)
      d.copyWith(open: false)
    else
      d.copyWith(
        open: true,
        intervals: d.intervals.isNotEmpty
            ? d.intervals
            : suggestedIntervals(drafts, dayOfWeek),
      ),
];

/// Aralığı ekler ([index] null) veya değiştirir.
List<DayDraft> putInterval(
  List<DayDraft> drafts,
  int dayOfWeek,
  int? index,
  IntervalDraft interval,
) => [
  for (final d in drafts)
    if (d.dayOfWeek != dayOfWeek)
      d
    else
      d.copyWith(
        intervals: [
          for (final (n, i) in d.intervals.indexed)
            if (n == index) interval else i,
          if (index == null) interval,
        ],
      ),
];

/// Aralığı kaldırır; son aralık kaldırılınca gün kapanır.
List<DayDraft> removeInterval(
  List<DayDraft> drafts,
  int dayOfWeek,
  int index,
) => [
  for (final d in drafts)
    if (d.dayOfWeek != dayOfWeek) d else _without(d, index),
];

DayDraft _without(DayDraft d, int index) {
  final intervals = [
    for (final (n, i) in d.intervals.indexed)
      if (n != index) i,
  ];
  return d.copyWith(open: intervals.isNotEmpty, intervals: intervals);
}

/// Aralık gece yarısını aşıyor mu (T-163): bitiş başlangıçtan önceyse veya
/// 00:00 ise aralık ertesi gün biter.
bool endsNextDay(IntervalDraft i) => i.end.compareTo(i.start) < 0;

({int start, int end}) _span(IntervalDraft i) {
  final start = parseClock(i.start);
  final end = parseClock(i.end);
  return (start: start, end: endsNextDay(i) ? end + 24 * 60 : end);
}

/// Bir günün hatası (T-163): saat yok, aynı başlangıç ve bitiş, ertesi gün
/// sınırını aşan bitiş, örtüşen aralıklar, önceki günden taşan saatlerle
/// örtüşme. Sunucu da aynı kuralları doğrular.
String? dayError(DayDraft day, {String? latestNextDayEnd, DayDraft? previous}) {
  if (!day.open) {
    return null;
  }

  if (day.intervals.isEmpty) {
    return 'Başlangıç ve bitiş saatini girin.';
  }

  if (day.intervals.any((i) => i.end == i.start)) {
    return 'Bitiş saati başlangıçla aynı olamaz.';
  }

  final latest = latestNextDayEnd;
  if (latest != null &&
      day.intervals.any((i) => endsNextDay(i) && i.end.compareTo(latest) > 0)) {
    return 'Ertesi güne taşan aralığın bitişi en geç $latest olabilir.';
  }

  final sorted = day.intervals.map(_span).toList()
    ..sort((a, b) => a.start.compareTo(b.start));
  for (var n = 1; n < sorted.length; n++) {
    if (sorted[n].start < sorted[n - 1].end) {
      return 'Aralıklar örtüşmemeli.';
    }
  }

  final spill = previous != null && previous.open
      ? previous.intervals
            .where(endsNextDay)
            .fold(0, (m, i) => parseClock(i.end) > m ? parseClock(i.end) : m)
      : 0;
  if (spill > 0 && sorted.any((i) => i.start < spill)) {
    return 'Önceki günden taşan saatlerle örtüşüyor.';
  }

  return null;
}

/// Haftanın [index]. gününün hatası; pazartesinin önceki günü pazar.
String? weekDayError(
  List<DayDraft> days,
  int index, {
  String? latestNextDayEnd,
}) => dayError(
  days[index],
  latestNextDayEnd: latestNextDayEnd,
  previous: days[(index + days.length - 1) % days.length],
);

/// Ardışık ve aynı kuraldaki özel günler tek satırda ("Bayram · 3 gün").
@immutable
class OverrideGroup {
  /// Grup.
  const new({
    required this.ids,
    required this.from,
    required this.to,
    required this.override,
  });

  /// Silinecek kayıtlar.
  final List<String> ids;

  /// İlk gün ("2026-12-31").
  final String from;

  /// Son gün.
  final String to;

  /// İlk kayıt (kural).
  final WorkingHoursOverride override;

  /// Gün sayısı.
  int get dayCount => ids.length;
}

String _rule(WorkingHoursOverride o) => [
  o.kind.name,
  o.isClosed,
  o.note ?? '',
  for (final i in o.intervals ?? const <TimeInterval>[]) '${i.start}-${i.end}',
].join('|');

/// Sunucu çok günlük kapanışı gün gün saklar; liste tarih sırasıyla gruplar.
List<OverrideGroup> groupOverrides(List<WorkingHoursOverride> items) {
  final sorted = [...items]..sort((a, b) => a.date.compareTo(b.date));
  final groups = <OverrideGroup>[];
  for (final item in sorted) {
    final date = localDateOf(item.date);
    final last = groups.lastOrNull;
    if (last != null &&
        daysBetween(last.to, date) == 1 &&
        _rule(last.override) == _rule(item)) {
      groups[groups.length - 1] = OverrideGroup(
        ids: [...last.ids, item.id],
        from: last.from,
        to: date,
        override: last.override,
      );
    } else {
      groups.add(
        OverrideGroup(ids: [item.id], from: date, to: date, override: item),
      );
    }
  }

  return groups;
}

/// "Özel saat 10:00–16:00 · Tek gün", "Kapalı · 3 gün".
String overrideSummary(OverrideGroup group) {
  final o = group.override;
  final hours = (o.intervals ?? const <TimeInterval>[])
      .map((i) => '${i.start}–${i.end}')
      .join(', ');
  final rule = o.isClosed ? 'Kapalı' : 'Özel saat $hours';
  return '$rule · ${group.dayCount == 1 ? 'Tek gün' : '${group.dayCount} gün'}';
}
