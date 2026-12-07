// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_ref.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerRefCWProxy {
  CustomerRef brandCustomerId(String brandCustomerId);

  CustomerRef fullName(String fullName);

  CustomerRef phone(String? phone);

  CustomerRef phoneMasked(String? phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerRef(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerRef call({
    String brandCustomerId,
    String fullName,
    String? phone,
    String? phoneMasked,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerRef.copyWith(...)` or call `instanceOfCustomerRef.copyWith.fieldName(value)` for a single field.
class _$CustomerRefCWProxyImpl implements _$CustomerRefCWProxy {
  const _$CustomerRefCWProxyImpl(this._value);

  final CustomerRef _value;

  @override
  CustomerRef brandCustomerId(String brandCustomerId) =>
      call(brandCustomerId: brandCustomerId);

  @override
  CustomerRef fullName(String fullName) => call(fullName: fullName);

  @override
  CustomerRef phone(String? phone) => call(phone: phone);

  @override
  CustomerRef phoneMasked(String? phoneMasked) =>
      call(phoneMasked: phoneMasked);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerRef(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerRef(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerRef call({
    Object? brandCustomerId = const $CopyWithPlaceholder(),
    Object? fullName = const $CopyWithPlaceholder(),
    Object? phone = const $CopyWithPlaceholder(),
    Object? phoneMasked = const $CopyWithPlaceholder(),
  }) {
    return CustomerRef(
      brandCustomerId:
          brandCustomerId == const $CopyWithPlaceholder() ||
              brandCustomerId == null
          ? _value.brandCustomerId
          // ignore: cast_nullable_to_non_nullable
          : brandCustomerId as String,
      fullName: fullName == const $CopyWithPlaceholder() || fullName == null
          ? _value.fullName
          // ignore: cast_nullable_to_non_nullable
          : fullName as String,
      phone: phone == const $CopyWithPlaceholder()
          ? _value.phone
          // ignore: cast_nullable_to_non_nullable
          : phone as String?,
      phoneMasked: phoneMasked == const $CopyWithPlaceholder()
          ? _value.phoneMasked
          // ignore: cast_nullable_to_non_nullable
          : phoneMasked as String?,
    );
  }
}

extension $CustomerRefCopyWith on CustomerRef {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerRef.copyWith(...)` or `instanceOfCustomerRef.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerRefCWProxy get copyWith => _$CustomerRefCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerRef _$CustomerRefFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerRef', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['brandCustomerId', 'fullName']);
      final val = CustomerRef(
        brandCustomerId: $checkedConvert('brandCustomerId', (v) => v as String),
        fullName: $checkedConvert('fullName', (v) => v as String),
        phone: $checkedConvert('phone', (v) => v as String?),
        phoneMasked: $checkedConvert('phoneMasked', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CustomerRefToJson(CustomerRef instance) =>
    <String, dynamic>{
      'brandCustomerId': instance.brandCustomerId,
      'fullName': instance.fullName,
      'phone': ?instance.phone,
      'phoneMasked': ?instance.phoneMasked,
    };
