// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'otp_verify_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$OtpVerifyRequestCWProxy {
  OtpVerifyRequest otpId(String otpId);

  OtpVerifyRequest code(String code);

  OtpVerifyRequest rememberDevice(bool? rememberDevice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpVerifyRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpVerifyRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  OtpVerifyRequest call({String otpId, String code, bool? rememberDevice});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfOtpVerifyRequest.copyWith(...)` or call `instanceOfOtpVerifyRequest.copyWith.fieldName(value)` for a single field.
class _$OtpVerifyRequestCWProxyImpl implements _$OtpVerifyRequestCWProxy {
  const _$OtpVerifyRequestCWProxyImpl(this._value);

  final OtpVerifyRequest _value;

  @override
  OtpVerifyRequest otpId(String otpId) => call(otpId: otpId);

  @override
  OtpVerifyRequest code(String code) => call(code: code);

  @override
  OtpVerifyRequest rememberDevice(bool? rememberDevice) =>
      call(rememberDevice: rememberDevice);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `OtpVerifyRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// OtpVerifyRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  OtpVerifyRequest call({
    Object? otpId = const $CopyWithPlaceholder(),
    Object? code = const $CopyWithPlaceholder(),
    Object? rememberDevice = const $CopyWithPlaceholder(),
  }) {
    return OtpVerifyRequest(
      otpId: otpId == const $CopyWithPlaceholder() || otpId == null
          ? _value.otpId
          // ignore: cast_nullable_to_non_nullable
          : otpId as String,
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      rememberDevice: rememberDevice == const $CopyWithPlaceholder()
          ? _value.rememberDevice
          // ignore: cast_nullable_to_non_nullable
          : rememberDevice as bool?,
    );
  }
}

extension $OtpVerifyRequestCopyWith on OtpVerifyRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfOtpVerifyRequest.copyWith(...)` or `instanceOfOtpVerifyRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$OtpVerifyRequestCWProxy get copyWith => _$OtpVerifyRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

OtpVerifyRequest _$OtpVerifyRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('OtpVerifyRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['otpId', 'code']);
      final val = OtpVerifyRequest(
        otpId: $checkedConvert('otpId', (v) => v as String),
        code: $checkedConvert('code', (v) => v as String),
        rememberDevice: $checkedConvert(
          'rememberDevice',
          (v) => v as bool? ?? false,
        ),
      );
      return val;
    });

Map<String, dynamic> _$OtpVerifyRequestToJson(OtpVerifyRequest instance) =>
    <String, dynamic>{
      'otpId': instance.otpId,
      'code': instance.code,
      'rememberDevice': ?instance.rememberDevice,
    };
