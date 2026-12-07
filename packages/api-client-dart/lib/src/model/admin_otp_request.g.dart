// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminOtpRequestCWProxy {
  AdminOtpRequest phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminOtpRequest call({String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminOtpRequest.copyWith(...)` or call `instanceOfAdminOtpRequest.copyWith.fieldName(value)` for a single field.
class _$AdminOtpRequestCWProxyImpl implements _$AdminOtpRequestCWProxy {
  const _$AdminOtpRequestCWProxyImpl(this._value);

  final AdminOtpRequest _value;

  @override
  AdminOtpRequest phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminOtpRequest call({Object? phone = const $CopyWithPlaceholder()}) {
    return AdminOtpRequest(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $AdminOtpRequestCopyWith on AdminOtpRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminOtpRequest.copyWith(...)` or `instanceOfAdminOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminOtpRequestCWProxy get copyWith => _$AdminOtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminOtpRequest _$AdminOtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminOtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone']);
      final val = AdminOtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$AdminOtpRequestToJson(AdminOtpRequest instance) =>
    <String, dynamic>{'phone': instance.phone};
