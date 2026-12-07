// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_write.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageWriteCWProxy {
  PackageWrite name(String name);

  PackageWrite price(Money price);

  PackageWrite items(List<PackageItemWrite> items);

  PackageWrite validityDays(int validityDays);

  PackageWrite saleCommissionPercent(num? saleCommissionPercent);

  PackageWrite isAvailableAllBranches(bool isAvailableAllBranches);

  PackageWrite isActive(bool isActive);

  PackageWrite isTransferable(bool? isTransferable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageWrite call({
    String name,
    Money price,
    List<PackageItemWrite> items,
    int validityDays,
    num? saleCommissionPercent,
    bool isAvailableAllBranches,
    bool isActive,
    bool? isTransferable,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageWrite.copyWith(...)` or call `instanceOfPackageWrite.copyWith.fieldName(value)` for a single field.
class _$PackageWriteCWProxyImpl implements _$PackageWriteCWProxy {
  const _$PackageWriteCWProxyImpl(this._value);

  final PackageWrite _value;

  @override
  PackageWrite name(String name) => call(name: name);

  @override
  PackageWrite price(Money price) => call(price: price);

  @override
  PackageWrite items(List<PackageItemWrite> items) => call(items: items);

  @override
  PackageWrite validityDays(int validityDays) =>
      call(validityDays: validityDays);

  @override
  PackageWrite saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  PackageWrite isAvailableAllBranches(bool isAvailableAllBranches) =>
      call(isAvailableAllBranches: isAvailableAllBranches);

  @override
  PackageWrite isActive(bool isActive) => call(isActive: isActive);

  @override
  PackageWrite isTransferable(bool? isTransferable) =>
      call(isTransferable: isTransferable);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageWrite(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageWrite(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageWrite call({
    Object? name = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? validityDays = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? isAvailableAllBranches = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? isTransferable = const $CopyWithPlaceholder(),
  }) {
    return PackageWrite(
      name: name == const $CopyWithPlaceholder() || name == null
          ? _value.name
          // ignore: cast_nullable_to_non_nullable
          : name as String,
      price: price == const $CopyWithPlaceholder() || price == null
          ? _value.price
          // ignore: cast_nullable_to_non_nullable
          : price as Money,
      items: items == const $CopyWithPlaceholder() || items == null
          ? _value.items
          // ignore: cast_nullable_to_non_nullable
          : items as List<PackageItemWrite>,
      validityDays:
          validityDays == const $CopyWithPlaceholder() || validityDays == null
          ? _value.validityDays
          // ignore: cast_nullable_to_non_nullable
          : validityDays as int,
      saleCommissionPercent:
          saleCommissionPercent == const $CopyWithPlaceholder()
          ? _value.saleCommissionPercent
          // ignore: cast_nullable_to_non_nullable
          : saleCommissionPercent as num?,
      isAvailableAllBranches:
          isAvailableAllBranches == const $CopyWithPlaceholder() ||
              isAvailableAllBranches == null
          ? _value.isAvailableAllBranches
          // ignore: cast_nullable_to_non_nullable
          : isAvailableAllBranches as bool,
      isActive: isActive == const $CopyWithPlaceholder() || isActive == null
          ? _value.isActive
          // ignore: cast_nullable_to_non_nullable
          : isActive as bool,
      isTransferable: isTransferable == const $CopyWithPlaceholder()
          ? _value.isTransferable
          // ignore: cast_nullable_to_non_nullable
          : isTransferable as bool?,
    );
  }
}

extension $PackageWriteCopyWith on PackageWrite {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageWrite.copyWith(...)` or `instanceOfPackageWrite.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageWriteCWProxy get copyWith => _$PackageWriteCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageWrite _$PackageWriteFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PackageWrite', json, ($checkedConvert) {
      $checkKeys(
        json,
        requiredKeys: const [
          'name',
          'price',
          'items',
          'validityDays',
          'isAvailableAllBranches',
          'isActive',
        ],
      );
      final val = PackageWrite(
        name: $checkedConvert('name', (v) => v as String),
        price: $checkedConvert(
          'price',
          (v) => Money.fromJson(v as Map<String, dynamic>),
        ),
        items: $checkedConvert(
          'items',
          (v) => (v as List<dynamic>)
              .map((e) => PackageItemWrite.fromJson(e as Map<String, dynamic>))
              .toList(),
        ),
        validityDays: $checkedConvert(
          'validityDays',
          (v) => (v as num).toInt(),
        ),
        saleCommissionPercent: $checkedConvert(
          'saleCommissionPercent',
          (v) => v as num?,
        ),
        isAvailableAllBranches: $checkedConvert(
          'isAvailableAllBranches',
          (v) => v as bool,
        ),
        isActive: $checkedConvert('isActive', (v) => v as bool),
        isTransferable: $checkedConvert(
          'isTransferable',
          (v) => v as bool? ?? false,
        ),
      );
      return val;
    });

Map<String, dynamic> _$PackageWriteToJson(PackageWrite instance) =>
    <String, dynamic>{
      'name': instance.name,
      'price': instance.price.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'validityDays': instance.validityDays,
      'saleCommissionPercent': instance.saleCommissionPercent,
      'isAvailableAllBranches': instance.isAvailableAllBranches,
      'isActive': instance.isActive,
      'isTransferable': ?instance.isTransferable,
    };
