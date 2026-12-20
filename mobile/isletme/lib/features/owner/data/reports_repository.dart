import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_isletme/features/setup/data/staff_repository.dart'
    show weekStartOf;
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Raporlar dönemi (panelle aynı).
enum ReportPeriod {
  /// Bugün.
  day,

  /// Bu haftanın Pazartesi'si – bugün.
  week,

  /// Ayın 1'i – bugün.
  month,
}

/// Dönemin aralığı (yerel günler, iki uç dahil); sorgu bugünde biter.
({String from, String to}) periodRange(ReportPeriod p, String today) =>
    switch (p) {
      ReportPeriod.day => (from: today, to: today),
      ReportPeriod.week => (from: weekStartOf(today), to: today),
      ReportPeriod.month => (from: '${today.substring(0, 7)}-01', to: today),
    };

/// Raporlar ekranının verisi; prim tablosu commission.view yoksa null.
typedef ReportData = ({
  String branchName,
  ReportOverview overview,
  CommissionReport? commissions,
});

/// Raporlar ve prim (Raporlar, RaporlarBos; report.view): seçili şube.
final FutureProviderFamily<ReportData, ({String from, String to})>
reportProvider = FutureProvider.autoDispose
    .family<ReportData, ({String from, String to})>((ref, range) async {
      final session = (await ref.watch(authControllerProvider.future))!;
      final branch = await watchCurrentBranch(ref);
      final api = ref.watch(apiProvider).getManageReportsApi();
      final from = parseLocalDate(range.from);
      final to = parseLocalDate(range.to);
      final (overview, commissions) = await (
        _call(
          () => api.manageGetReportOverview(
            branchId: branch.id,
            from: from,
            to: to,
          ),
        ),
        session.can('commission.view')
            ? _call(
                () => api.manageGetCommissionReport(
                  branchId: branch.id,
                  from: from,
                  to: to,
                ),
              )
            : Future<CommissionReport?>.value(),
      ).wait;
      return (
        branchName: branch.name,
        overview: overview,
        commissions: commissions,
      );
    });

/// Hiç veri yok (RaporlarBos): tutarlar 0, oranlar null.
bool isEmptyReport(ReportOverview r) =>
    r.earnedRevenue.amountMinor == 0 &&
    r.collections.amountMinor == 0 &&
    r.completedAppointmentCount == 0 &&
    r.noShow.count == 0 &&
    r.online.appointmentCount == 0 &&
    r.dailyCollections.every((d) => d.amountMinor == 0);

/// "%46" (oran tam sayıya yuvarlanır).
String formatPercent(num value) => '%${value.round()}';

/// "+%9", "−%3".
String formatChange(num value) {
  final v = value.round();
  return '${v < 0 ? '−' : '+'}%${v.abs()}';
}

/// "Pzt kapalı", "Pzt ve Paz kapalı" (dar ekran); ikiden fazlaysa
/// "Kapalı günler çizgiyle işaretli".
String? closedDaysLabel(List<String> closedDays) {
  final names = {
    for (final d in closedDays) formatDate(d, DateStyle.weekdayShort),
  };
  if (names.isEmpty) {
    return null;
  }

  return names.length > 2
      ? 'Kapalı günler çizgiyle işaretli'
      : '${names.join(' ve ')} kapalı';
}
