// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'revealed_phone.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$RevealedPhoneCWProxy {
  RevealedPhone phone(String phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RevealedPhone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RevealedPhone(...).copyWith(id: 12, name: "My name")
  /// ```
  RevealedPhone call({String phone});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfRevealedPhone.copyWith(...)` or call `instanceOfRevealedPhone.copyWith.fieldName(value)` for a single field.
class _$RevealedPhoneCWProxyImpl implements _$RevealedPhoneCWProxy {
  const _$RevealedPhoneCWProxyImpl(this._value);

  final RevealedPhone _value;

  @override
  RevealedPhone phone(String phone) => call(phone: phone);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `RevealedPhone(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// RevealedPhone(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  RevealedPhone call({Object? phone = const $CopyWithPlaceholder()}) {
    return RevealedPhone(
      phone: phone == const $CopyWithPlaceholder() || phone == null
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String,
    );
  }
}

extension $RevealedPhoneCopyWith on RevealedPhone {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfRevealedPhone.copyWith(...)` or `instanceOfRevealedPhone.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$RevealedPhoneCWProxy get copyWith => _$RevealedPhoneCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RevealedPhone _$RevealedPhoneFromJson(Map<String, dynamic> json) =>
    $checkedCreate('RevealedPhone', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['phone']);
      final val = RevealedPhone(
        phone: $checkedConvert('phone', (v) => v as String),
      );
      return val;
    });

Map<String, dynamic> _$RevealedPhoneToJson(RevealedPhone instance) =>
    <String, dynamic>{'phone': instance.phone};
