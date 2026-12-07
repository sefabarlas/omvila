// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'staff_service_assignment.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$StaffServiceAssignmentCWProxy {
  StaffServiceAssignment serviceId(String serviceId);

  StaffServiceAssignment durationOverrideMinutes(int? durationOverrideMinutes);

  StaffServiceAssignment surcharge(Money? surcharge);

  StaffServiceAssignment commissionPercentOverride(
    num? commissionPercentOverride,
  );

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffServiceAssignment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffServiceAssignment(...).copyWith(id: 12, name: "My name")
  /// ```
  StaffServiceAssignment call({
    String serviceId,
    int? durationOverrideMinutes,
    Money? surcharge,
    num? commissionPercentOverride,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfStaffServiceAssignment.copyWith(...)` or call `instanceOfStaffServiceAssignment.copyWith.fieldName(value)` for a single field.
class _$StaffServiceAssignmentCWProxyImpl
    implements _$StaffServiceAssignmentCWProxy {
  const _$StaffServiceAssignmentCWProxyImpl(this._value);

  final StaffServiceAssignment _value;

  @override
  StaffServiceAssignment serviceId(String serviceId) =>
      call(serviceId: serviceId);

  @override
  StaffServiceAssignment durationOverrideMinutes(
    int? durationOverrideMinutes,
  ) => call(durationOverrideMinutes: durationOverrideMinutes);

  @override
  StaffServiceAssignment surcharge(Money? surcharge) =>
      call(surcharge: surcharge);

  @override
  StaffServiceAssignment commissionPercentOverride(
    num? commissionPercentOverride,
  ) => call(commissionPercentOverride: commissionPercentOverride);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `StaffServiceAssignment(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// StaffServiceAssignment(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  StaffServiceAssignment call({
    Object? serviceId = const $CopyWithPlaceholder(),
    Object? durationOverrideMinutes = const $CopyWithPlaceholder(),
    Object? surcharge = const $CopyWithPlaceholder(),
    Object? commissionPercentOverride = const $CopyWithPlaceholder(),
  }) {
    return StaffServiceAssignment(
      serviceId: serviceId == const $CopyWithPlaceholder() || serviceId == null
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String,
      durationOverrideMinutes:
          durationOverrideMinutes == const $CopyWithPlaceholder()
          ? _value.durationOverrideMinutes
          // ignore: cast_nullable_to_non_nullable
          : durationOverrideMinutes as int?,
      surcharge: surcharge == const $CopyWithPlaceholder()
          ? _value.surcharge
          // ignore: cast_nullable_to_non_nullable
          : surcharge as Money?,
      commissionPercentOverride:
          commissionPercentOverride == const $CopyWithPlaceholder()
          ? _value.commissionPercentOverride
          // ignore: cast_nullable_to_non_nullable
          : commissionPercentOverride as num?,
    );
  }
}

extension $StaffServiceAssignmentCopyWith on StaffServiceAssignment {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfStaffServiceAssignment.copyWith(...)` or `instanceOfStaffServiceAssignment.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$StaffServiceAssignmentCWProxy get copyWith =>
      _$StaffServiceAssignmentCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

StaffServiceAssignment _$StaffServiceAssignmentFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('StaffServiceAssignment', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['serviceId']);
  final val = StaffServiceAssignment(
    serviceId: $checkedConvert('serviceId', (v) => v as String),
    durationOverrideMinutes: $checkedConvert(
      'durationOverrideMinutes',
      (v) => (v as num?)?.toInt(),
    ),
    surcharge: $checkedConvert(
      'surcharge',
      (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
    ),
    commissionPercentOverride: $checkedConvert(
      'commissionPercentOverride',
      (v) => v as num?,
    ),
  );
  return val;
});

Map<String, dynamic> _$StaffServiceAssignmentToJson(
  StaffServiceAssignment instance,
) => <String, dynamic>{
  'serviceId': instance.serviceId,
  'durationOverrideMinutes': instance.durationOverrideMinutes,
  'surcharge': ?instance.surcharge?.toJson(),
  'commissionPercentOverride': instance.commissionPercentOverride,
};
