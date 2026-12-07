// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'credit_package_list.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CreditPackageListCWProxy {
  CreditPackageList items(List<CreditPackage> items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CreditPackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CreditPackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  CreditPackageList call({List<CreditPackage> items});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCreditPackageList.copyWith(...)` or call `instanceOfCreditPackageList.copyWith.fieldName(value)` for a single field.
class _$CreditPackageListCWProxyImpl implements _$CreditPackageListCWProxy {
  const _$CreditPackageListCWProxyImpl(this._value);

  final CreditPackageList _value;

  @override
  CreditPackageList items(List<CreditPackage> items) => call(items: items);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CreditPackageList(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CreditPackageList(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CreditPackageList call({Object? items = const $CopyWithPlaceholder()}) {
    return CreditPackageList(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CreditPackage>,
    );
  }
}

extension $CreditPackageListCopyWith on CreditPackageList {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCreditPackageList.copyWith(...)` or `instanceOfCreditPackageList.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CreditPackageListCWProxy get copyWith =>
      _$CreditPackageListCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CreditPackageList _$CreditPackageListFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CreditPackageList', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items']);
      final val = CreditPackageList(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CreditPackage.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
      );
      return val;
    });

Map<String, dynamic> _$CreditPackageListToJson(CreditPackageList instance) =>
    <String, dynamic>{'items': instance.items.map((e) => e.toJson()).toList()};
