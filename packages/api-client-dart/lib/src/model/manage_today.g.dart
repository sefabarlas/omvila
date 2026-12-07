// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_today.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageTodayCWProxy {
  ManageToday branchId(String branchId);

  ManageToday branchName(String branchName);

  ManageToday timeZone(String timeZone);

  ManageToday date(DateTime date);

  ManageToday generatedUtc(DateTime generatedUtc);

  ManageToday next(TodayAppointment? next);

  ManageToday pendingApprovalCount(int? pendingApprovalCount);

  ManageToday walkIns(TodayWalkInSummary? walkIns);

  ManageToday commission(TodayCommission? commission);

  ManageToday completedCount(int completedCount);

  ManageToday totalCount(int totalCount);

  ManageToday items(List<TodayAppointment> items);

  ManageToday workingHours(List<TodayWorkingInterval>? workingHours);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageToday(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageToday(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageToday call({
    String branchId,
    String branchName,
    String timeZone,
    DateTime date,
    DateTime generatedUtc,
    TodayAppointment? next,
    int? pendingApprovalCount,
    TodayWalkInSummary? walkIns,
    TodayCommission? commission,
    int completedCount,
    int totalCount,
    List<TodayAppointment> items,
    List<TodayWorkingInterval>? workingHours,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageToday.copyWith(...)` or call `instanceOfManageToday.copyWith.fieldName(value)` for a single field.
class _$ManageTodayCWProxyImpl implements _$ManageTodayCWProxy {
  const _$ManageTodayCWProxyImpl(this._value);

  final ManageToday _value;

  @override
  ManageToday branchId(String branchId) => call(branchId: branchId);

  @override
  ManageToday branchName(String branchName) => call(branchName: branchName);

  @override
  ManageToday timeZone(String timeZone) => call(timeZone: timeZone);

  @override
  ManageToday date(DateTime date) => call(date: date);

  @override
  ManageToday generatedUtc(DateTime generatedUtc) =>
      call(generatedUtc: generatedUtc);

  @override
  ManageToday next(TodayAppointment? next) => call(next: next);

  @override
  ManageToday pendingApprovalCount(int? pendingApprovalCount) =>
      call(pendingApprovalCount: pendingApprovalCount);

  @override
  ManageToday walkIns(TodayWalkInSummary? walkIns) => call(walkIns: walkIns);

  @override
  ManageToday commission(TodayCommission? commission) =>
      call(commission: commission);

  @override
  ManageToday completedCount(int completedCount) =>
      call(completedCount: completedCount);

  @override
  ManageToday totalCount(int totalCount) => call(totalCount: totalCount);

  @override
  ManageToday items(List<TodayAppointment> items) => call(items: items);

  @override
  ManageToday workingHours(List<TodayWorkingInterval>? workingHours) =>
      call(workingHours: workingHours);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageToday(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageToday(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageToday call({
    Object? branchId = const $CopyWithPlaceholder(),
    Object? branchName = const $CopyWithPlaceholder(),
    Object? timeZone = const $CopyWithPlaceholder(),
    Object? date = const $CopyWithPlaceholder(),
    Object? generatedUtc = const $CopyWithPlaceholder(),
    Object? next = const $CopyWithPlaceholder(),
    Object? pendingApprovalCount = const $CopyWithPlaceholder(),
    Object? walkIns = const $CopyWithPlaceholder(),
    Object? commission = const $CopyWithPlaceholder(),
    Object? completedCount = const $CopyWithPlaceholder(),
    Object? totalCount = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? workingHours = const $CopyWithPlaceholder(),
  }) {
    return ManageToday(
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
      next: next == const $CopyWithPlaceholder()
          ? _value.next
          // ignore: cast_nullable_to_non_nullable
          : next as TodayAppointment?,
      pendingApprovalCount: pendingApprovalCount == const $CopyWithPlaceholder()
          ? _value.pendingApprovalCount
          // ignore: cast_nullable_to_non_nullable
          : pendingApprovalCount as int?,
      walkIns: walkIns == const $CopyWithPlaceholder()
          ? _value.walkIns
          // ignore: cast_nullable_to_non_nullable
          : walkIns as TodayWalkInSummary?,
      commission: commission == const $CopyWithPlaceholder()
          ? _value.commission
          // ignore: cast_nullable_to_non_nullable
          : commission as TodayCommission?,
      completedCount:
          completedCount == const $CopyWithPlaceholder() ||
              completedCount == null
          ? _value.completedCount
          // ignore: cast_nullable_to_non_nullable
          : completedCount as int,
      totalCount:
          totalCount == const $CopyWithPlaceholder() || totalCount == null
          ? _value.totalCount
          // ignore: cast_nullable_to_non_nullable
          : totalCount as int,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<TodayAppointment>,
      workingHours: workingHours == const $CopyWithPlaceholder()
          ? _value.workingHours
          // ignore: cast_nullable_to_non_nullable
          : workingHours as List<TodayWorkingInterval>?,
    );
  }
}

extension $ManageTodayCopyWith on ManageToday {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageToday.copyWith(...)` or `instanceOfManageToday.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageTodayCWProxy get copyWith => _$ManageTodayCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageToday _$ManageTodayFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageToday', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'branchId',
          'branchName',
          'timeZone',
          'date',
          'generatedUtc',
          'next',
          'pendingApprovalCount',
          'walkIns',
          'commission',
          'completedCount',
          'totalCount',
          'items',
        ],
      );
      final val = ManageToday(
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
        next: $checkedConvert(
          'next',
          (v) => v == null
              ? null
              : TodayAppointment.fromJson(v as Map<String, dynamic>),
        ),
        pendingApprovalCount: $checkedConvert(
          'pendingApprovalCount',
          (v) => (v as num?)?.toInt(),
        ),
        walkIns: $checkedConvert(
          'walkIns',
          (v) => v == null
              ? null
              : TodayWalkInSummary.fromJson(v as Map<String, dynamic>),
        ),
        commission: $checkedConvert(
          'commission',
          (v) => v == null
              ? null
              : TodayCommission.fromJson(v as Map<String, dynamic>),
        ),
        completedCount: $checkedConvert(
          'completedCount',
          (v) => (v as num).toInt(),
        ),
        totalCount: $checkedConvert('totalCount', (v) => (v as num).toInt()),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => TodayAppointment.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        workingHours: $checkedConvert(
          'workingHours',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => TodayWorkingInterval.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageTodayToJson(ManageToday instance) =>
    <String, dynamic>{
      'branchId': instance.branchId,
      'branchName': instance.branchName,
      'timeZone': instance.timeZone,
      'date': const DateOnlyConverter().toJson(instance.date),
      'generatedUtc': instance.generatedUtc.toIso8601String(),
      'next': instance.next?.toJson(),
      'pendingApprovalCount': instance.pendingApprovalCount,
      'walkIns': instance.walkIns?.toJson(),
      'commission': instance.commission?.toJson(),
      'completedCount': instance.completedCount,
      'totalCount': instance.totalCount,
      'items': instance.items.map((e) => e.toJson()).toList(),
      'workingHours': ?instance.workingHours?.map((e) => e.toJson()).toList(),
    };
