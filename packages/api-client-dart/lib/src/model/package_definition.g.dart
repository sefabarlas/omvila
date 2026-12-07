// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'package_definition.dart';

// **************************************************************************
// CopyWithGenerator
// **************************************************************************

abstract class _$PackageDefinitionCWProxy {
  PackageDefinition id(String id);

  PackageDefinition name(String name);

  PackageDefinition price(Money price);

  PackageDefinition items(List<PackageDefinitionItemsInner> items);

  PackageDefinition totalSessions(int totalSessions);

  PackageDefinition validityDays(int validityDays);

  PackageDefinition saleCommissionPercent(num? saleCommissionPercent);

  PackageDefinition isAvailableAllBranches(bool isAvailableAllBranches);

  PackageDefinition isActive(bool isActive);

  PackageDefinition isTransferable(bool isTransferable);

  PackageDefinition soldCount(int soldCount);

  PackageDefinition activeCount(int activeCount);

  PackageDefinition version(String version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageDefinition(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageDefinition(...).copyWith(id: 12, name: "My name")
  /// ```
  PackageDefinition call({
    String id,
    String name,
    Money price,
    List<PackageDefinitionItemsInner> items,
    int totalSessions,
    int validityDays,
    num? saleCommissionPercent,
    bool isAvailableAllBranches,
    bool isActive,
    bool isTransferable,
    int soldCount,
    int activeCount,
    String version,
  });
}

/// Callable proxy for `copyWith` functionality.
/// Use as `instanceOfPackageDefinition.copyWith(...)` or call `instanceOfPackageDefinition.copyWith.fieldName(value)` for a single field.
class _$PackageDefinitionCWProxyImpl implements _$PackageDefinitionCWProxy {
  const _$PackageDefinitionCWProxyImpl(this._value);

  final PackageDefinition _value;

  @override
  PackageDefinition id(String id) => call(id: id);

  @override
  PackageDefinition name(String name) => call(name: name);

  @override
  PackageDefinition price(Money price) => call(price: price);

  @override
  PackageDefinition items(List<PackageDefinitionItemsInner> items) =>
      call(items: items);

  @override
  PackageDefinition totalSessions(int totalSessions) =>
      call(totalSessions: totalSessions);

  @override
  PackageDefinition validityDays(int validityDays) =>
      call(validityDays: validityDays);

  @override
  PackageDefinition saleCommissionPercent(num? saleCommissionPercent) =>
      call(saleCommissionPercent: saleCommissionPercent);

  @override
  PackageDefinition isAvailableAllBranches(bool isAvailableAllBranches) =>
      call(isAvailableAllBranches: isAvailableAllBranches);

  @override
  PackageDefinition isActive(bool isActive) => call(isActive: isActive);

  @override
  PackageDefinition isTransferable(bool isTransferable) =>
      call(isTransferable: isTransferable);

  @override
  PackageDefinition soldCount(int soldCount) => call(soldCount: soldCount);

  @override
  PackageDefinition activeCount(int activeCount) =>
      call(activeCount: activeCount);

  @override
  PackageDefinition version(String version) => call(version: version);

  /// Creates a new instance with the provided field values.
  /// Omitted fields keep their values; explicit `null` clears nullable fields.
  /// The public API rejects `null` for non-nullable fields. To update a single field use `PackageDefinition(...).copyWith.fieldName(value)`.
  ///
  /// Example:
  /// ```dart
  /// PackageDefinition(...).copyWith(id: 12, name: "My name")
  /// ```
  @override
  PackageDefinition call({
    Object? id = const $CopyWithPlaceholder(),
    Object? name = const $CopyWithPlaceholder(),
    Object? price = const $CopyWithPlaceholder(),
    Object? items = const $CopyWithPlaceholder(),
    Object? totalSessions = const $CopyWithPlaceholder(),
    Object? validityDays = const $CopyWithPlaceholder(),
    Object? saleCommissionPercent = const $CopyWithPlaceholder(),
    Object? isAvailableAllBranches = const $CopyWithPlaceholder(),
    Object? isActive = const $CopyWithPlaceholder(),
    Object? isTransferable = const $CopyWithPlaceholder(),
    Object? soldCount = const $CopyWithPlaceholder(),
    Object? activeCount = const $CopyWithPlaceholder(),
    Object? version = const $CopyWithPlaceholder(),
  }) {
    return PackageDefinition(
      id: id == const $CopyWithPlaceholder() || id == null
          ? _value.id
          // ignore: cast_nullable_to_non_nullable
          : id as String,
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
          : items as List<PackageDefinitionItemsInner>,
      totalSessions:
          totalSessions == const $CopyWithPlaceholder() || totalSessions == null
          ? _value.totalSessions
          // ignore: cast_nullable_to_non_nullable
          : totalSessions as int,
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
      isTransferable:
          isTransferable == const $CopyWithPlaceholder() ||
              isTransferable == null
          ? _value.isTransferable
          // ignore: cast_nullable_to_non_nullable
          : isTransferable as bool,
      soldCount: soldCount == const $CopyWithPlaceholder() || soldCount == null
          ? _value.soldCount
          // ignore: cast_nullable_to_non_nullable
          : soldCount as int,
      activeCount:
          activeCount == const $CopyWithPlaceholder() || activeCount == null
          ? _value.activeCount
          // ignore: cast_nullable_to_non_nullable
          : activeCount as int,
      version: version == const $CopyWithPlaceholder() || version == null
          ? _value.version
          // ignore: cast_nullable_to_non_nullable
          : version as String,
    );
  }
}

extension $PackageDefinitionCopyWith on PackageDefinition {
  /// Returns a callable class used to build a new instance with modified fields.
  /// Example: `instanceOfPackageDefinition.copyWith(...)` or `instanceOfPackageDefinition.copyWith.fieldName(...)`.
  // ignore: library_private_types_in_public_api
  _$PackageDefinitionCWProxy get copyWith =>
      _$PackageDefinitionCWProxyImpl(this);
}

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PackageDefinition _$PackageDefinitionFromJson(
  Map<String, dynamic> json,
) => $checkedCreate('PackageDefinition', json, ($checkedConvert) {
  $checkKeys(
    json,
    requiredKeys: const [
      'id',
      'name',
      'price',
      'items',
      'totalSessions',
      'validityDays',
      'isAvailableAllBranches',
      'isActive',
      'isTransferable',
      'soldCount',
      'activeCount',
      'version',
    ],
  );
  final val = PackageDefinition(
    id: $checkedConvert('id', (v) => v as String),
    name: $checkedConvert('name', (v) => v as String),
    price: $checkedConvert(
      'price',
      (v) => Money.fromJson(v as Map<String, dynamic>),
    ),
    items: $checkedConvert(
      'items',
      (v) => (v as List<dynamic>)
          .map(
            (e) =>
                PackageDefinitionItemsInner.fromJson(e as Map<String, dynamic>),
          )
          .toList(),
    ),
    totalSessions: $checkedConvert('totalSessions', (v) => (v as num).toInt()),
    validityDays: $checkedConvert('validityDays', (v) => (v as num).toInt()),
    saleCommissionPercent: $checkedConvert(
      'saleCommissionPercent',
      (v) => v as num?,
    ),
    isAvailableAllBranches: $checkedConvert(
      'isAvailableAllBranches',
      (v) => v as bool,
    ),
    isActive: $checkedConvert('isActive', (v) => v as bool),
    isTransferable: $checkedConvert('isTransferable', (v) => v as bool),
    soldCount: $checkedConvert('soldCount', (v) => (v as num).toInt()),
    activeCount: $checkedConvert('activeCount', (v) => (v as num).toInt()),
    version: $checkedConvert('version', (v) => v as String),
  );
  return val;
});

Map<String, dynamic> _$PackageDefinitionToJson(PackageDefinition instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'price': instance.price.toJson(),
      'items': instance.items.map((e) => e.toJson()).toList(),
      'totalSessions': instance.totalSessions,
      'validityDays': instance.validityDays,
      'saleCommissionPercent': ?instance.saleCommissionPercent,
      'isAvailableAllBranches': instance.isAvailableAllBranches,
      'isActive': instance.isActive,
      'isTransferable': instance.isTransferable,
      'soldCount': instance.soldCount,
      'activeCount': instance.activeCount,
      'version': instance.version,
    };
