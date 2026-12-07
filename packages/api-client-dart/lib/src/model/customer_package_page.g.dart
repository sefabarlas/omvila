// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'customer_package_page.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$CustomerPackagePageCWProxy {
  CustomerPackagePage items(List<CustomerPackage> items);

  CustomerPackagePage nextCursor(String? nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackagePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackagePage(...).copyWith(id: 12, name: "My name")
  /// ```
  CustomerPackagePage call({List<CustomerPackage> items, String? nextCursor});
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfCustomerPackagePage.copyWith(...)` or call `instanceOfCustomerPackagePage.copyWith.fieldName(value)` for a single field.
class _$CustomerPackagePageCWProxyImpl implements _$CustomerPackagePageCWProxy {
  const _$CustomerPackagePageCWProxyImpl(this._value);

  final CustomerPackagePage _value;

  @override
  CustomerPackagePage items(List<CustomerPackage> items) => call(items: items);

  @override
  CustomerPackagePage nextCursor(String? nextCursor) =>
      call(nextCursor: nextCursor);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `CustomerPackagePage(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// CustomerPackagePage(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  CustomerPackagePage call({
    Object? items = const $CopyWithPlaceholder(),
    Object? nextCursor = const $CopyWithPlaceholder(),
  }) {
    return CustomerPackagePage(
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<CustomerPackage>,
      nextCursor: nextCursor == const $CopyWithPlaceholder()
          ? _value.nextCursor
          // ignore: cast_nullable_to_non_nullable
          : nextCursor as String?,
    );
  }
}

extension $CustomerPackagePageCopyWith on CustomerPackagePage {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfCustomerPackagePage.copyWith(...)` or `instanceOfCustomerPackagePage.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$CustomerPackagePageCWProxy get copyWith =>
      _$CustomerPackagePageCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CustomerPackagePage _$CustomerPackagePageFromJson(Map<String, dynamic> json) =>
    $checkedCreate('CustomerPackagePage', json, ($checkedConvert) {
      $checkKeys(json, requiredKeys: const ['items', 'nextCursor']);
      final val = CustomerPackagePage(
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => CustomerPackage.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        nextCursor: $checkedConvert('nextCursor', (v) => v as String?),
      );
      return val;
    });

Map<String, dynamic> _$CustomerPackagePageToJson(
  CustomerPackagePage instance,
) => <String, dynamic>{
  'items': instance.items.map((e) => e.toJson()).toList(),
  'nextCursor': instance.nextCursor,
};
