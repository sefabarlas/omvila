// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'public_appointment_branch.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PublicAppointmentBranchCWProxy {
  PublicAppointmentBranch id(String id);

  PublicAppointmentBranch name(String name);

  PublicAppointmentBranch addressLine(String addressLine);

  PublicAppointmentBranch district(String district);

  PublicAppointmentBranch phone(String? phone);

  PublicAppointmentBranch latitude(num? latitude);

  PublicAppointmentBranch longitude(num? longitude);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentBranch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentBranch(...).copyWith(id: 12, name: "My name")
  /// ```
  PublicAppointmentBranch call({
    String id,
    String name,
    String addressLine,
    String district,
    String? phone,
    num? latitude,
    num? longitude,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPublicAppointmentBranch.copyWith(...)` or call `instanceOfPublicAppointmentBranch.copyWith.fieldName(value)` for a single field.
class _$PublicAppointmentBranchCWProxyImpl
    implements _$PublicAppointmentBranchCWProxy {
  const _$PublicAppointmentBranchCWProxyImpl(this._value);

  final PublicAppointmentBranch _value;

  @override
  PublicAppointmentBranch id(String id) => call(id: id);

  @override
  PublicAppointmentBranch name(String name) => call(name: name);

  @override
  PublicAppointmentBranch addressLine(String addressLine) =>
      call(addressLine: addressLine);

  @override
  PublicAppointmentBranch district(String district) => call(district: district);

  @override
  PublicAppointmentBranch phone(String? phone) => call(phone: phone);

  @override
  PublicAppointmentBranch latitude(num? latitude) => call(latitude: latitude);

  @override
  PublicAppointmentBranch longitude(num? longitude) =>
      call(longitude: longitude);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PublicAppointmentBranch(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PublicAppointmentBranch(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PublicAppointmentBranch call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? addressLine = const $CopyWithPlaceholder(),
    Object? district = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? latitude = const $CopyWithPlaceholder(),
    Object? longitude = const $CopyWithPlaceholder(),
  }) {
    return PublicAppointmentBranch(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      addressLine:
          addressLine == const $CopyWithPlaceholder() || addressLine == null
          ? _value.addressLine
          // ignore: cast_nullable_to_non_nullable
          : addressLine as String,
      district: district == const $CopyWithPlaceholder() || district == null
          ? _value.district
          // ignore: cast_nullable_to_non_nullable
          : district as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      latitude: latitude == const $CopyWithPlaceholder()
          ? _value.latitude
          // ignore: cast_nullable_to_non_nullable
          : latitude as num?,
      longitude: longitude == const $CopyWithPlaceholder()
          ? _value.longitude
          // ignore: cast_nullable_to_non_nullable
          : longitude as num?,
    );
  }
}

extension $PublicAppointmentBranchCopyWith on PublicAppointmentBranch {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPublicAppointmentBranch.copyWith(...)` or `instanceOfPublicAppointmentBranch.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PublicAppointmentBranchCWProxy get copyWith =>
      _$PublicAppointmentBranchCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PublicAppointmentBranch _$PublicAppointmentBranchFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PublicAppointmentBranch', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const ['id', 'name', 'addressLine', 'district'],
  );
  final val = PublicAppointmentBranch(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    addressLine: $checkedConvert('addressLine', (v) => v as String),
    district: $checkedConvert('district', (v) => v as String),
    phone: $checkedConvert('phone', (v) => v as String?),
    latitude: $checkedConvert('latitude', (v) => v as num?),
    longitude: $checkedConvert('longitude', (v) => v as num?),
  );
  return val;
});

Map<String, dynamic> _$PublicAppointmentBranchToJson(
  PublicAppointmentBranch instance,
) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'addressLine': instance.addressLine,
  'district': instance.district,
  'phone': ?instance.phone,
  'latitude': ?instance.latitude,
  'longitude': ?instance.longitude,
};
