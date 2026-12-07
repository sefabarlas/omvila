// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$MeOtpRequestCWProxy {
  MeOtpRequest phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  MeOtpRequest call({String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfMeOtpRequest.copyWith(...)` or call `instanceOfMeOtpRequest.copyWith.fieldName(value)` for a single field.
class _$MeOtpRequestCWProxyImpl implements _$MeOtpRequestCWProxy {
  const _$MeOtpRequestCWProxyImpl(this._value);

  final MeOtpRequest _value;

  @override
  MeOtpRequest phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `MeOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// MeOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  MeOtpRequest call({Object? phone = const $CopyWithPlaceholder()}) {
    return MeOtpRequest(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $MeOtpRequestCopyWith on MeOtpRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfMeOtpRequest.copyWith(...)` or `instanceOfMeOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$MeOtpRequestCWProxy get copyWith => _$MeOtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeOtpRequest _$MeOtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeOtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone']);
      final val = MeOtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$MeOtpRequestToJson(MeOtpRequest instance) =>
    <String, dynamic>{'phone': instance.phone};
