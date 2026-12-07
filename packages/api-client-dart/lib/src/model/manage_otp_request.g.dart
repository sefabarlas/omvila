// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'manage_otp_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$ManageOtpRequestCWProxy {
  ManageOtpRequest phone(String phone);

  ManageOtpRequest purpose(ManageOtpRequestPurposeEnum purpose);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  ManageOtpRequest call({String phone, ManageOtpRequestPurposeEnum purpose});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfManageOtpRequest.copyWith(...)` or call `instanceOfManageOtpRequest.copyWith.fieldName(value)` for a single field.
class _$ManageOtpRequestCWProxyImpl implements _$ManageOtpRequestCWProxy {
  const _$ManageOtpRequestCWProxyImpl(this._value);

  final ManageOtpRequest _value;

  @override
  ManageOtpRequest phone(String phone) => call(phone: phone);

  @override
  ManageOtpRequest purpose(ManageOtpRequestPurposeEnum purpose) =>
      call(purpose: purpose);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `ManageOtpRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// ManageOtpRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  ManageOtpRequest call({
    Object? phone = const $CopyWithPlaceholder(),
    Object? purpose = const $CopyWithPlaceholder(),
  }) {
    return ManageOtpRequest(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as ManageOtpRequestPurposeEnum,
    );
  }
}

extension $ManageOtpRequestCopyWith on ManageOtpRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfManageOtpRequest.copyWith(...)` or `instanceOfManageOtpRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$ManageOtpRequestCWProxy get copyWith => _$ManageOtpRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ManageOtpRequest _$ManageOtpRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('ManageOtpRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone', 'purpose']);
      final val = ManageOtpRequest(
        phone: $checkedConvert('phone', (v) => v as String),
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(
            _$ManageOtpRequestPurposeEnumEnumMap,
            v,
            unknownValue: ManageOtpRequestPurposeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$ManageOtpRequestToJson(ManageOtpRequest instance) =>
    <String, dynamic>{
      'phone': instance.phone,
      'purpose': _$ManageOtpRequestPurposeEnumEnumMap[instance.purpose]!,
    };

const _$ManageOtpRequestPurposeEnumEnumMap = {
  ManageOtpRequestPurposeEnum.login: 'Login',
  ManageOtpRequestPurposeEnum.signup: 'Signup',
  ManageOtpRequestPurposeEnum.unknownDefaultOpenApi: 'unknown_default_open_api',
};
