// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_notification_target.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeNotificationTargetCWProxy {
  MeNotificationTarget type(MeNotificationTargetTypeEnum type);

  MeNotificationTarget appointmentId(String? appointmentId);

  MeNotificationTarget accessCode(String? accessCode);

  MeNotificationTarget brandSlug(String? brandSlug);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeNotificationTarget(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeNotificationTarget(...).copyWith(id: 12, name: "My name")
  /// ```
  MeNotificationTarget call({
    MeNotificationTargetTypeEnum type,
    String? appointmentId,
    String? accessCode,
    String? brandSlug,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeNotificationTarget.copyWith(...)` or call `instanceOfMeNotificationTarget.copyWith.fieldName(value)` for a single field.
class _$MeNotificationTargetCWProxyImpl
    implements _$MeNotificationTargetCWProxy {
  const _$MeNotificationTargetCWProxyImpl(this._value);

  final MeNotificationTarget _value;

  @override
  MeNotificationTarget type(MeNotificationTargetTypeEnum type) =>
      call(type: type);

  @override
  MeNotificationTarget appointmentId(String? appointmentId) =>
      call(appointmentId: appointmentId);

  @override
  MeNotificationTarget accessCode(String? accessCode) =>
      call(accessCode: accessCode);

  @override
  MeNotificationTarget brandSlug(String? brandSlug) =>
      call(brandSlug: brandSlug);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeNotificationTarget(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeNotificationTarget(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeNotificationTarget call({
    Object? type = const $CopyWithPlaceholder(),
    Object? appointmentId = const $CopyWithPlaceholder(),
    Object? accessCode = const $CopyWithPlaceholder(),
    Object? brandSlug = const $CopyWithPlaceholder(),
  }) {
    return MeNotificationTarget(
      type: type == const $CopyWithPlaceholder() || type == null
          ? _value.type
          // ignore: cast_nullable_to_non_nullable
          : type as MeNotificationTargetTypeEnum,
      appointmentId: appointmentId == const $CopyWithPlaceholder()
          ? _value.appointmentId
          // ignore: cast_nullable_to_non_nullable
          : appointmentId as String?,
      accessCode: accessCode == const $CopyWithPlaceholder()
          ? _value.accessCode
          // ignore: cast_nullable_to_non_nullable
          : accessCode as String?,
      brandSlug: brandSlug == const $CopyWithPlaceholder()
          ? _value.brandSlug
          // ignore: cast_nullable_to_non_nullable
          : brandSlug as String?,
    );
  }
}

extension $MeNotificationTargetCopyWith on MeNotificationTarget {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeNotificationTarget.copyWith(...)` or `instanceOfMeNotificationTarget.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeNotificationTargetCWProxy get copyWith =>
      _$MeNotificationTargetCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeNotificationTarget _$MeNotificationTargetFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('MeNotificationTarget', json, ($checkedConvert) {
  $checkKeys(json, requiredKeys: const ['type']);
  final val = MeNotificationTarget(
    type: $checkedConvert(
      'type',
      (v) => $enumDecode(
        _$MeNotificationTargetTypeEnumEnumMap,
        v,
        unknownValue: MeNotificationTargetTypeEnum.unknownDefaultOpenApi,
      ),
    ),
    appointmentId: $checkedConvert('appointmentId', (v) => v as String?),
    accessCode: $checkedConvert('accessCode', (v) => v as String?),
    brandSlug: $checkedConvert('brandSlug', (v) => v as String?),
  );
  return val;
});

Map<String, dynamic> _$MeNotificationTargetToJson(
  MeNotificationTarget instance,
) => <String, dynamic>{
  'type': _$MeNotificationTargetTypeEnumEnumMap[instance.type]!,
  'appointmentId': ?instance.appointmentId,
  'accessCode': ?instance.accessCode,
  'brandSlug': ?instance.brandSlug,
};

const _$MeNotificationTargetTypeEnumEnumMap = {
  MeNotificationTargetTypeEnum.appointment: 'Appointment',
  MeNotificationTargetTypeEnum.waitlistOffer: 'WaitlistOffer',
  MeNotificationTargetTypeEnum.review: 'Review',
  MeNotificationTargetTypeEnum.booking: 'Booking',
  MeNotificationTargetTypeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
