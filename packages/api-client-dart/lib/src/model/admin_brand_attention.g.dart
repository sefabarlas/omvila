// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_attention.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandAttentionCWProxy {
  AdminBrandAttention reason(AdminBrandAttentionReason reason);

  AdminBrandAttention days(int? days);

  AdminBrandAttention missingSteps(
    List<AdminBrandAttentionMissingStepsEnum>? missingSteps,
  );

  AdminBrandAttention hasAppointments(bool? hasAppointments);

  AdminBrandAttention recentAppointmentCount(int? recentAppointmentCount);

  AdminBrandAttention weeklyAppointmentAverage(num? weeklyAppointmentAverage);

  AdminBrandAttention failedMessageCount(int? failedMessageCount);

  AdminBrandAttention attemptedMessageCount(int? attemptedMessageCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandAttention(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandAttention(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandAttention call({
    AdminBrandAttentionReason reason,
    int? days,
    List<AdminBrandAttentionMissingStepsEnum>? missingSteps,
    bool? hasAppointments,
    int? recentAppointmentCount,
    num? weeklyAppointmentAverage,
    int? failedMessageCount,
    int? attemptedMessageCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandAttention.copyWith(...)` or call `instanceOfAdminBrandAttention.copyWith.fieldName(value)` for a single field.
class _$AdminBrandAttentionCWProxyImpl implements _$AdminBrandAttentionCWProxy {
  const _$AdminBrandAttentionCWProxyImpl(this._value);

  final AdminBrandAttention _value;

  @override
  AdminBrandAttention reason(AdminBrandAttentionReason reason) =>
      call(reason: reason);

  @override
  AdminBrandAttention days(int? days) => call(days: days);

  @override
  AdminBrandAttention missingSteps(
    List<AdminBrandAttentionMissingStepsEnum>? missingSteps,
  ) => call(missingSteps: missingSteps);

  @override
  AdminBrandAttention hasAppointments(bool? hasAppointments) =>
      call(hasAppointments: hasAppointments);

  @override
  AdminBrandAttention recentAppointmentCount(int? recentAppointmentCount) =>
      call(recentAppointmentCount: recentAppointmentCount);

  @override
  AdminBrandAttention weeklyAppointmentAverage(num? weeklyAppointmentAverage) =>
      call(weeklyAppointmentAverage: weeklyAppointmentAverage);

  @override
  AdminBrandAttention failedMessageCount(int? failedMessageCount) =>
      call(failedMessageCount: failedMessageCount);

  @override
  AdminBrandAttention attemptedMessageCount(int? attemptedMessageCount) =>
      call(attemptedMessageCount: attemptedMessageCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandAttention(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandAttention(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandAttention call({
    Object? reason = const $CopyWithPlaceholder(),
    Object? days = const $CopyWithPlaceholder(),
    Object? missingSteps = const $CopyWithPlaceholder(),
    Object? hasAppointments = const $CopyWithPlaceholder(),
    Object? recentAppointmentCount = const $CopyWithPlaceholder(),
    Object? weeklyAppointmentAverage = const $CopyWithPlaceholder(),
    Object? failedMessageCount = const $CopyWithPlaceholder(),
    Object? attemptedMessageCount = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandAttention(
      reason: reason == const $CopyWithPlaceholder() || reason == null
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as AdminBrandAttentionReason,
      days: days == const $CopyWithPlaceholder()
          ? _value.days
          // ignore: cast_nullable_to_non_nullable
          : days as int?,
      missingSteps: missingSteps == const $CopyWithPlaceholder()
          ? _value.missingSteps
          // ignore: cast_nullable_to_non_nullable
          : missingSteps as List<AdminBrandAttentionMissingStepsEnum>?,
      hasAppointments: hasAppointments == const $CopyWithPlaceholder()
          ? _value.hasAppointments
          // ignore: cast_nullable_to_non_nullable
          : hasAppointments as bool?,
      recentAppointmentCount:
          recentAppointmentCount == const $CopyWithPlaceholder()
          ? _value.recentAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : recentAppointmentCount as int?,
      weeklyAppointmentAverage:
          weeklyAppointmentAverage == const $CopyWithPlaceholder()
          ? _value.weeklyAppointmentAverage
          // ignore: cast_nullable_to_non_nullable
          : weeklyAppointmentAverage as num?,
      failedMessageCount: failedMessageCount == const $CopyWithPlaceholder()
          ? _value.failedMessageCount
          // ignore: cast_nullable_to_non_nullable
          : failedMessageCount as int?,
      attemptedMessageCount:
          attemptedMessageCount == const $CopyWithPlaceholder()
          ? _value.attemptedMessageCount
          // ignore: cast_nullable_to_non_nullable
          : attemptedMessageCount as int?,
    );
  }
}

extension $AdminBrandAttentionCopyWith on AdminBrandAttention {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandAttention.copyWith(...)` or `instanceOfAdminBrandAttention.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandAttentionCWProxy get copyWith =>
      _$AdminBrandAttentionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandAttention _$AdminBrandAttentionFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminBrandAttention', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['reason']);
      final val = AdminBrandAttention(
        reason: $checkedConvert(
          'reason',
          (v) => $enumDecode(
            _$AdminBrandAttentionReasonEnumMap,
            v,
            unknownValue: AdminBrandAttentionReason.unknownDefaultOpenApi,
          ),
        ),
        days: $checkedConvert('days', (v) => (v as num?)?.toInt()),
        missingSteps: $checkedConvert(
          'missingSteps',
          (v) => (v as List<dynamic>?)
              ?.map(
                (e) => $enumDecode(
                  _$AdminBrandAttentionMissingStepsEnumEnumMap,
                  e,
                  unknownValue:
                      AdminBrandAttentionMissingStepsEnum.unknownDefaultOpenApi,
                ),
              )
              .toList(),
        ),
        hasAppointments: $checkedConvert('hasAppointments', (v) => v as bool?),
        recentAppointmentCount: $checkedConvert(
          'recentAppointmentCount',
          (v) => (v as num?)?.toInt(),
        ),
        weeklyAppointmentAverage: $checkedConvert(
          'weeklyAppointmentAverage',
          (v) => v as num?,
        ),
        failedMessageCount: $checkedConvert(
          'failedMessageCount',
          (v) => (v as num?)?.toInt(),
        ),
        attemptedMessageCount: $checkedConvert(
          'attemptedMessageCount',
          (v) => (v as num?)?.toInt(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$AdminBrandAttentionToJson(
  AdminBrandAttention instance,
) => <String, dynamic>{
  'reason': _$AdminBrandAttentionReasonEnumMap[instance.reason]!,
  'days': ?instance.days,
  'missingSteps': ?instance.missingSteps
      ?.map((e) => _$AdminBrandAttentionMissingStepsEnumEnumMap[e]!)
      .toList(),
  'hasAppointments': ?instance.hasAppointments,
  'recentAppointmentCount': ?instance.recentAppointmentCount,
  'weeklyAppointmentAverage': ?instance.weeklyAppointmentAverage,
  'failedMessageCount': ?instance.failedMessageCount,
  'attemptedMessageCount': ?instance.attemptedMessageCount,
};

const _$AdminBrandAttentionReasonEnumMap = {
  AdminBrandAttentionReason.pastDue: 'PastDue',
  AdminBrandAttentionReason.creditsDepleted: 'CreditsDepleted',
  AdminBrandAttentionReason.trialEnding: 'TrialEnding',
  AdminBrandAttentionReason.stalledOnboarding: 'StalledOnboarding',
  AdminBrandAttentionReason.inactive: 'Inactive',
  AdminBrandAttentionReason.appointmentDrop: 'AppointmentDrop',
  AdminBrandAttentionReason.messagesFailing: 'MessagesFailing',
  AdminBrandAttentionReason.unknownDefaultOpenApi: 'unknown_default_open_api',
};

const _$AdminBrandAttentionMissingStepsEnumEnumMap = {
  AdminBrandAttentionMissingStepsEnum.workingHours: 'WorkingHours',
  AdminBrandAttentionMissingStepsEnum.services: 'Services',
  AdminBrandAttentionMissingStepsEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
