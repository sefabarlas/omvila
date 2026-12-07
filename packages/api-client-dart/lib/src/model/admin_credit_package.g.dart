// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_credit_package.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$AdminCreditPackageCWProxy {
  AdminCreditPackage code(String code);

  AdminCreditPackage name(String name);

  AdminCreditPackage credits(int credits);

  AdminCreditPackage price(Money? price);

  AdminCreditPackage isActive(bool isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackage(...).copyWith(id: 12, name: "My name")
  /// ```
  AdminCreditPackage call({
    String code,
    String name,
    int credits,
    Money? price,
    bool isActive,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfAdminCreditPackage.copyWith(...)` or call `instanceOfAdminCreditPackage.copyWith.fieldName(value)` for a single field.
class _$AdminCreditPackageCWProxyImpl implements _$AdminCreditPackageCWProxy {
  const _$AdminCreditPackageCWProxyImpl(this._value);

  final AdminCreditPackage _value;

  @override
  AdminCreditPackage code(String code) => call(code: code);

  @override
  AdminCreditPackage name(String name) => call(name: name);

  @override
  AdminCreditPackage credits(int credits) => call(credits: credits);

  @override
  AdminCreditPackage price(Money? price) => call(price: price);

  @override
  AdminCreditPackage isActive(bool isActive) => call(isActive: isActive);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `AdminCreditPackage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// AdminCreditPackage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  AdminCreditPackage call({
    Object? code = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? credits = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
  }) {
    return AdminCreditPackage(
      code: code == const $CopyWithPlaceholder() || code == null
          ? _value.code
          // ignore: cast_nullable_to_non_nullable
          : code as String,
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      credits: credits == const $CopyWithPlaceholder() || credits == null
          ? _value.credits
          // ignore: cast_nullable_to_non_nullable
          : credits as int,
      price: price == const $CopyWithPlaceholder()
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money?,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
    );
  }
}

extension $AdminCreditPackageCopyWith on AdminCreditPackage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfAdminCreditPackage.copyWith(...)` or `instanceOfAdminCreditPackage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$AdminCreditPackageCWProxy get copyWith =>
      _$AdminCreditPackageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AdminCreditPackage _$AdminCreditPackageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('AdminCreditPackage', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const ['code', 'name', 'credits', 'price', 'isActive'],
      );
      final val = AdminCreditPackage(
        code: $checkedConvert('code', (v) => v as String),
        name: $checkedConvert('name', (v) => v as String),
        credits: $checkedConvert('credits', (v) => (v as num).toInt()),
        price: $checkedConvert(
          'price',
          (v) => v == null ? null : Money.fromJson(v as Map<String, dynamic>),
        ),
        isActive: $checkedConvert('isActive', (v) => v as bool),
      );
      return val;
    });

Map<String, dynamic> _$AdminCreditPackageToJson(AdminCreditPackage instance) =>
    <String, dynamic>{
      'code': instance.code,
      'name': instance.name,
      'credits': instance.credits,
      'price': instance.price?.toJson(),
      'isActive': instance.isActive,
    };
