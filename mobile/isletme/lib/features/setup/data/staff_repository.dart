import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/calendar/presentation/calendar_screen.dart'
    show defaultTimeZone;
import 'package:omvila_isletme/features/new_appointment/data/booking_repository.dart';
import 'package:omvila_isletme/features/setup/data/services_repository.dart';
import 'package:omvila_isletme/features/setup/data/staff_form.dart';
import 'package:omvila_isletme/features/today/data/onboarding_repository.dart';
import 'package:omvila_ui/omvila_ui.dart';

Future<T> _call<T>(Future<Response<T>> Function() request) async {
  try {
    return (await request()).data as T;
  } on DioException catch (e) {
    throw ApiProblem.fromDioException(e);
  }
}

/// Kart istatistiği: bu haftanın tamamlanan randevuları ve doluluğu; izin
/// yoksa veya rapor okunamazsa null (sahte sayı gösterilmez).
typedef StaffStats = ({int? weekAppointments, int? occupancyPercent});

/// Personel ekranının verisi (Personel, PersonelBos).
typedef StaffListData = ({
  String branchId,
  String branchName,
  List<StaffSummary> staff,
  Map<String, StaffStats> stats,
});

/// Bu haftanın Pazartesi'si (yerel gün).
String weekStartOf(String localDate) =>
    addDays(localDate, 1 - parseLocalDate(localDate).weekday);

Future<T?> _optional<T>(bool allowed, Future<T> Function() load) async {
  if (!allowed) {
    return null;
  }

  try {
    return await load();
  } on ApiProblem {
    return null;
  }
}

/// Personel (Personel, PersonelBos): ilk şubenin etkin personeli; birden çok
/// kişi varsa haftalık randevu (commission.view) ve doluluk (report.view).
final FutureProvider<StaffListData> staffListProvider =
    FutureProvider.autoDispose<StaffListData>((ref) async {
      final session = await ref.watch(authControllerProvider.future);
      final api = ref.watch(apiProvider);
      final branch = session!.branches.first;
      final staff = await ref.watch(staffProvider(branch.id).future);
      final stats = <String, StaffStats>{};
      if (staff.length > 1) {
        final today = branchToday(ref.read(clockProvider), defaultTimeZone);
        final reports = api.getManageReportsApi();
        final (commissions, overview) = await (
          _optional(
            session.can('commission.view'),
            () => _call(
              () => reports.manageGetCommissionReport(
                branchId: branch.id,
                from: parseLocalDate(weekStartOf(today)),
                to: parseLocalDate(today),
              ),
            ),
          ),
          _optional(
            session.can('report.view'),
            () => _call(() => reports.manageGetOverview(branchId: branch.id)),
          ),
        ).wait;
        for (final s in staff) {
          final week = commissions?.items.where((r) => r.staffId == s.id);
          final occupancy = overview?.weeklyOccupancy.staff.where(
            (r) => r.staffId == s.id,
          );
          stats[s.id] = (
            weekAppointments: week == null || week.isEmpty
                ? null
                : week.first.appointmentCount,
            occupancyPercent: occupancy == null || occupancy.isEmpty
                ? null
                : occupancy.first.percent,
          );
        }
      }

      return (
        branchId: branch.id,
        branchName: branch.name,
        staff: staff,
        stats: stats,
      );
    });

/// Personel ekle verisi: şubenin hizmetleri ve kullanılan renkler.
typedef StaffFormData = ({
  String branchId,
  String branchName,
  List<Service> services,
  Set<String> colorsInUse,
});

/// Personel ekle (PersonelEkle).
final FutureProvider<StaffFormData> staffFormProvider =
    FutureProvider.autoDispose<StaffFormData>((ref) async {
      final (list, catalog) = await (
        ref.watch(staffListProvider.future),
        ref.watch(catalogServicesProvider.future),
      ).wait;
      return (
        branchId: list.branchId,
        branchName: list.branchName,
        services: [
          for (final s in catalog.services)
            if (s.isActive) s,
        ],
        colorsInUse: {
          for (final s in list.staff) s.calendarColor.toUpperCase(),
        },
      );
    });

/// Personel işlemleri.
final staffActionsProvider = Provider<StaffActions>(StaffActions.new);

/// Personel ekleme ve "tek başıma çalışıyorum".
class StaffActions {
  /// İşlemler.
  const new(this._ref);

  final Ref _ref;

  ManageStaffApi get _api => _ref.read(apiProvider).getManageStaffApi();

  void _refresh() {
    _ref
      ..invalidate(staffProvider)
      ..invalidate(staffListProvider)
      ..invalidate(onboardingProvider);
  }

  /// Personeli ekler; saatler şubeden kopyalanır.
  Future<StaffDetail> create(
    String branchId,
    StaffDraft draft,
    String idempotencyKey,
  ) async {
    final staff = await _call(
      () => _api.manageCreateStaff(
        idempotencyKey: idempotencyKey,
        staffCreate: draft.toCreate(branchId),
      ),
    );
    _refresh();
    return staff;
  }

  /// Kurulumda ekip adımını tamamlar (SoloConfirmed).
  Future<void> confirmSolo() async {
    await _call(
      () => _ref
          .read(apiProvider)
          .getManageSessionApi()
          .manageRecordOnboardingEvent(
            manageRecordOnboardingEventRequest:
                ManageRecordOnboardingEventRequest(
                  event:
                      ManageRecordOnboardingEventRequestEventEnum.soloConfirmed,
                ),
          ),
    );
    _refresh();
  }
}
