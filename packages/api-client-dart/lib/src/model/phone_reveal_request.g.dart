// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'phone_reveal_request.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PhoneRevealRequestCWProxy {
  PhoneRevealRequest purpose(PhoneRevealRequestPurposeEnum purpose);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PhoneRevealRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PhoneRevealRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  PhoneRevealRequest call({PhoneRevealRequestPurposeEnum purpose});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPhoneRevealRequest.copyWith(...)` or call `instanceOfPhoneRevealRequest.copyWith.fieldName(value)` for a single field.
class _$PhoneRevealRequestCWProxyImpl implements _$PhoneRevealRequestCWProxy {
  const _$PhoneRevealRequestCWProxyImpl(this._value);

  final PhoneRevealRequest _value;

  @override
  PhoneRevealRequest purpose(PhoneRevealRequestPurposeEnum purpose) =>
      call(purpose: purpose);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PhoneRevealRequest(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PhoneRevealRequest(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PhoneRevealRequest call({Object? purpose = const $CopyWithPlaceholder()}) {
    return PhoneRevealRequest(
      purpose: purpose == const $CopyWithPlaceholder() || purpose == null
          ? _value.purpose
          // ignore: cast_nullable_to_non_nullable
          : purpose as PhoneRevealRequestPurposeEnum,
    );
  }
}

extension $PhoneRevealRequestCopyWith on PhoneRevealRequest {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPhoneRevealRequest.copyWith(...)` or `instanceOfPhoneRevealRequest.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PhoneRevealRequestCWProxy get copyWith =>
      _$PhoneRevealRequestCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PhoneRevealRequest _$PhoneRevealRequestFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PhoneRevealRequest', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['purpose']);
      final val = PhoneRevealRequest(
        purpose: $checkedConvert(
          'purpose',
          (v) => $enumDecode(
            _$PhoneRevealRequestPurposeEnumEnumMap,
            v,
            unknownValue: PhoneRevealRequestPurposeEnum.unknownDefaultOpenApi,
          ),
        ),
      );
      return val;
    });

Map<String, dynamic> _$PhoneRevealRequestToJson(PhoneRevealRequest instance) =>
    <String, dynamic>{
      'purpose': _$PhoneRevealRequestPurposeEnumEnumMap[instance.purpose]!,
    };

const _$PhoneRevealRequestPurposeEnumEnumMap = {
  PhoneRevealRequestPurposeEnum.call: 'Call',
  PhoneRevealRequestPurposeEnum.sms: 'Sms',
  PhoneRevealRequestPurposeEnum.unknownDefaultOpenApi:
      'unknown_default_open_api',
};
