import 'package:flutter_test/flutter_test.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/features/setup/data/hours.dart';

// Kural: dilim-02 KK5, T-163 (salon-panel hours.ts ile aynı): listede olmayan
// gün kapalı; bitiş başlangıçtan önceyse aralık ertesi güne taşar; aynı saat,
// örtüşme, ertesi gün sınırı ve önceki günden taşan saatle örtüşme hatadır;
// açılan gün en yakın açık günün saatlerini önerir; çok günlü özel gün tek
// satırda gruplanır.
void main() {
  WeeklyHours hours(Map<int, List<(String, String)>> days) =>
      WeeklyHours.fromJson({
        'days': [
          for (final MapEntry(key: day, value: intervals) in days.entries)
            {
              'dayOfWeek': day,
              'intervals': [
                for (final (s, e) in intervals) {'start': s, 'end': e},
              ],
            },
        ],
      });

  test('taslak: listede olmayan gün kapalı; geri dönüşte sıralı', () {
    final drafts = toDrafts(
      hours({
        2: [('14:00', '20:00'), ('10:00', '13:00')],
      }),
    );
    expect(drafts.length, 7);
    expect(drafts[0].open, isFalse);
    expect(drafts[1].open, isTrue);
    final back = toWeeklyHours(drafts).toJson();
    expect(back['days'], [
      {
        'dayOfWeek': 2,
        'intervals': [
          {'start': '10:00', 'end': '13:00'},
          {'start': '14:00', 'end': '20:00'},
        ],
      },
    ]);
  });

  test('gün açılınca önceki açık günün saatleri önerilir', () {
    var drafts = toDrafts(
      hours({
        3: [('10:00', '20:00')],
      }),
    );
    drafts = setDayOpen(drafts, 5, true);
    expect(drafts[4].intervals, [(start: '10:00', end: '20:00')]);
    drafts = setDayOpen(drafts, 1, true);
    expect(drafts[0].intervals, [(start: '10:00', end: '20:00')]);
    expect(setDayOpen(toDrafts(hours({})), 1, true)[0].intervals, isEmpty);
  });

  test('son aralık kaldırılınca gün kapanır; ekleme ve değiştirme', () {
    var drafts = toDrafts(
      hours({
        2: [('10:00', '13:00')],
      }),
    );
    drafts = putInterval(drafts, 2, null, (start: '14:00', end: '20:00'));
    drafts = putInterval(drafts, 2, 0, (start: '09:00', end: '13:00'));
    expect(drafts[1].intervals.first.start, '09:00');
    drafts = removeInterval(drafts, 2, 0);
    drafts = removeInterval(drafts, 2, 0);
    expect(drafts[1].open, isFalse);
  });

  test('hatalar', () {
    DayDraft day(List<IntervalDraft> i) =>
        DayDraft(dayOfWeek: 2, open: true, intervals: i);
    expect(dayError(day([])), 'Başlangıç ve bitiş saatini girin.');
    expect(
      dayError(day([(start: '10:00', end: '10:00')])),
      'Bitiş saati başlangıçla aynı olamaz.',
    );
    expect(
      dayError(
        day([(start: '18:00', end: '04:00')]),
        latestNextDayEnd: '02:00',
      ),
      'Ertesi güne taşan aralığın bitişi en geç 02:00 olabilir.',
    );
    expect(
      dayError(
        day([(start: '10:00', end: '14:00'), (start: '13:00', end: '18:00')]),
      ),
      'Aralıklar örtüşmemeli.',
    );
    expect(dayError(day([(start: '10:00', end: '02:00')])), isNull);
    const previous = DayDraft(
      dayOfWeek: 1,
      open: true,
      intervals: [(start: '20:00', end: '02:00')],
    );
    expect(
      dayError(day([(start: '01:00', end: '05:00')]), previous: previous),
      'Önceki günden taşan saatlerle örtüşüyor.',
    );
    // Pazartesinin önceki günü pazar.
    final week = toDrafts(
      hours({
        1: [('01:00', '05:00')],
        7: [('20:00', '02:00')],
      }),
    );
    expect(weekDayError(week, 0), 'Önceki günden taşan saatlerle örtüşüyor.');
  });

  test('özel günler: ardışık aynı kural tek satır', () {
    WorkingHoursOverride o(String id, String date, {String note = 'Bayram'}) =>
        WorkingHoursOverride.fromJson({
          'id': id,
          'date': date,
          'kind': 'Closure',
          'isClosed': true,
          'note': note,
        });
    final groups = groupOverrides([
      o('c', '2027-03-21'),
      o('a', '2027-03-20'),
      o('b', '2027-03-22'),
      o('d', '2027-03-23', note: 'Başka'),
    ]);
    expect(groups.length, 2);
    expect(groups.first.ids, ['a', 'c', 'b']);
    expect(groups.first.to, '2027-03-22');
    expect(overrideSummary(groups.first), 'Kapalı · 3 gün');
    final short = groupOverrides([
      WorkingHoursOverride.fromJson({
        'id': 'e',
        'date': '2026-12-31',
        'kind': 'ShortDay',
        'isClosed': false,
        'intervals': [
          {'start': '10:00', 'end': '16:00'},
        ],
      }),
    ]);
    expect(overrideSummary(short.single), 'Özel saat 10:00–16:00 · Tek gün');
  });
}
