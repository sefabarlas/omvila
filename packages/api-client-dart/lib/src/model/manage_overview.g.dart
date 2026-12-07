// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_overview.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOverviewCWProxy {
  ManageOverview branchId(String branchId);

  ManageOverview branchName(String branchName);

  ManageOverview timeZone(String timeZone);

  ManageOverview date(DateTime date);

  ManageOverview generatedUtc(DateTime generatedUtc);

  ManageOverview todayRevenue(Money todayRevenue);

  ManageOverview todayAppointmentCount(int todayAppointmentCount);

  ManageOverview pendingApproval(
    ManageOverviewPendingApproval? pendingApproval,
  );

  ManageOverview walkIns(ManageOverviewWalkIns? walkIns);

  ManageOverview weeklyOccupancy(ManageOverviewWeeklyOccupancy weeklyOccupancy);

  ManageOverview noShowAfterMinutes(int? noShowAfterMinutes);

  ManageOverview noShows(List<OverviewNoShow>? noShows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOverview call({
    String branchId,
    String branchName,
    String timeZone,
    DateTime date,
    DateTime generatedUtc,
    Money todayRevenue,
    int todayAppointmentCount,
    ManageOverviewPendingApproval? pendingApproval,
    ManageOverviewWalkIns? walkIns,
    ManageOverviewWeeklyOccupancy weeklyOccupancy,
    int? noShowAfterMinutes,
    List<OverviewNoShow>? noShows,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOverview.copyWith(...)` or call `instanceOfManageOverview.copyWith.fieldName(value)` for a single field.
class _$ManageOverviewCWProxyImpl implements _$ManageOverviewCWProxy {
  const _$ManageOverviewCWProxyImpl(this._value);

  final ManageOverview _value;

  @override
  ManageOverview branchId(String branchId) => call(branchId: branchId);

  @override
  ManageOverview branchName(String branchName) => call(branchName: branchName);

  @override
  ManageOverview timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  ManageOverview date(DateTime date) => call(date: date);

  @override
  ManageOverview generatedUtc(DateTime generatedUtc) =>
      call(generatedUtc: generatedUtc);

  @override
  ManageOverview todayRevenue(Money todayRevenue) =>
      call(todayRevenue: todayRevenue);

  @override
  ManageOverview todayAppointmentCount(int todayAppointmentCount) =>
      call(todayAppointmentCount: todayAppointmentCount);

  @override
  ManageOverview pendingApproval(
    ManageOverviewPendingApproval? pendingApproval,
  ) => call(pendingApproval: pendingApproval);

  @override
  ManageOverview walkIns(ManageOverviewWalkIns? walkIns) =>
      call(walkIns: walkIns);

  @override
  ManageOverview weeklyOccupancy(
    ManageOverviewWeeklyOccupancy weeklyOccupancy,
  ) => call(weeklyOccupancy: weeklyOccupancy);

  @override
  ManageOverview noShowAfterMinutes(int? noShowAfterMinutes) =>
      call(noShowAfterMinutes: noShowAfterMinutes);

  @override
  ManageOverview noShows(List<OverviewNoShow>? noShows) =>
      call(noShows: noShows);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOverview(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOverview(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOverview call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? branchName = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? generatedUtc = const $CopyWithPlaceholder(),
    Object? todayRevenue = const $CopyWithPlaceholder(),
    Object? todayAppointmentCount = const $CopyWithPlaceholder(),
    Object? pendingApproval = const $CopyWithPlaceholder(),
    Object? walkIns = const $CopyWithPlaceholder(),
    Object? weeklyOccupancy = const $CopyWithPlaceholder(),
    Object? noShowAfterMinutes = const $CopyWithPlaceholder(),
    Object? noShows = const $CopyWithPlaceholder(),
  }) {
    return ManageOverview(
      branchId: branchId == const $CopyWithPlaceholder() || branchId == null
          ? _value.branchId
          // ignore: cast_nullable_to_non_nullable
          : branchId as String,
      branchName:
          branchName == const $CopyWithPlaceholder() || branchName == null
          ? _value.branchName
          // ignore: cast_nullable_to_non_nullable
          : branchName as String,
      timeZone: timeZone == const $CopyWithPlaceholder() || timeZone == null
          ? _value.timeZone
          // ignore: cast_nullable_to_non_nullable
          : timeZone as String,
      date: date == const $CopyWithPlaceholder() || date == null
          ? _value.date
          // ignore: cast_nullable_to_non_nullable
          : date as DateTime,
      generatedUtc:
          generatedUtc == const $CopyWithPlaceholder() || generatedUtc == null
          ? _value.generatedUtc
          // ignore: cast_nullable_to_non_nullable
          : generatedUtc as DateTime,
      todayRevenue:
          todayRevenue == const $CopyWithPlaceholder() || todayRevenue == null
          ? _value.todayRevenue
          // ignore: cast_nullable_to_non_nullable
          : todayRevenue as Money,
      todayAppointmentCount:
          todayAppointmentCount == const $CopyWithPlaceholder() ||
              todayAppointmentCount == null
          ? _value.todayAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : todayAppointmentCount as int,
      pendingApproval: pendingApproval == const $CopyWithPlaceholder()
          ? _value.pendingApproval
          // ignore: cast_nullable_to_non_nullable
          : pendingApproval as ManageOverviewPendingApproval?,
      walkIns: walkIns == const $CopyWithPlaceholder()
          ? _value.walkIns
          // ignore: cast_nullable_to_non_nullable
          : walkIns as ManageOverviewWalkIns?,
      weeklyOccupancy:
          weeklyOccupancy == const $CopyWithPlaceholder() ||
              weeklyOccupancy == null
          ? _value.weeklyOccupancy
          // ignore: cast_nullable_to_non_nullable
          : weeklyOccupancy as ManageOverviewWeeklyOccupancy,
      noShowAfterMinutes: noShowAfterMinutes == const $CopyWithPlaceholder()
          ? _value.noShowAfterMinutes
          // ignore: cast_nullable_to_non_nullable
          : noShowAfterMinutes as int?,
      noShows: noShows == const $CopyWithPlaceholder()
          ? _value.noShows
          // ignore: cast_nullable_to_non_nullable
          : noShows as List<OverviewNoShow>?,
    );
  }
}

extension $ManageOverviewCopyWith on ManageOverview {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOverview.copyWith(...)` or `instanceOfManageOverview.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOverviewCWProxy get copyWith => _$ManageOverviewCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOverview _$ManageOverviewFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageOverview', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'branchId',
          'branchName',
          'timeZone',
          'date',
          'generatedUtc',
          'todayRevenue',
          'todayAppointmentCount',
          'pendingApproval',
          'walkIns',
          'weeklyOccupancy',
        ],
      );
      final val = ManageOverview(
        branchId: $checkedConvert('branchId', (v) => v as String),
        branchName: $checkedConvert('branchName', (v) => v as String),
        timeZone: $checkedConvert('timeZone', (v) => v as String),
        date: $checkedConvert(
          'date',
          (v) => const DateOnlyConverter().fromJson(v as String),
        ),
        generatedUtc: $checkedConvert(
          'generatedUtc',
          (v) => DateTime.parse(v as String),
        ),
        todayRevenue: $checkedConvert(
          'todayRevenue',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        todayAppointmentCount: $checkedConvert(
          'todayAppointmentCount',
          (v) => (v as num).toInt(),
        ),
        pendingApproval: $checkedConvert(
          'pendingApproval',
          (v) => v == null
              ? null
              : ManageOverviewPendingApproval.fromJson(
                  v as Map<String, dynamic>,
                ),
        ),
        walkIns: $checkedConvert(
          'walkIns',
          (v) => v == null
              ? null
              : ManageOverviewWalkIns.fromJson(v as Map<String, dynamic>),
        ),
        weeklyOccupancy: $checkedConvert(
          'weeklyOccupancy',
          (v) =>
              ManageOverviewWeeklyOccupancy.fromJson(v as Map<String, dynamic>),
        ),
        noShowAfterMinutes: $checkedConvert(
          'noShowAfterMinutes',
          (v) => (v as num?)?.toInt(),
        ),
        noShows: $checkedConvert(
          'noShows',
          (v) => (v as List<dynamic>?)
              ?.map((e) => OverviewNoShow.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageOverviewToJson(ManageOverview instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'branchName': instance.branchName,
      'timeZone': instance.timeZone,
      'date': const DateOnlyConverter().toJson(instance.date),
      'generatedUtc': instance.generatedUtc.toIso8601String(),
      'todayRevenue': instance.todayRevenue.toJson(),
      'todayAppointmentCount': instance.todayAppointmentCount,
      'pendingApproval': instance.pendingApproval?.toJson(),
      'walkIns': instance.walkIns?.toJson(),
      'weeklyOccupancy': instance.weeklyOccupancy.toJson(),
      'noShowAfterMinutes': ?instance.noShowAfterMinutes,
      'noShows': ?instance.noShows?.map((e) => e.toJson()).toList(),
    };
