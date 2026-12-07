import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_ui/omvila_ui.dart';

/// "Salı 25 Kasım · Kadıköy".
String todayHeader(ManageToday today) =>
    '${formatDate(localDateOf(today.date), DateStyle.weekdayDayMonth)} · '
    '${today.branchName}';

/// "ÇALIŞMA 10–20" (MainBos): ilk başlangıç – son bitiş, şubenin saat
/// diliminde. Tam saatlerde dakika yazılmaz; biri buçuklu ise ikisi de
/// "10:30–19:00". Gece yarısını aşan aralıkta bitiş ertesi günün saatidir
/// ("18–2"). Bugün çalışma saati yoksa null.
String? workingHoursLabel(
  List<TodayWorkingInterval> intervals,
  String timeZone,
) {
  if (intervals.isEmpty) {
    return null;
  }

  // Dünden taşan gece aralığı (T-163) bugünün kendi aralıkları varken etikete
  // girmez: cumartesi "10–19", yalnız taşan aralık varsa "18–2".
  final lastDay = toBranchDate(intervals.last.startUtc, timeZone);
  final own = intervals
      .where((i) => toBranchDate(i.startUtc, timeZone) == lastDay)
      .toList();
  final first = own.first;
  final last = own.last;
  final start = toBranchTime(first.startUtc, timeZone);
  final end = toBranchTime(last.endUtc, timeZone);
  if (start.minute == 0 && end.minute == 0) {
    return '${start.hour}–${end.hour}';
  }

  return '${formatTime(first.startUtc, timeZone)}–'
      '${formatTime(last.endUtc, timeZone)}';
}

/// "50 dk sonra", "1 sa 20 dk sonra"; başlamışsa "Şimdi".
String startsIn(DateTime startUtc, DateTime nowUtc) {
  final minutes = (startUtc.difference(nowUtc).inSeconds / 60).ceil();
  return minutes <= 0 ? 'Şimdi' : '${formatDuration(minutes)} sonra';
}

/// Randevu süresi ("45 dk").
String durationOf(TodayAppointment a) =>
    formatDuration(a.endUtc.difference(a.startUtc).inMinutes);

/// "Saç kesimi · Can": personel adlarının ilk sözcüğü (satır kısa kalır).
String serviceAndStaff(TodayAppointment a) {
  final staff = a.staffNames.map((n) => n.split(' ').first).join(', ');
  return staff.isEmpty ? a.serviceSummary : '${a.serviceSummary} · $staff';
}

/// "Kasım primi" (BentoBlok gibi büyük harfle yazılır: "KASIM PRİMİ").
String commissionLabel(String yearMonth) {
  final month = formatDate('$yearMonth-01', DateStyle.monthYear).split(' ');
  return '${month.first} primi';
}

/// Grafik için ay içi kümülatif prim (kaydı olmayan gün listede yok).
List<int> cumulativeCommission(List<CommissionDayAmount> daily) {
  final sorted = [...daily]..sort((a, b) => a.date.compareTo(b.date));
  var total = 0;
  return [for (final day in sorted) total += day.amountMinor];
}
