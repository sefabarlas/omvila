import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:omvila_api/omvila_api.dart';
import 'package:omvila_isletme/app/providers.dart';
import 'package:omvila_isletme/features/auth/data/auth_controller.dart';
import 'package:omvila_isletme/features/branches/data/branch_selection.dart';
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

/// Personel (Personel, PersonelBos): seçili şubenin etkin personeli; birden çok
/// kişi varsa haftalık randevu (commission.view) ve doluluk (report.view).
final FutureProvider<StaffListData> staffListProvider =
    FutureProvider.autoDispose<StaffListData>((ref) async {
      final session = (await ref.watch(authControllerProvider.future))!;
      final api = ref.watch(apiProvider);
      final branch = await watchCurrentBranch(ref);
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

/// Personel detayı (PersonelDetay): kayıt, haftalık sayılar, yaklaşan
/// izinler ve şubenin hizmetleri.
typedef StaffDetailData = ({
  String branchId,
  String branchName,
  String today,
  StaffDetail staff,
  StaffStats? stats,
  List<TimeOff> timeOff,
  List<Service> services,
});

/// Kişinin seçili şubedeki haftalık saatleri; yoksa null.
WeeklyHours? staffHoursIn(StaffDetail staff, String branchId) =>
    staff.workingHours.where((w) => w.branchId == branchId).firstOrNull?.hours;

/// Personel detayı.
final FutureProviderFamily<StaffDetailData, String> staffDetailProvider =
    FutureProvider.autoDispose.family<StaffDetailData, String>((
      ref,
      staffId,
    ) async {
      final api = ref.watch(apiProvider).getManageStaffApi();
      final today = branchToday(ref.read(clockProvider), defaultTimeZone);
      final (list, catalog, staff, timeOff) = await (
        ref.watch(staffListProvider.future),
        ref.watch(catalogServicesProvider.future),
        _call(() => api.manageGetStaff(staffId: staffId)),
        _call(
          () => api.manageListTimeOff(
            staffId: staffId,
            from: parseLocalDate(today),
          ),
        ),
      ).wait;
      return (
        branchId: list.branchId,
        branchName: list.branchName,
        today: today,
        staff: staff,
        stats: list.stats[staffId],
        timeOff: [...timeOff.items]
          ..sort((a, b) => a.startUtc.compareTo(b.startUtc)),
        services: [
          for (final s in catalog.services)
            if (s.isActive) s,
        ],
      );
    });

/// İzin uyarısı sorgusu: şube, kişi, ilk ve son gün.
typedef AffectedQuery = ({
  String branchId,
  String staffId,
  String from,
  String to,
});

/// İzin aralığındaki takvim randevuları (IzinEkle uyarısı); okunamazsa
/// boş liste (uyarı gösterilmez, kayıttan sonra sunucunun yanıtı esastır).
final FutureProviderFamily<List<CalendarAppointment>, AffectedQuery>
affectedAppointmentsProvider = FutureProvider.autoDispose
    .family<List<CalendarAppointment>, AffectedQuery>((ref, q) async {
      try {
        final view = await _call(
          () => ref
              .watch(apiProvider)
              .getManageCalendarApi()
              .manageGetCalendar(
                branchId: q.branchId,
                from: parseLocalDate(q.from),
                to: parseLocalDate(q.to),
                staffIds: [q.staffId],
              ),
        );
        return view.appointments;
      } on ApiProblem {
        return const [];
      }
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
      ..invalidate(staffDetailProvider)
      ..invalidate(onboardingProvider);
  }

  /// Kişi bilgileri, prim, rol, unvan, online veya pasifleştirme (If-Match).
  /// Üretilmiş istemci boş unvanı, görünen adı ve bio'yu null olarak
  /// gönderir (PATCH'te siler); bu yüzden üçü her istekte mevcut değeriyle
  /// gider. [title] verilirse yeni unvan (null: unvanı kaldır). [phone] E.164;
  /// değişince üyelik yeni numaraya taşınır, [sendInvite] davet SMS'i
  /// (T-182).
  Future<StaffDetail> update(
    StaffDetail staff, {
    String? fullName,
    String? phone,
    bool? sendInvite,
    String? calendarColor,
    Commission? commission,
    StaffUpdateRoleEnum? role,
    String? Function()? title,
    bool? isBookableOnline,
    bool? isActive,
  }) async {
    final saved = await _call(
      () => _api.manageUpdateStaff(
        ifMatch: ifMatch(staff.version),
        staffId: staff.id,
        staffUpdate: StaffUpdate(
          fullName: fullName,
          phone: phone,
          sendInvite: phone == null ? null : sendInvite,
          calendarColor: calendarColor,
          serviceCommissionPercent: commission?.service,
          saleCommissionPercent: commission?.sale,
          displayName: staff.displayName,
          bio: staff.bio,
          title: title == null ? staff.title : title(),
          role: role,
          isBookableOnline: isBookableOnline,
          isActive: isActive,
        ),
      ),
    );
    _refresh();
    return saved;
  }

  /// Verdiği hizmetler; hizmete özel prim korunur.
  Future<void> setServices(
    StaffDetail staff,
    Map<String, ServiceOverride> services,
  ) async {
    final commissions = {
      for (final a in staff.services) a.serviceId: a.commissionPercentOverride,
    };
    await _call(
      () => _api.manageSetStaffServices(
        ifMatch: ifMatch(staff.version),
        staffId: staff.id,
        manageSetStaffServicesRequest: ManageSetStaffServicesRequest(
          items: [
            for (final MapEntry(key: id, value: o) in services.entries)
              StaffServiceAssignment(
                serviceId: id,
                durationOverrideMinutes: o.durationMinutes,
                surcharge: o.surchargeMinor == null
                    ? null
                    : Money(
                        amountMinor: o.surchargeMinor!,
                        currency: MoneyCurrencyEnum.TRY,
                      ),
                commissionPercentOverride: commissions[id],
              ),
          ],
        ),
      ),
    );
    _refresh();
  }

  /// Kişinin bir şubedeki haftalık saatleri (If-Match: saatlerin sürümü,
  /// yoksa kaydın).
  Future<void> setHours(
    StaffDetail staff,
    String branchId,
    WeeklyHours hours,
  ) async {
    await _call(
      () => _api.manageSetStaffWorkingHours(
        ifMatch: ifMatch(
          staffHoursIn(staff, branchId)?.version ?? staff.version,
        ),
        staffId: staff.id,
        branchId: branchId,
        weeklyHours: hours,
      ),
    );
    _refresh();
  }

  /// Şubenin haftalık saatleri ("İşletme saatlerini kopyala").
  Future<WeeklyHours> branchHours(String branchId) => _call(
    () => _ref
        .read(apiProvider)
        .getManageBranchesApi()
        .manageGetBranchWorkingHours(branchId: branchId),
  );

  /// İzin ekler; etkilenen randevular döner.
  Future<TimeOffCreated> addTimeOff(
    String staffId,
    TimeOffCreate create,
  ) async {
    final created = await _call(
      () => _api.manageCreateTimeOff(staffId: staffId, timeOffCreate: create),
    );
    _ref.invalidate(staffDetailProvider(staffId));
    return created;
  }

  /// İzni siler.
  Future<void> removeTimeOff(String staffId, String timeOffId) async {
    await _call(
      () => _api.manageDeleteTimeOff(staffId: staffId, timeOffId: timeOffId),
    );
    _ref.invalidate(staffDetailProvider(staffId));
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
