// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'walk_in_start_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$WalkInStartRequestCWProxy {
  WalkInStartRequest staffId(String? staffId);

  WalkInStartRequest serviceId(String? serviceId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInStartRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInStartRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  WalkInStartRequest call({String? staffId, String? serviceId});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfWalkInStartRequest.copyWith(...)` or call `instanceOfWalkInStartRequest.copyWith.fieldName(value)` for a single field.
class _$WalkInStartRequestCWProxyImpl implements _$WalkInStartRequestCWProxy {
  const _$WalkInStartRequestCWProxyImpl(this._value);

  final WalkInStartRequest _value;

  @override
  WalkInStartRequest staffId(String? staffId) => call(staffId: staffId);

  @override
  WalkInStartRequest serviceId(String? serviceId) => call(serviceId: serviceId);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `WalkInStartRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// WalkInStartRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  WalkInStartRequest call({
    Object? staffId = const $CopyWithPlaceholder(),
    Object? serviceId = const $CopyWithPlaceholder(),
  }) {
    return WalkInStartRequest(
      staffId: staffId == const $CopyWithPlaceholder()
          ? _value.staffId
          // ignore: cast_nullable_to_non_nullable
          : staffId as String?,
      serviceId: serviceId == const $CopyWithPlaceholder()
          ? _value.serviceId
          // ignore: cast_nullable_to_non_nullable
          : serviceId as String?,
    );
  }
}

extension $WalkInStartRequestCopyWith on WalkInStartRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfWalkInStartRequest.copyWith(...)` or `instanceOfWalkInStartRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$WalkInStartRequestCWProxy get copyWith =>
      _$WalkInStartRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

WalkInStartRequest _$WalkInStartRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('WalkInStartRequest', json, ($checkedConvert) {
      final val = WalkInStartRequest(
        staffId: $checkedConvert('staffId', (v) => v as String?),
        serviceId: $checkedConvert('serviceId', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$WalkInStartRequestToJson(WalkInStartRequest instance) =>
    <String, dynamic>{
      'staffId': ?instance.staffId,
      'serviceId': ?instance.serviceId,
    };
