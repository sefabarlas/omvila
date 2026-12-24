// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_brand_suspension.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminBrandSuspensionCWProxy {
  AdminBrandSuspension suspendedUtc(DateTime suspendedUtc);

  AdminBrandSuspension suspendedByName(String? suspendedByName);

  AdminBrandSuspension noticeGiven(bool? noticeGiven);

  AdminBrandSuspension messageToBrand(String messageToBrand);

  AdminBrandSuspension reason(String? reason);

  AdminBrandSuspension unmarkedAppointmentCount(int unmarkedAppointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSuspension(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSuspension(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminBrandSuspension call({
    DateTime suspendedUtc,
    String? suspendedByName,
    bool? noticeGiven,
    String messageToBrand,
    String? reason,
    int unmarkedAppointmentCount,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminBrandSuspension.copyWith(...)` or call `instanceOfAdminBrandSuspension.copyWith.fieldName(value)` for a single field.
class _$AdminBrandSuspensionCWProxyImpl
    implements _$AdminBrandSuspensionCWProxy {
  const _$AdminBrandSuspensionCWProxyImpl(this._value);

  final AdminBrandSuspension _value;

  @override
  AdminBrandSuspension suspendedUtc(DateTime suspendedUtc) =>
      call(suspendedUtc: suspendedUtc);

  @override
  AdminBrandSuspension suspendedByName(String? suspendedByName) =>
      call(suspendedByName: suspendedByName);

  @override
  AdminBrandSuspension noticeGiven(bool? noticeGiven) =>
      call(noticeGiven: noticeGiven);

  @override
  AdminBrandSuspension messageToBrand(String messageToBrand) =>
      call(messageToBrand: messageToBrand);

  @override
  AdminBrandSuspension reason(String? reason) => call(reason: reason);

  @override
  AdminBrandSuspension unmarkedAppointmentCount(int unmarkedAppointmentCount) =>
      call(unmarkedAppointmentCount: unmarkedAppointmentCount);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminBrandSuspension(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminBrandSuspension(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminBrandSuspension call({
    Object? suspendedUtc = const $CopyWithPlaceholder(),
    Object? suspendedByName = const $CopyWithPlaceholder(),
    Object? noticeGiven = const $CopyWithPlaceholder(),
    Object? messageToBrand = const $CopyWithPlaceholder(),
    Object? reason = const $CopyWithPlaceholder(),
    Object? unmarkedAppointmentCount = const $CopyWithPlaceholder(),
  }) {
    return AdminBrandSuspension(
      suspendedUtc:
          suspendedUtc == const $CopyWithPlaceholder() || suspendedUtc == null
          ? _value.suspendedUtc
          // ignore: cast_nullable_to_non_nullable
          : suspendedUtc as DateTime,
      suspendedByName: suspendedByName == const $CopyWithPlaceholder()
          ? _value.suspendedByName
          // ignore: cast_nullable_to_non_nullable
          : suspendedByName as String?,
      noticeGiven: noticeGiven == const $CopyWithPlaceholder()
          ? _value.noticeGiven
          // ignore: cast_nullable_to_non_nullable
          : noticeGiven as bool?,
      messageToBrand:
          messageToBrand == const $CopyWithPlaceholder() ||
              messageToBrand == null
          ? _value.messageToBrand
          // ignore: cast_nullable_to_non_nullable
          : messageToBrand as String,
      reason: reason == const $CopyWithPlaceholder()
          ? _value.reason
          // ignore: cast_nullable_to_non_nullable
          : reason as String?,
      unmarkedAppointmentCount:
          unmarkedAppointmentCount == const $CopyWithPlaceholder() ||
              unmarkedAppointmentCount == null
          ? _value.unmarkedAppointmentCount
          // ignore: cast_nullable_to_non_nullable
          : unmarkedAppointmentCount as int,
    );
  }
}

extension $AdminBrandSuspensionCopyWith on AdminBrandSuspension {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminBrandSuspension.copyWith(...)` or `instanceOfAdminBrandSuspension.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminBrandSuspensionCWProxy get copyWith =>
      _$AdminBrandSuspensionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminBrandSuspension _$AdminBrandSuspensionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('AdminBrandSuspension', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'suspendedUtc',
      'suspendedByName',
      'noticeGiven',
      'messageToBrand',
      'reason',
      'unmarkedAppointmentCount',
    ],
  );
  final val = AdminBrandSuspension(
    suspendedUtc: $checkedConvert(
      'suspendedUtc',
      (v) => DateTime.parse(v as String),
    ),
    suspendedByName: $checkedConvert('suspendedByName', (v) => v as String?),
    noticeGiven: $checkedConvert('noticeGiven', (v) => v as bool?),
    messageToBrand: $checkedConvert('messageToBrand', (v) => v as String),
    reason: $checkedConvert('reason', (v) => v as String?),
    unmarkedAppointmentCount: $checkedConvert(
      'unmarkedAppointmentCount',
      (v) => (v as num).toInt(),
    ),
  );
  return val;
});

Map<String, dynamic> _$AdminBrandSuspensionToJson(
  AdminBrandSuspension instance,
) => <String, dynamic>{
  'suspendedUtc': instance.suspendedUtc.toIso8601String(),
  'suspendedByName': instance.suspendedByName,
  'noticeGiven': instance.noticeGiven,
  'messageToBrand': instance.messageToBrand,
  'reason': instance.reason,
  'unmarkedAppointmentCount': instance.unmarkedAppointmentCount,
};
