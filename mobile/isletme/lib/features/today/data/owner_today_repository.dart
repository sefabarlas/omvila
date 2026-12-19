import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

Future<T?> _optional<T>(bool allowed, Future<T> Function() load) =>
    allowed ? load() : Future<T?>.value();

/// Sahip özeti (MainSahip): bento ve "Dikkat isteyenler". Onay kuyruğu
/// appointment.approve, tekrar zamanı customer.phone.view izniyle okunur.
typedef OwnerToday = ({
  ManageOverview overview,
  PendingApprovalList? queue,
  ManageListRebookDueCustomers200Response? rebook,
  DateTime fetchedAt,
});

/// Sahip özeti; report.view yoksa null (personel özeti Bugün'dür).
final FutureProvider<OwnerToday?> ownerTodayProvider =
    FutureProvider.autoDispose<OwnerToday?>((ref) async {
      final session = await ref.watch(authControllerProvider.future);
      if (session == null || !session.can('report.view')) {
        return null;
      }

      final api = ref.watch(apiProvider);
      final clock = ref.watch(clockProvider);
      final branchId = (await watchCurrentBranch(ref)).id;
      final (overview, queue, rebook) = await (
        _call(
          () => api.getManageReportsApi().manageGetOverview(branchId: branchId),
        ),
        _optional(
          session.can('appointment.approve'),
          () => _call(
            () => api.getManageCalendarApi().manageListPendingApprovals(
              branchId: branchId,
            ),
          ),
        ),
        _optional(
          session.can('customer.phone.view'),
          () => _call(
            () => api.getManageCustomersApi().manageListRebookDueCustomers(
              limit: 2,
            ),
          ),
        ),
      ).wait;
      return (
        overview: overview,
        queue: queue,
        rebook: rebook,
        fetchedAt: clock.now(),
      );
    });

/// Kapora bekleyen talep (müşteri bildirdiyse de).
bool depositAwaitedItem(PendingApprovalItem i) =>
    i.depositStatus == DepositStatus.awaiting ||
    i.depositStatus == DepositStatus.customerReported;

/// "ilki 1 sa 35 dk içinde iptal olur"; süre geçtiyse "süre doldu".
String holdLine(DateTime expiresUtc, DateTime now) {
  final minutes = (expiresUtc.difference(now).inSeconds / 60).ceil();
  return minutes > 0
      ? 'ilki ${formatDuration(minutes)} içinde iptal olur'
      : 'süre doldu';
}

/// "14:30 · havale işaretlenmedi · 1 sa 20 dk kaldı".
String depositLine(PendingApprovalItem i, DateTime now) {
  final minutes = (i.holdExpiresUtc.difference(now).inSeconds / 60).ceil();
  return [
    formatTime(i.startUtc, i.timeZone),
    if (i.depositStatus == DepositStatus.customerReported)
      'Havale bildirildi · kontrol edin'
    else
      'havale işaretlenmedi',
    // Kapora isteği ulaşmadıysa otomatik iptal yoktur (T-177).
    if (i.autoCancelDisabled ?? false)
      'müşteriye ulaşılamadı, arayın'
    else if (minutes > 0)
      '${formatDuration(minutes)} kaldı'
    else
      'süre doldu',
  ].join(' · ');
}

/// "12:30 randevusu · 15 dk içinde check-in yapılmadı".
String noShowLine(OverviewNoShow n, int? afterMinutes, String timeZone) {
  final time = '${formatTime(n.startUtc, timeZone)} randevusu';
  return afterMinutes == null
      ? time
      : '$time · $afterMinutes dk içinde check-in yapılmadı';
}

/// "Burcu Aydın, Seda Yıldız ve 4 kişi daha".
String rebookNames(ManageListRebookDueCustomers200Response r) {
  final names = r.items.map((c) => c.fullName).join(', ');
  final rest = r.total - r.items.length;
  return rest > 0 ? '$names ve $rest kişi daha' : names;
}
