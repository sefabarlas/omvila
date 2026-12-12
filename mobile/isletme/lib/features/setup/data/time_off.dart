import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// İzin türü adları (salon paneliyle aynı; panelden eklenen Mola ve Hastalık
/// da okunur).
String timeOffTypeLabel(TimeOffTypeEnum type) => switch (type) {
  TimeOffTypeEnum.leave => 'Yıllık izin',
  TimeOffTypeEnum.training => 'Eğitim',
  TimeOffTypeEnum.sick => 'Hastalık',
  TimeOffTypeEnum.break_ => 'Mola',
  _ => 'Diğer',
};

/// İzin ekle'deki türler (IzinEkle).
const List<(TimeOffCreateTypeEnum, String)> timeOffChoices = [
  (TimeOffCreateTypeEnum.leave, 'Yıllık izin'),
  (TimeOffCreateTypeEnum.training, 'Eğitim'),
  (TimeOffCreateTypeEnum.other, 'Diğer'),
];

/// Takvim sorgusunun en uzun aralığı (manageGetCalendar: en fazla 31 gün).
const maxTimeOffCheckDays = 31;

/// "24–26 Aralık", "31 Aralık", "28 Şubat – 2 Mart".
String dateRangeText(String from, String to) {
  final end = formatDate(to, DateStyle.dayMonth);
  if (from == to) {
    return end;
  }

  return from.substring(0, 7) == to.substring(0, 7)
      ? '${formatDate(from, DateStyle.day)}–$end'
      : '${formatDate(from, DateStyle.dayMonth)} – $end';
}

/// İzin satırı: ("24–26 Aralık", "Yıllık izin · tüm gün") veya
/// ("24 Aralık", "Eğitim · 13:00–16:00"). Tüm gün izninin bitişi dahil
/// değildir (ertesi gün 00:00).
({String title, String detail}) timeOffLabel(TimeOff t, String timeZone) {
  final from = toBranchDate(t.startUtc, timeZone);
  final type = timeOffTypeLabel(t.type);
  if (t.isAllDay) {
    final to = toBranchDate(
      t.endUtc.subtract(const Duration(minutes: 1)),
      timeZone,
    );
    return (title: dateRangeText(from, to), detail: '$type · tüm gün');
  }

  final range =
      '${formatTime(t.startUtc, timeZone)}–${formatTime(t.endUtc, timeZone)}';
  return (title: dateRangeText(from, from), detail: '$type · $range');
}

/// İzin ekle formu (IzinEkle, IzinEkleSaatli).
class TimeOffDraft {
  /// Bugünden başlayan tüm gün izni.
  new({required String today}) : from = today, to = today;

  /// Başlangıç (saatli izinde tek gün).
  String from;

  /// Bitiş (dahil; yalnız tüm gün).
  String to;

  /// Tüm gün.
  bool allDay = true;

  /// Saatli izinde başlangıç ("13:00").
  String? start;

  /// Saatli izinde bitiş.
  String? end;

  /// Tür.
  TimeOffCreateTypeEnum type = TimeOffCreateTypeEnum.leave;

  /// Son gün (saatli izinde başlangıç günü).
  String get lastDay => allDay ? to : from;

  /// Hata; geçerliyse null.
  String? get error {
    if (allDay && to.compareTo(from) < 0) {
      return 'Bitiş tarihi başlangıçtan önce olamaz.';
    }

    if (!allDay) {
      final start = this.start;
      final end = this.end;
      if (start == null || end == null) {
        return 'Başlangıç ve bitiş saatini girin.';
      }

      if (end.compareTo(start) <= 0) {
        return 'Bitiş saati başlangıçtan sonra olmalı.';
      }
    }

    return null;
  }

  /// Saatli izinde UTC aralığı.
  ({DateTime start, DateTime end})? window(String timeZone) =>
      allDay || error != null
      ? null
      : (
          start: localDateTimeToUtc(from, start!, timeZone),
          end: localDateTimeToUtc(from, end!, timeZone),
        );

  /// İstek gövdesi.
  TimeOffCreate toCreate(String timeZone) {
    final w = window(timeZone);
    return TimeOffCreate(
      type: type,
      isAllDay: allDay,
      fromDate: allDay ? parseLocalDate(from) : null,
      toDate: allDay ? parseLocalDate(to) : null,
      startUtc: w?.start,
      endUtc: w?.end,
    );
  }
}

/// İzinle çakışabilecek, hâlâ yapılacak randevu durumları.
const List<AppointmentStatus> _open = [
  AppointmentStatus.draft,
  AppointmentStatus.pendingApproval,
  AppointmentStatus.confirmed,
  AppointmentStatus.checkedIn,
];

/// Kişinin izinle çakışan açık randevu sayısı (bir randevunun birden çok
/// kalemi tek sayılır); saatli izinde yalnız aralıkla örtüşenler.
int countAffected(
  List<CalendarAppointment> appointments,
  String staffId, {
  ({DateTime start, DateTime end})? window,
}) => {
  for (final a in appointments)
    if (a.staffId == staffId &&
        _open.contains(a.status) &&
        (window == null ||
            (a.startUtc.isBefore(window.end) &&
                a.endUtc.isAfter(window.start))))
      a.appointmentId,
}.length;

/// "Bu aralıkta Mert'in 2 randevusu var"; ek alamayan adda "… için".
String affectedTitle(String fullName, int count) {
  final first = fullName.trim().split(RegExp(r'\s+')).first;
  final owner = withGenitive(first);
  return owner == null
      ? 'Bu aralıkta $first için $count randevu var'
      : 'Bu aralıkta $owner $count randevusu var';
}

/// "Pazartesi" … ve aynı saatli ardışık günleri birleştiren özet:
/// [("Salı–Perşembe", "10:00–19:00"), ("Pazar", "Kapalı")].
List<(String, String)> weekSummary(WeeklyHours? hours) {
  const names = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];
  String valueOf(int day) {
    final d = hours?.days.where((x) => x.dayOfWeek == day).firstOrNull;
    if (d == null || d.intervals.isEmpty) {
      return 'Kapalı';
    }

    return d.intervals.map((i) => '${i.start}–${i.end}').join(', ');
  }

  final rows = <(String, String)>[];
  var first = 1;
  for (var day = 1; day <= 7; day++) {
    final value = valueOf(day);
    if (day < 7 && valueOf(day + 1) == value) {
      continue;
    }

    rows.add((
      first == day ? names[day - 1] : '${names[first - 1]}–${names[day - 1]}',
      value,
    ));
    first = day + 1;
  }

  return rows;
}
